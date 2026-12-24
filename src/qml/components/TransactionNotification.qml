/*
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Library General Public
 * License as published by the Free Software Foundation; either
 * version 2 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * Library General Public License for more details.
 *
 * You should have received a copy of the GNU Library General Public License
 * along with this library; see the file COPYING.LIB.  If not, write to
 * the Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
 * Boston, MA 02110-1301, USA.
 */

import QtQuick
import Nemo.Notifications

// A notification with a progress bar while a transaction of the app runs, so that a system upgrade shows its
// progress in the notification screen also when the app is not on the screen. Transactions that another program
// started over D-Bus get none: that program shows its own (glacier-home when it removes an application).
Item {
    id: transactionNotification

    property var database
    readonly property alias notification: notification

    // The stages that the backend helpers report (STATUS lines of the RPM and APT helpers, snapd tasks)
    readonly property var stageNames: ({
        "preparing": qsTr("Preparing..."),
        "downloading": qsTr("Downloading..."),
        "installing": qsTr("Installing..."),
        "removing": qsTr("Removing..."),
        "working": qsTr("Package manager working..."),
        "finished": qsTr("Done")
    })

    // The backends report the progress in percent; 0 while a stage has started but reports nothing yet
    function setProgress(action, status, percent) {
        if (transactionNotification.database.dbusInitiated) {
            return
        }
        if (action) {
            notification.summary = stageNames[action] !== undefined ? stageNames[action] : action
        }
        notification.body = status
        if (percent > 0) {
            notification.progress = Math.min(percent, 100) / 100
        } else {
            notification.progress = Notification.ProgressIndeterminate
        }
        notification.publish()
    }

    Notification {
        id: notification
        category: "x-nemo.system-update"
        appName: qsTr("Package manager")
        appIcon: "/usr/share/glacier-packagemanager/images/glacier-packagemanager.png"
        itemCount: 1
    }

    Connections {
        target: transactionNotification.database
        function onTransactionStarted() {
            transactionNotification.setProgress(qsTr("Package manager working..."), "", 0)
        }
        function onEmitAction(action) {
            transactionNotification.setProgress(action, "", 0)
        }
        function onEmitActionProgress(action, status, progress) {
            transactionNotification.setProgress(action, status, progress)
        }
        function onStartDownloading() {
            transactionNotification.setProgress(qsTr("Downloading..."), "", 0)
        }
        function onStartPreparing() {
            transactionNotification.setProgress(qsTr("Preparing..."), "", 0)
        }
        function onTransactionFinished() {
            notification.close()
        }
    }
}
