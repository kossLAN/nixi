import QtQuick
import qs
import qs.widgets

Rectangle {
	id: root
	property var checkState: Qt.Unchecked;
	implicitHeight: 18
	implicitWidth: 18
	radius: 4
	color: checkState == Qt.Checked ? ShellSettings.colors.active.highlight : ShellSettings.colors.active.mid

	Behavior on color {
		ColorAnimation {
			duration: 150
		}
	}

	StyledIcon {
		visible: root.checkState == Qt.Checked
		icon: "object-select"
		color: ShellSettings.colors.active.highlightedText
		implicitSize: 14
		anchors.centerIn: parent
	}
}
