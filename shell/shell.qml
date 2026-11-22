//@ pragma UseQApplication
//@ pragma IconTheme Papirus-Dark

import Quickshell
import QtQuick

import qs.bar
import qs.notifications
import qs.volosd
import qs.lockscreen
import qs.wallpaper
import qs.launcher

import qs.services.mpris
import qs.services.gsr
import qs.services.screenshot
import qs.services.idlehandler
import qs.services.display
import qs.services.popup
import qs.services.polkit
import qs.services.sharepicker
import qs.services.calendar
import qs.services.qtengine

ShellRoot {
    Bar {}
    Wallpaper {}
    VolumeOSD {}

    Component.onCompleted: {
        Notifications.init();
        Launcher.init();
        Popup.init();
        Polkit.init();
        SharePicker.init();
        LockScreen.init();
        Mpris.init();
        GpuScreenRecord.init();
        Screenshot.init();
        Display.init();
        IdleHandler.init();
        Calendar.init();
        QtEngine.init();
    }
}
