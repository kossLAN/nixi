#include "systemstats.h"

#include <QtCore/QByteArray>
#include <QtCore/QFile>
#include <QtCore/QIODevice>
#include <QtCore/QList>
#include <QtCore/QObject>
#include <QtCore/QRegularExpression>
#include <QtCore/QString>
#include <QtCore/QTimer>
#include <QtCore/qtmetamacros.h>
#include <QtCore/qtypes.h>

namespace {

QString readCpuName() {
	QFile file("/proc/cpuinfo");
	if (!file.open(QIODevice::ReadOnly)) return {};

	for (const QByteArray& line: file.readAll().split('\n')) {
		if (!line.startsWith("model name")) continue;

		QString name = QString::fromUtf8(line.mid(line.indexOf(':') + 1));
		name.remove("(R)").remove("(TM)").remove(QRegularExpression(" (@|w/).*"));
		return name.simplified();
	}

	return {};
}

} // namespace

SystemStats::SystemStats(QObject* parent): QObject(parent) {
	mCpuName = readCpuName();
	mTimer.setInterval(2000);
	connect(&mTimer, &QTimer::timeout, this, &SystemStats::update);
}

bool SystemStats::running() const { return mTimer.isActive(); }

int SystemStats::interval() const { return mTimer.interval(); }

QString SystemStats::cpuName() const { return mCpuName; }

double SystemStats::cpuUsage() const { return mCpuUsage; }

double SystemStats::memoryUsage() const {
	if (mMemoryTotal <= 0) return 0;
	return static_cast<double>(mMemoryUsed) / static_cast<double>(mMemoryTotal);
}

qint64 SystemStats::memoryUsed() const { return mMemoryUsed; }

qint64 SystemStats::memoryTotal() const { return mMemoryTotal; }

void SystemStats::setRunning(bool running) {
	if (running == mTimer.isActive()) return;

	if (running) {
		update();
		mTimer.start();
	} else {
		mTimer.stop();
	}

	emit runningChanged();
}

void SystemStats::setInterval(int interval) {
	if (interval == mTimer.interval()) return;
	mTimer.setInterval(interval);
	emit intervalChanged();
}

void SystemStats::update() {
	readCpu();
	readMemory();
	emit statsChanged();
}

void SystemStats::readCpu() {
	QFile file("/proc/stat");
	if (!file.open(QIODevice::ReadOnly)) return;

	const QList<QByteArray> fields = file.readLine().simplified().split(' ');
	if (fields.size() < 6) return;

	qint64 total = 0;
	for (qsizetype i = 1; i < fields.size(); ++i) {
		total += fields.at(i).toLongLong();
	}

	const qint64 idle = fields.at(4).toLongLong() + fields.at(5).toLongLong();
	const qint64 totalDelta = total - mLastTotal;
	const qint64 idleDelta = idle - mLastIdle;
	mLastTotal = total;
	mLastIdle = idle;

	if (totalDelta > 0) {
		mCpuUsage = 1.0 - static_cast<double>(idleDelta) / static_cast<double>(totalDelta);
	}
}

void SystemStats::readMemory() {
	QFile file("/proc/meminfo");
	if (!file.open(QIODevice::ReadOnly)) return;

	qint64 available = 0;

	for (const QByteArray& line: file.readAll().split('\n')) {
		const QList<QByteArray> fields = line.simplified().split(' ');
		if (fields.size() < 2) continue;

		if (fields.at(0) == "MemTotal:") {
			mMemoryTotal = fields.at(1).toLongLong() * 1024;
		} else if (fields.at(0) == "MemAvailable:") {
			available = fields.at(1).toLongLong() * 1024;
		}
	}

	mMemoryUsed = mMemoryTotal - available;
}
