#pragma once

#include <QtCore/QObject>
#include <QtCore/QString>
#include <QtCore/QTimer>
#include <QtCore/qtypes.h>

class SystemStats: public QObject {
	Q_OBJECT
	Q_PROPERTY(bool running READ running WRITE setRunning NOTIFY runningChanged)
	Q_PROPERTY(int interval READ interval WRITE setInterval NOTIFY intervalChanged)
	Q_PROPERTY(QString cpuName READ cpuName CONSTANT)
	Q_PROPERTY(double cpuUsage READ cpuUsage NOTIFY statsChanged)
	Q_PROPERTY(double memoryUsage READ memoryUsage NOTIFY statsChanged)
	Q_PROPERTY(qint64 memoryUsed READ memoryUsed NOTIFY statsChanged)
	Q_PROPERTY(qint64 memoryTotal READ memoryTotal NOTIFY statsChanged)

public:
	explicit SystemStats(QObject* parent = nullptr);

	[[nodiscard]] bool running() const;
	[[nodiscard]] int interval() const;
	[[nodiscard]] QString cpuName() const;
	[[nodiscard]] double cpuUsage() const;
	[[nodiscard]] double memoryUsage() const;
	[[nodiscard]] qint64 memoryUsed() const;
	[[nodiscard]] qint64 memoryTotal() const;

	void setRunning(bool running);
	void setInterval(int interval);

signals:
	void runningChanged();
	void intervalChanged();
	void statsChanged();

private:
	void update();
	void readCpu();
	void readMemory();

	QTimer mTimer;
	QString mCpuName;
	double mCpuUsage = 0;
	qint64 mMemoryUsed = 0;
	qint64 mMemoryTotal = 0;
	qint64 mLastTotal = 0;
	qint64 mLastIdle = 0;
};
