#include "audiospectrum.h"
#include <algorithm>
#include <array>
#include <cmath>
#include <complex>
#include <cstddef>
#include <cstdint>
#include <utility>

#include <QtCore/QList>
#include <QtCore/QObject>
#include <QtCore/QSocketNotifier>
#include <QtCore/qtmetamacros.h>
#include <QtCore/qtypes.h>
#include <numbers>
#include <pipewire/pipewire.h>
#include <spa/buffer/buffer.h>
#include <spa/param/audio/raw-utils.h>
#include <spa/param/audio/raw.h>
#include <spa/param/param.h>
#include <spa/pod/builder.h>
#include <spa/pod/pod.h>
#include <span>

namespace {

constexpr std::uint32_t SAMPLE_RATE = 48000;
constexpr double MIN_FREQ = 50;
constexpr double MAX_FREQ = 12000;
constexpr double FLOOR_DB = -60;
constexpr double CEIL_DB = -10;
constexpr double RISE = 0.5;
constexpr double FALL = 0.12;
constexpr qint64 SILENCE_MS = 100;

using Spectrum = std::array<std::complex<float>, AudioSpectrum::FFT_SIZE>;

void fft(Spectrum& x) {
	const std::size_t n = x.size();

	for (std::size_t i = 1, j = 0; i < n; ++i) {
		std::size_t bit = n >> 1;
		for (; j & bit; bit >>= 1) j ^= bit;
		j ^= bit;
		if (i < j) std::swap(x[i], x[j]);
	}

	for (std::size_t len = 2; len <= n; len <<= 1) {
		const auto step = std::polar(1.0F, -2 * std::numbers::pi_v<float> / static_cast<float>(len));

		for (std::size_t i = 0; i < n; i += len) {
			std::complex<float> w = 1;

			for (std::size_t k = 0; k < len / 2; ++k) {
				const auto even = x[i + k];
				const auto odd = x[i + k + len / 2] * w;
				x[i + k] = even + odd;
				x[i + k + len / 2] = even - odd;
				w *= step;
			}
		}
	}
}

double bandLevel(const Spectrum& spectrum, qsizetype band, qsizetype count) {
	const double binWidth = static_cast<double>(SAMPLE_RATE) / AudioSpectrum::FFT_SIZE;
	const auto edge = [&](qsizetype i) {
		return MIN_FREQ
		     * std::pow(MAX_FREQ / MIN_FREQ, static_cast<double>(i) / static_cast<double>(count));
	};

	const double low = edge(band);
	const double high = edge(band + 1);
	const auto first = static_cast<std::size_t>(std::lround(low / binWidth));
	const auto last = std::max(first, static_cast<std::size_t>(std::lround(high / binWidth)) - 1);

	double power = 0;
	for (auto k = first; k <= last; ++k) power += std::norm(spectrum[k]);

	const double magnitude =
	    std::sqrt(power / static_cast<double>(last - first + 1)) / (AudioSpectrum::FFT_SIZE / 4.0);
	const double tilt = 3 * std::log2(std::sqrt(low * high) / 1000);
	const double db = 20 * std::log10(magnitude + 1e-9) + tilt;

	return std::clamp((db - FLOOR_DB) / (CEIL_DB - FLOOR_DB), 0.0, 1.0);
}

} // namespace

const pw_stream_events AudioSpectrum::STREAM_EVENTS = {
    .version = PW_VERSION_STREAM_EVENTS,
    .process = [](void* data) { static_cast<AudioSpectrum*>(data)->onProcess(); },
};

AudioSpectrum::AudioSpectrum(QObject* parent): QObject(parent), mBands(16, 0) {
	mTimer.setInterval(16);
	connect(&mTimer, &QTimer::timeout, this, &AudioSpectrum::update);
}

AudioSpectrum::~AudioSpectrum() { stop(); }

bool AudioSpectrum::running() const { return mStream != nullptr; }

int AudioSpectrum::bandCount() const { return static_cast<int>(mBands.size()); }

QList<qreal> AudioSpectrum::bands() const { return mBands; }

void AudioSpectrum::setRunning(bool running) {
	if (running == this->running()) return;

	if (running) {
		start();
	} else {
		stop();
		emit bandsChanged();
	}

	emit runningChanged();
}

void AudioSpectrum::setBandCount(int count) {
	count = std::max(count, 1);
	if (count == bandCount()) return;

	mBands.fill(0, count);
	emit bandCountChanged();
	emit bandsChanged();
}

void AudioSpectrum::start() {
	pw_init(nullptr, nullptr);

	mLoop = pw_loop_new(nullptr);
	if (!mLoop) return;

	pw_loop_enter(mLoop);
	mNotifier = new QSocketNotifier(pw_loop_get_fd(mLoop), QSocketNotifier::Read, this);
	connect(mNotifier, &QSocketNotifier::activated, this, [this] { pw_loop_iterate(mLoop, 0); });

	auto* props = pw_properties_new(
	    PW_KEY_MEDIA_TYPE,
	    "Audio",
	    PW_KEY_MEDIA_CATEGORY,
	    "Capture",
	    PW_KEY_MEDIA_ROLE,
	    "Music",
	    PW_KEY_STREAM_CAPTURE_SINK,
	    "true",
	    PW_KEY_NODE_PASSIVE,
	    "true",
	    nullptr
	);

	mStream = pw_stream_new_simple(mLoop, "nixi-spectrum", props, &STREAM_EVENTS, this);
	if (!mStream) {
		stop();
		return;
	}

	spa_audio_info_raw info {};
	info.format = SPA_AUDIO_FORMAT_F32;
	info.rate = SAMPLE_RATE;
	info.channels = 1;
	info.position[0] = SPA_AUDIO_CHANNEL_MONO;

	std::array<std::uint8_t, 512> buffer {};
	spa_pod_builder builder {};
	spa_pod_builder_init(&builder, buffer.data(), buffer.size());
	std::array<const spa_pod*, 1> params = {
	    spa_format_audio_raw_build(&builder, SPA_PARAM_EnumFormat, &info)
	};

	pw_stream_connect(
	    mStream,
	    PW_DIRECTION_INPUT,
	    PW_ID_ANY,
	    static_cast<pw_stream_flags>(PW_STREAM_FLAG_AUTOCONNECT | PW_STREAM_FLAG_MAP_BUFFERS),
	    params.data(),
	    params.size()
	);
}

void AudioSpectrum::stop() {
	mTimer.stop();

	if (mStream) {
		pw_stream_destroy(mStream);
		mStream = nullptr;
	}

	delete mNotifier;
	mNotifier = nullptr;

	if (mLoop) {
		pw_loop_leave(mLoop);
		pw_loop_destroy(mLoop);
		mLoop = nullptr;
	}

	mSamples.fill(0);
	mSinceData.invalidate();
	mBands.fill(0);
}

void AudioSpectrum::onProcess() {
	pw_buffer* buffer = pw_stream_dequeue_buffer(mStream);
	if (!buffer) return;

	const std::span datas(buffer->buffer->datas, buffer->buffer->n_datas);

	if (!datas.empty() && datas.front().data && datas.front().chunk) {
		const spa_data& data = datas.front();
		const std::uint32_t offset = std::min(data.chunk->offset, data.maxsize);
		const std::uint32_t size = std::min(data.chunk->size, data.maxsize - offset);
		const auto chunk =
		    std::span(static_cast<const std::byte*>(data.data), data.maxsize).subspan(offset, size);
		const std::span samples(
		    reinterpret_cast<const float*>(chunk.data()),
		    chunk.size() / sizeof(float)
		);

		for (const float sample: samples) {
			mSamples[mWritePos] = sample;
			mWritePos = (mWritePos + 1) % FFT_SIZE;
		}

		mSinceData.start();
		if (!mTimer.isActive()) mTimer.start();
	}

	pw_stream_queue_buffer(mStream, buffer);
}

void AudioSpectrum::update() {
	const bool silent = !mSinceData.isValid() || mSinceData.hasExpired(SILENCE_MS);

	Spectrum spectrum {};
	if (!silent) {
		for (std::size_t i = 0; i < FFT_SIZE; ++i) {
			const float hann =
			    0.5F
			    - 0.5F * std::cos(2 * std::numbers::pi_v<float> * static_cast<float>(i) / (FFT_SIZE - 1));
			spectrum[i] = mSamples[(mWritePos + i) % FFT_SIZE] * hann;
		}

		fft(spectrum);
	}

	bool settled = true;

	for (qsizetype i = 0; i < mBands.size(); ++i) {
		const double target = silent ? 0 : bandLevel(spectrum, i, mBands.size());
		qreal& band = mBands[i];
		band += (target - band) * (target > band ? RISE : FALL);
		if (band > 0.001) settled = false;
	}

	if (silent && settled) {
		mBands.fill(0);
		mTimer.stop();
	}

	emit bandsChanged();
}
