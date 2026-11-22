#include <optional>

#include <QtCore/QByteArray>
#include <QtCore/QByteArrayView>
#include <QtCore/QCoreApplication>
#include <QtCore/QJsonArray>
#include <QtCore/QJsonDocument>
#include <QtCore/QJsonObject>
#include <QtCore/QString>
#include <QtCore/QTextStream>
#include <QtCore/QtEnvironmentVariables>
#include <QtCore/QtLogging>
#include <QtNetwork/QLocalSocket>
#include <span>
#include <unistd.h>

namespace {

constexpr auto FALLBACK_PICKER = "hyprland-share-picker";

std::optional<QByteArrayView> take(QByteArrayView& data, QByteArrayView separator) {
	const auto index = data.indexOf(separator);
	if (index < 0) return std::nullopt;

	const auto token = data.first(index);
	data = data.sliced(index + separator.size());
	return token;
}

std::optional<QByteArrayView> takeLengthPrefixed(QByteArrayView& data) {
	const auto length = take(data, ":");
	if (!length) return std::nullopt;

	bool ok = false;
	const auto size = length->toLongLong(&ok);
	if (!ok || size < 0 || size > data.size()) return std::nullopt;

	const auto token = data.first(size);
	data = data.sliced(size);
	return token;
}

bool skip(QByteArrayView& data, QByteArrayView separator) {
	if (!data.startsWith(separator)) return false;

	data = data.sliced(separator.size());
	return true;
}

std::optional<QJsonArray> parseOutputs(QByteArrayView data) {
	QJsonArray outputs;

	while (!data.isEmpty()) {
		const auto name = takeLengthPrefixed(data);
		if (!name || !skip(data, ":")) return std::nullopt;

		const auto x = take(data, ":");
		const auto y = take(data, ":");
		const auto width = take(data, ":");
		const auto height = take(data, ";");
		if (!x || !y || !width || !height) return std::nullopt;

		const QJsonObject output {
		    {"name", QString::fromUtf8(*name)},
		    {"x", x->toInt()},
		    {"y", y->toInt()},
		    {"width", width->toInt()},
		    {"height", height->toInt()},
		};

		outputs.append(output);
	}

	return outputs;
}

std::optional<QJsonArray> parseWindows(QByteArrayView data) {
	QJsonArray windows;

	while (!data.isEmpty()) {
		const auto handle = take(data, "[HC>]");
		const auto windowClass = take(data, "[HT>]");
		const auto title = take(data, "[HE>]");
		const auto address = take(data, "[HA>]");
		if (!handle || !windowClass || !title || !address) return std::nullopt;

		const auto windowAddress = address->toULongLong();

		const QJsonObject window {
		    {"handle", QString::fromUtf8(*handle)},
		    {"class", QString::fromUtf8(*windowClass)},
		    {"title", QString::fromUtf8(*title)},
		    {"address", windowAddress == 0 ? QString() : QString::number(windowAddress, 16)},
		};

		windows.append(window);
	}

	return windows;
}

std::optional<QJsonArray> parseWorkspaces(QByteArrayView data) {
	QJsonArray workspaces;

	while (!data.isEmpty()) {
		const auto id = take(data, "[HN>]");
		const auto name = takeLengthPrefixed(data);
		if (!id || !name || !skip(data, "[HM>]")) return std::nullopt;

		const auto count = take(data, ":");
		if (!count) return std::nullopt;

		QJsonArray outputs;
		for (auto remaining = count->toInt(); remaining > 0; remaining--) {
			const auto output = takeLengthPrefixed(data);
			if (!output) return std::nullopt;

			outputs.append(QString::fromUtf8(*output));
		}

		if (!skip(data, "[HE>]")) return std::nullopt;

		const QJsonObject workspace {
		    {"id", QString::fromUtf8(*id)},
		    {"name", QString::fromUtf8(*name)},
		    {"outputs", outputs},
		};

		workspaces.append(workspace);
	}

	return workspaces;
}

QString selectionPrefix(const QString& type) {
	if (type == "screen") return "screen:";
	if (type == "window") return "window:";
	if (type == "workspace") return "workspace-id:";
	return {};
}

} // namespace

int main(int argc, char* argv[]) {
	const QCoreApplication app(argc, argv);

	const auto outputs = parseOutputs(qgetenv("XDPH_OUTPUT_SHARING_LIST"));
	const auto windows = parseWindows(qgetenv("XDPH_WINDOW_SHARING_LIST"));
	const auto workspaces = parseWorkspaces(qgetenv("XDPH_WORKSPACE_SHARING_LIST_V3"));

	if (!outputs || !windows || !workspaces) {
		qCritical() << "Malformed sharing lists from xdg-desktop-portal-hyprland";
		return 1;
	}

	QLocalSocket socket;
	socket.connectToServer(qEnvironmentVariable("XDG_RUNTIME_DIR") + "/nixi-share-picker.sock");

	if (!socket.waitForConnected()) {
		QByteArray fallback = FALLBACK_PICKER;
		const std::span arguments(argv, argc);
		arguments.front() = fallback.data();
		execvp(FALLBACK_PICKER, arguments.data());

		qCritical() << "Could not reach the shell or run" << FALLBACK_PICKER;
		return 1;
	}

	const QJsonObject request {
	    {"allowToken", QCoreApplication::arguments().contains("--allow-token")},
	    {"outputs", *outputs},
	    {"windows", *windows},
	    {"workspaces", *workspaces},
	};

	socket.write(QJsonDocument(request).toJson(QJsonDocument::Compact) + '\n');
	socket.flush();

	while (!socket.canReadLine()) {
		if (!socket.waitForReadyRead(-1)) return 0;
	}

	const auto reply = QJsonDocument::fromJson(socket.readLine()).object();
	const auto prefix = selectionPrefix(reply.value("type").toString());

	if (prefix.isEmpty()) {
		qCritical() << "Invalid reply from the shell:" << reply;
		return 1;
	}

	QTextStream(stdout) << "[SELECTION]" << (reply.value("allowToken").toBool() ? "r" : "") << '/'
	                    << prefix << reply.value("target").toString() << '\n';

	return 0;
}
