import Quickshell

Scope {
    property string currentText: ""
    property bool unlockInProgress: false
    property bool showFailure: false
    property string authMessage: ""
    property string activeScreen: ""
    signal unlocked
    signal failed
    signal tryUnlock

    onCurrentTextChanged: showFailure = false
}
