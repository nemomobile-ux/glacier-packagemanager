// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo.Controls

import "../../src/qml/pages"

// The main page with a fake package database and no history model: no empty "Last actions" section
TestCase {
    id: testCase
    name: "MainPage"
    when: windowShown
    width: 360
    height: 720

    QtObject {
        id: pkgDb
        signal getUpdatesReady(var packages)
        signal getOrphansPackagesReady(var packages)
        signal dbRefreshed()
        function getUpdates() {
            getUpdatesReady([])
        }
        function getOrphansPackages() {
            getOrphansPackagesReady([])
        }
    }

    Component {
        id: windowComponent
        ApplicationWindow {}
    }

    Component {
        id: pageComponent
        MainPage {}
    }

    function findText(item, text) {
        if (item.text === text) {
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

    function test_noEmptyHistory() {
        let window = createTemporaryObject(windowComponent, testCase)
        window.pageStack.push(pageComponent)
        let page = window.pageStack.currentItem
        let heading = findText(page, "Last actions:")
        verify(heading, "the page has the heading")
        verify(!heading.visible, "no heading over an empty list")
    }
}
