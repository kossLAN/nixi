pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Qt5Compat.GraphicalEffects

import qs

Slider {
    id: slider

    implicitHeight: 7

    property real peak: 0
    property var accentColor: ShellSettings.colors.active.accent
    property var peakColor: Qt.color(accentColor ?? "purple").lighter(1.8)
    property var railColor: ShellSettings.colors.active.light
    property real handleHeight: 16
    property real peakOpacity: 0.25
    property real peakExtensionScale: 0.8
    readonly property real normalizedValue: to === from ? 0 : Math.max(0, Math.min(1, (value - from) / (to - from)))
    readonly property real volumeAdjustedPeak: Math.max(0, Math.min(1, normalizedValue + peak * normalizedValue * (1 - normalizedValue) * peakExtensionScale))

    function trackWidth(position: real): real {
        const clamped = Math.max(0, Math.min(1, position));

        if (clamped <= 0)
            return 0;

        return slider.handle.width / 2 + clamped * (sliderContainer.width - slider.handle.width);
    }

    background: Item {
        id: sliderContainer

        width: slider.availableWidth
        height: slider.implicitHeight
        anchors.verticalCenter: parent.verticalCenter

        layer.enabled: true
        layer.effect: OpacityMask {
            source: Rectangle {
                width: sliderContainer.width
                height: sliderContainer.height
                radius: 5
                color: "white"
            }

            maskSource: Rectangle {
                width: sliderContainer.width
                height: sliderContainer.height
                radius: 5
                color: "black"
            }
        }

        Rectangle {
            id: rail

            color: slider.railColor
            height: sliderContainer.height
            width: sliderContainer.width
        }

        Rectangle {
            id: fill

            width: slider.trackWidth(slider.visualPosition)
            height: sliderContainer.height
            color: Qt.color(slider.accentColor ?? "purple")
        }

        Rectangle {
            id: peakFill

            x: Math.max(0, fill.width - radius)
            width: Math.max(0, slider.trackWidth(slider.volumeAdjustedPeak) - fill.width + radius)
            height: sliderContainer.height
            radius: height / 2
            color: slider.peakColor
            opacity: slider.peakOpacity

            Behavior on width {
                SmoothedAnimation {
                    duration: 50
                }
            }
        }
    }

    handle: Rectangle {
        id: handleRect

        x: slider.visualPosition * (slider.availableWidth - width)
        y: slider.topPadding + slider.availableHeight / 2 - height / 2
        width: slider.handleHeight
        height: slider.handleHeight
        radius: width / 2

        color: {
            if (slider.pressed)
                return Qt.color(slider.accentColor ?? "purple").darker(1.5);

            return slider.accentColor ?? "purple";
        }
    }
}
