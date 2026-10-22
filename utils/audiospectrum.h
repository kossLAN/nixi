#pragma once

#include <array>
#include <cstddef>

#include <QtCore/QElapsedTimer>
#include <QtCore/QList>
#include <QtCore/QObject>
#include <QtCore/QTimer>
#include <QtCore/qtypes.h>

class QSocketNotifier;
struct pw_loop;
struct pw_stream;
struct pw_stream_events;

class AudioSpectrum: public QObject {
	Q_OBJECT
	Q_PROPERTY(bool running READ running WRITE setRunning NOTIFY runningChanged)
	Q_PROPERTY(int bandCount READ bandCount WRITE setBandCount NOTIFY bandCountChanged)
	Q_PROPERTY(QList<qreal> bands READ bands NOTIFY bandsChanged)

public:
	explicit AudioSpectrum(QObject* parent = nullptr);
	~AudioSpectrum() override;
	Q_DISABLE_COPY_MOVE(AudioSpectrum);

	[[nodiscard]] bool running() const;
	[[nodiscard]] int bandCount() const;
	[[nodiscard]] QList<qreal> bands() const;

	void setRunning(bool running);
	void setBandCount(int count);

	static constexpr std::size_t FFT_SIZE = 2048;

signals:
	void runningChanged();
	void bandCountChanged();
	void bandsChanged();

private:
	static const pw_stream_events STREAM_EVENTS;

	void start();
	void stop();
	void onProcess();
	void update();

	pw_loop* mLoop = nullptr;
	pw_stream* mStream = nullptr;
	QSocketNotifier* mNotifier = nullptr;

	QTimer mTimer;
	QElapsedTimer mSinceData;
	std::array<float, FFT_SIZE> mSamples {};
	std::size_t mWritePos = 0;
	QList<qreal> mBands;
};
