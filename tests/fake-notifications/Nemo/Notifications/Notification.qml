import QtQuick

// Nemo.Notifications.Notification of the tests: records publish() and close() instead of calling lipstick.
QtObject {
    enum Progress {
        ProgressIndeterminate = -1
    }

    property string category
    property string appName
    property string appIcon
    property string summary
    property string body
    property int itemCount
    property var progress
    property int publishCount: 0
    property bool published: false

    function publish() {
        publishCount++
        published = true
    }

    function close() {
        published = false
    }
}
