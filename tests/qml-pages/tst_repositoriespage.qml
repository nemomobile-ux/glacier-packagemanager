// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo.Controls

import "../../src/qml/pages"

// The repositories page with a fake package database: the back button leads out of it
TestCase {
    id: testCase
    name: "RepositoriesPage"
    when: windowShown
    width: 360
    height: 720

    QtObject {
        id: pkgDb
        signal listRepositoriesReady(var repositories)
        signal dbRefreshed()
        function listRepositories() {
            listRepositoriesReady([])
        }
    }

    Component {
        id: windowComponent
        ApplicationWindow {
            initialPage: Page {}
        }
    }

    Component {
        id: pageComponent
        RepositoriesPage {}
    }

    // The visible chevron-left image of the header
    function findBackImage(item) {
        if (!item.visible) {
            return null
        }
        if (item.source !== undefined && String(item.source).indexOf("image://theme/chevron-left") === 0) {
            return item
        }
        for (let i = 0; i < item.children.length; ++i) {
            let found = findBackImage(item.children[i])
            if (found) {
                return found
            }
        }
        return null
    }

    function test_backButton() {
        let window = createTemporaryObject(windowComponent, testCase)
        window.pageStack.push(pageComponent)
        compare(window.pageStack.depth, 2)
        let image = null
        tryVerify(function() { image = findBackImage(window.contentItem); return image !== null },
                  1000, "the header shows a back button")
        mouseClick(image)
        tryCompare(window.pageStack, "depth", 1)
    }
}
