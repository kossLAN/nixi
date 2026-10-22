#pragma once

#include <QtCore/QObject>
#include <QtCore/QString>
#include <QtCore/QVariantList>

class DavUtils: public QObject {
	Q_OBJECT

public:
	explicit DavUtils(QObject* parent = nullptr);

	Q_INVOKABLE static QVariantList parseMultistatus(const QString& xml);
	Q_INVOKABLE static QString basicAuth(const QString& username, const QString& password);
};
