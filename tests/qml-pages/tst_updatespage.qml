// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo.Controls

import "../../src/qml/pages"

// The updates page with a fake package database: no PackageKit, nothing is installed
TestCase {
    id: testCase
    name: "UpdatesPage"
    when: windowShown
    width: 360
    height: 720

    property string action: ""

    QtObject {
        id: pkgDb
        property int upgradeCalls: 0
        signal getUpdatesReady(var packages)
        function getUpdates() {
            getUpdatesReady([{name: "upower", description: "Power Device Enumeration Framework", icon: "",
                              installed: true, haveUpdates: true, repo: "test"}])
        }
        function upgrade() {
            upgradeCalls++
        }
    }

    Component {
        id: windowComponent
        ApplicationWindow {}
    }

    Component {
        id: pageComponent
        UpdatesPage {}
    }

    function findText(item, text) {
        if (item.visible && item.text === text) {
            return item
        }
        for (let i = 0; i < item.children.length; ++i) {
            let found = findText(item.children[i], text)
            if (found) {
                return found
            }
        }
        return null
    }

    function test_updateAllIsPrimary() {
        let window = createTemporaryObject(windowComponent, testCase)
        window.pageStack.push(pageComponent)
        let page = window.pageStack.currentItem
        let button = findText(page, "Update all packages")
        verify(button, "the update button is shown")
        verify(button.enabled)
        verify(button.primary, "updating is the main action of the page")
        button.clicked()
        compare(pkgDb.upgradeCalls, 1)
    }
}
