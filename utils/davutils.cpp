#include "davutils.h"

#include <QtCore/QByteArray>
#include <QtCore/QObject>
#include <QtCore/QString>
#include <QtCore/QVariant>
#include <QtCore/QXmlStreamReader>
#include <QtCore/qcontainerfwd.h>

DavUtils::DavUtils(QObject* parent): QObject(parent) {}

namespace {

int statusCode(const QString& line) {
	const auto parts = line.trimmed().split(' ');
	return parts.size() >= 2 ? parts[1].toInt() : 0;
}

QVariant readPropValue(QXmlStreamReader& xml) {
	QString text;
	QString href;
	QStringList names;
	QStringList children;

	while (!xml.atEnd()) {
		auto token = xml.readNext();
		if (token == QXmlStreamReader::EndElement) break;
		if (token == QXmlStreamReader::Characters) {
			text += xml.text();
			continue;
		}
		if (token != QXmlStreamReader::StartElement) continue;

		auto name = xml.name().toString();
		if (name == u"href" && href.isEmpty()) {
			href = xml.readElementText(QXmlStreamReader::SkipChildElements).trimmed();
			continue;
		}

		auto attr = xml.attributes().value("name");
		if (!attr.isEmpty()) names.append(attr.toString());
		else children.append(name);
		xml.skipCurrentElement();
	}

	if (!href.isEmpty()) return href;
	if (!names.isEmpty()) return names;
	if (!children.isEmpty()) return children;
	return text.trimmed();
}

void readPropstat(QXmlStreamReader& xml, QVariantMap& props, int& status) {
	QVariantMap collected;
	int code = 0;

	while (!xml.atEnd()) {
		auto token = xml.readNext();
		if (token == QXmlStreamReader::EndElement && xml.name() == u"propstat") break;
		if (token != QXmlStreamReader::StartElement) continue;

		if (xml.name() == u"status") {
			code = statusCode(xml.readElementText());
		} else if (xml.name() == u"prop") {
			while (!xml.atEnd()) {
				auto inner = xml.readNext();
				if (inner == QXmlStreamReader::EndElement && xml.name() == u"prop") break;
				if (inner != QXmlStreamReader::StartElement) continue;
				auto key = xml.name().toString();
				collected.insert(key, readPropValue(xml));
			}
		} else {
			xml.skipCurrentElement();
		}
	}

	if (code >= 200 && code < 300) {
		props.insert(collected);
		if (status == 0) status = code;
	}
}

QVariantMap readResponse(QXmlStreamReader& xml) {
	QVariantMap response;
	QVariantMap props;
	QString href;
	int status = 0;
	int responseStatus = 0;

	while (!xml.atEnd()) {
		auto token = xml.readNext();
		if (token == QXmlStreamReader::EndElement && xml.name() == u"response") break;
		if (token != QXmlStreamReader::StartElement) continue;

		if (xml.name() == u"href" && href.isEmpty()) {
			href = xml.readElementText(QXmlStreamReader::SkipChildElements).trimmed();
		} else if (xml.name() == u"status") {
			responseStatus = statusCode(xml.readElementText());
		} else if (xml.name() == u"propstat") {
			readPropstat(xml, props, status);
		} else {
			xml.skipCurrentElement();
		}
	}

	response.insert("href", href);
	response.insert("status", responseStatus != 0 ? responseStatus : (status != 0 ? status : 200));
	response.insert("props", props);
	return response;
}

} // namespace

QVariantList DavUtils::parseMultistatus(const QString& xml) {
	QVariantList responses;
	QXmlStreamReader reader(xml);

	while (!reader.atEnd()) {
		auto token = reader.readNext();
		if (token == QXmlStreamReader::StartElement && reader.name() == u"response") {
			responses.append(readResponse(reader));
		}
	}

	return responses;
}

QString DavUtils::basicAuth(const QString& username, const QString& password) {
	const QByteArray credentials = (username + ':' + password).toUtf8().toBase64();
	return QString::fromLatin1("Basic " + credentials);
}
