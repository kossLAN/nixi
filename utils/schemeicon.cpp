#include "schemeicon.h"
#include <algorithm>
#include <cmath>

#include <KIconColors>
#include <KIconLoader>
#include <QtCore/QPointF>
#include <QtCore/QRectF>
#include <QtCore/QSize>
#include <QtCore/QString>
#include <QtCore/QUrl>
#include <QtCore/qtmetamacros.h>
#include <QtCore/qtypes.h>
#include <QtGui/QColor>
#include <QtGui/QImage>
#include <QtQuick/QQuickItem>
#include <QtQuick/QQuickWindow>
#include <QtQuick/QSGImageNode>
#include <QtQuick/QSGNode>
#include <QtQuick/QSGTexture>

SchemeIcon::SchemeIcon(QQuickItem* parent): QQuickItem(parent) {
	this->setFlag(QQuickItem::ItemHasContents);
}

QString SchemeIcon::source() const { return this->mSource; }

void SchemeIcon::setSource(const QString& source) {
	if (source == this->mSource) return;
	this->mSource = source;
	emit this->sourceChanged();
	this->polish();
}

QColor SchemeIcon::color() const { return this->mColor; }

void SchemeIcon::setColor(const QColor& color) {
	if (color == this->mColor) return;
	this->mColor = color;
	emit this->colorChanged();
	this->polish();
}

QColor SchemeIcon::highlightColor() const { return this->mHighlightColor; }

void SchemeIcon::setHighlightColor(const QColor& color) {
	if (color == this->mHighlightColor) return;
	this->mHighlightColor = color;
	emit this->highlightColorChanged();
	this->polish();
}

bool SchemeIcon::isValid() const { return !this->mImage.isNull(); }

QString SchemeIcon::iconForSource(const QString& source) {
	if (source.startsWith(QStringLiteral("image:"))) {
		const QUrl url(source);
		if (url.host() != QStringLiteral("icon") || url.hasQuery()) return {};
		return url.path().mid(1);
	}

	if (source.startsWith(QStringLiteral("file:"))) return QUrl(source).toLocalFile();

	return source;
}

void SchemeIcon::updatePolish() {
	const bool wasValid = this->isValid();
	const QString icon = iconForSource(this->mSource);
	const int extent = static_cast<int>(std::min(this->width(), this->height()));

	if (icon.isEmpty() || extent <= 0 || !this->window()) {
		this->mImage = QImage();
	} else {
		KIconColors colors;
		if (this->mColor.isValid()) colors.setText(this->mColor);
		if (this->mHighlightColor.isValid()) colors.setHighlight(this->mHighlightColor);

		this->mImage = KIconLoader::global()
		                   ->loadScaledIcon(
		                       icon,
		                       KIconLoader::Desktop,
		                       this->window()->effectiveDevicePixelRatio(),
		                       QSize(extent, extent),
		                       KIconLoader::DefaultState,
		                       {},
		                       nullptr,
		                       true,
		                       colors
		                   )
		                   .toImage();
	}

	this->mTextureDirty = true;
	this->update();

	if (this->isValid() != wasValid) emit this->validChanged();
}

QSGNode* SchemeIcon::updatePaintNode(QSGNode* oldNode, UpdatePaintNodeData* /*data*/) {
	if (this->mImage.isNull()) {
		delete oldNode;
		return nullptr;
	}

	auto* node = dynamic_cast<QSGImageNode*>(oldNode);
	if (!node) {
		node = this->window()->createImageNode();
		node->setOwnsTexture(true);
		node->setFiltering(QSGTexture::Linear);
		this->mTextureDirty = true;
	}

	if (this->mTextureDirty) {
		node->setTexture(this->window()->createTextureFromImage(this->mImage));
		this->mTextureDirty = false;
	}

	const qreal dpr = this->mImage.devicePixelRatio();
	const QSizeF size = this->mImage.deviceIndependentSize();
	const QPointF topLeft(
	    std::round((this->width() - size.width()) / 2 * dpr) / dpr,
	    std::round((this->height() - size.height()) / 2 * dpr) / dpr
	);

	node->setRect(QRectF(topLeft, size));
	return node;
}

void SchemeIcon::geometryChange(const QRectF& newGeometry, const QRectF& oldGeometry) {
	QQuickItem::geometryChange(newGeometry, oldGeometry);
	if (newGeometry.size() != oldGeometry.size()) this->polish();
}

void SchemeIcon::itemChange(ItemChange change, const ItemChangeData& value) {
	QQuickItem::itemChange(change, value);
	if (change == ItemSceneChange || change == ItemDevicePixelRatioHasChanged) this->polish();
}
