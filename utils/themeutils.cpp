#include "themeutils.h"

#include <QtCore/QByteArray>
#include <QtCore/QDir>
#include <QtCore/QDirIterator>
#include <QtCore/QFile>
#include <QtCore/QIODevice>
#include <QtCore/QObject>
#include <QtCore/QString>
#include <QtCore/QStringList>
#include <QtCore/qcontainerfwd.h>
#include <QtCore/qnamespace.h>
#include <QtGui/QIcon>
#include <QtQml/QQmlEngine>
#include <QtWidgets/QStyleFactory>

ThemeUtils::ThemeUtils(QQmlEngine* engine, QObject* parent): QObject(parent), mEngine(engine) {}

QString ThemeUtils::styleModule(const QString& qmldirPath) {
	QFile file(qmldirPath);
	if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) return {};

	QString module;
	bool hasButton = false;

	for (const QByteArray& raw: file.readAll().split('\n')) {
		const QString line = QString::fromUtf8(raw).trimmed();

		if (line.startsWith("module ")) module = line.mid(7).trimmed();
		else if (line.startsWith("Button ")) hasButton = true;
	}

	if (!hasButton || module.isEmpty() || module == "QtQuick.Controls") return {};
	if (module.startsWith("Qt.labs.")) return {};

	if (module.startsWith("QtQuick.Controls.")) return module.mid(17);

	return module;
}

QStringList ThemeUtils::widgetStyles() {
	QStringList styles;

	for (const QString& key: QStyleFactory::keys()) {
		if (key.compare("qtengine", Qt::CaseInsensitive) != 0) styles.append(key);
	}

	return styles;
}

QStringList ThemeUtils::quickStyles() const {
	QStringList styles;

	for (const QString& importPath: this->mEngine->importPathList()) {
		if (importPath.startsWith(':') || importPath.startsWith("qrc:")) continue;

		QDirIterator it(
		    importPath,
		    {"qmldir"},
		    QDir::Files,
		    QDirIterator::Subdirectories | QDirIterator::FollowSymlinks
		);

		while (it.hasNext()) {
			const QString style = styleModule(it.next());
			if (!style.isEmpty() && !styles.contains(style)) styles.append(style);
		}
	}

	styles.sort(Qt::CaseInsensitive);
	return styles;
}

bool ThemeUtils::isIconTheme(const QString& indexPath) {
	QFile file(indexPath);
	if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) return false;

	bool inSection = false;
	bool hasDirectories = false;

	for (const QByteArray& raw: file.readAll().split('\n')) {
		const QString line = QString::fromUtf8(raw).trimmed();

		if (line.startsWith('[')) {
			if (inSection) break;
			inSection = line == "[Icon Theme]";
		} else if (!inSection) {
			continue;
		} else if (line.startsWith("Hidden=")) {
			if (line.mid(7).trimmed() == "true") return false;
		} else if (line.startsWith("Directories=")) {
			hasDirectories = !line.mid(12).trimmed().isEmpty();
		}
	}

	return hasDirectories;
}

QStringList ThemeUtils::iconThemes() {
	QStringList themes;

	for (const QString& searchPath: QIcon::themeSearchPaths()) {
		if (searchPath.startsWith(':')) continue;

		const QDir dir(searchPath);
		for (const QString& name: dir.entryList(QDir::Dirs | QDir::NoDotAndDotDot)) {
			if (!themes.contains(name) && isIconTheme(dir.filePath(name + "/index.theme")))
				themes.append(name);
		}
	}

	themes.sort(Qt::CaseInsensitive);
	return themes;
}
