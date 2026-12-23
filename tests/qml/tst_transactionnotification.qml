import QtQuick
import QtTest

import "../../src/qml/components"

// A transaction of the app (a system upgrade) shows its progress in a notification (fake Nemo.Notifications).
TestCase {
    id: testCase
    name: "TransactionNotification"

    QtObject {
        id: database
        property bool dbusInitiated: false
        signal transactionStarted()
        signal transactionFinished()
        signal emitAction(string action)
        signal emitActionProgress(string action, string status, double progress)
        signal startDownloading()
        signal startPreparing()
    }

    TransactionNotification {
        id: transactionNotification
        database: database
    }

    property var notification: transactionNotification.notification

    function init() {
        database.dbusInitiated = false
        notification.publishCount = 0
        notification.published = false
    }

    function test_upgradeProgress() {
        database.transactionStarted()
        verify(notification.published)
        compare(notification.progress, -1, "no progress known yet: indeterminate")

        database.emitActionProgress("downloading", "Downloading packages", 0)
        compare(notification.summary, "Downloading...", "the stage of the helper is shown by its name")
        compare(notification.body, "Downloading packages")
        compare(notification.progress, -1)

        database.emitActionProgress("downloading", "glibc", 40)
        compare(notification.progress, 0.4)
        compare(notification.body, "glibc")

        database.emitActionProgress("finished", "Done", 100)
        compare(notification.progress, 1)

        database.transactionFinished()
        verify(!notification.published, "the notification stays after the transaction")
    }

    function test_stages() {
        database.startPreparing()
        compare(notification.progress, -1)
        verify(notification.published)
        database.startDownloading()
        compare(notification.progress, -1)
        database.emitAction("Installing")
        compare(notification.summary, "Installing")
        compare(notification.progress, -1)
        database.transactionFinished()
        verify(!notification.published)
    }

    function test_dbusTransaction() {
        database.dbusInitiated = true
        database.transactionStarted()
        database.emitActionProgress("removing", "", 50)
        compare(notification.publishCount, 0, "glacier-home shows its own notification for its transactions")
    }
}
