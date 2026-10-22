#pragma once

#include <QtCore/QObject>
#include <QtCore/QString>
#include <QtCore/QStringList>
#include <QtQml/QQmlEngine>

class ThemeUtils: public QObject {
	Q_OBJECT

public:
	explicit ThemeUtils(QQmlEngine* engine, QObject* parent = nullptr);

	Q_INVOKABLE static QStringList widgetStyles();
	Q_INVOKABLE [[nodiscard]] QStringList quickStyles() const;
	Q_INVOKABLE static QStringList iconThemes();

private:
	static QString styleModule(const QString& qmldirPath);
	static bool isIconTheme(const QString& indexPath);

	QQmlEngine* mEngine;
};
