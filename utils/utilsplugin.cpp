#include "utilsplugin.h"

#include <QtCore/QObject>
#include <QtCore/QString>
#include <QtQml/QJSEngine>
#include <QtQml/QQmlEngine>
#include <QtQml/qqml.h>

#include "audiospectrum.h"
#include "cachedimage.h"
#include "clipboard.h"
#include "davutils.h"
#include "httprequest.h"
#include "schemeicon.h"
#include "screenshotprovider.h"
#include "screenshotter.h"
#include "systemstats.h"
#include "themeutils.h"

void UtilsPlugin::registerTypes(const char* uri) {
	qmlRegisterSingletonType<ClipboardUtils>(
	    uri,
	    1,
	    0,
	    "ClipboardUtils",
	    [](QQmlEngine*, QJSEngine*) -> QObject* { return new ClipboardUtils(); }
	);

	qmlRegisterSingletonType<DavUtils>(
	    uri,
	    1,
	    0,
	    "DavUtils",
	    [](QQmlEngine*, QJSEngine*) -> QObject* { return new DavUtils(); }
	);

	qmlRegisterSingletonType<ThemeUtils>(
	    uri,
	    1,
	    0,
	    "ThemeUtils",
	    [](QQmlEngine* engine, QJSEngine*) -> QObject* { return new ThemeUtils(engine); }
	);

	qmlRegisterType<AudioSpectrum>(uri, 1, 0, "AudioSpectrum");
	qmlRegisterType<CachedImage>(uri, 1, 0, "CachedImage");
	qmlRegisterType<HttpRequest>(uri, 1, 0, "HttpRequest");
	qmlRegisterType<SchemeIcon>(uri, 1, 0, "SchemeIcon");
	qmlRegisterType<Screenshotter>(uri, 1, 0, "Screenshotter");
	qmlRegisterType<SystemStats>(uri, 1, 0, "SystemStats");
}

void UtilsPlugin::initializeEngine(QQmlEngine* engine, [[maybe_unused]] const char* uri) {
	auto* provider = new ScreenshotProvider();
	ScreenshotProvider::setInstance(provider);
	engine->addImageProvider(QStringLiteral("screenshotter"), provider);
}
