#pragma once

#include <QtCore/QObject>
#include <QtCore/QString>
#include <QtGui/QColor>
#include <QtGui/QImage>
#include <QtQuick/QQuickItem>
#include <QtQuick/QSGNode>

class SchemeIcon: public QQuickItem {
	Q_OBJECT
	Q_PROPERTY(QString source READ source WRITE setSource NOTIFY sourceChanged)
	Q_PROPERTY(QColor color READ color WRITE setColor NOTIFY colorChanged)
	Q_PROPERTY(
	    QColor highlightColor READ highlightColor WRITE setHighlightColor NOTIFY highlightColorChanged
	)
	Q_PROPERTY(bool valid READ isValid NOTIFY validChanged)

public:
	explicit SchemeIcon(QQuickItem* parent = nullptr);

	[[nodiscard]] QString source() const;
	void setSource(const QString& source);

	[[nodiscard]] QColor color() const;
	void setColor(const QColor& color);

	[[nodiscard]] QColor highlightColor() const;
	void setHighlightColor(const QColor& color);

	[[nodiscard]] bool isValid() const;

signals:
	void sourceChanged();
	void colorChanged();
	void highlightColorChanged();
	void validChanged();

protected:
	void updatePolish() override;
	QSGNode* updatePaintNode(QSGNode* oldNode, UpdatePaintNodeData* data) override;
	void geometryChange(const QRectF& newGeometry, const QRectF& oldGeometry) override;
	void itemChange(ItemChange change, const ItemChangeData& value) override;

private:
	static QString iconForSource(const QString& source);

	QString mSource;
	QColor mColor;
	QColor mHighlightColor;
	QImage mImage;
	bool mTextureDirty = false;
};
