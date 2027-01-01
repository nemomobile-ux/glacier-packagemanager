// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo
import Nemo.Controls

import "../../src/qml/pages"

// The Add repository dialog covers the repository list, as a full dialog does
TestCase {
    id: testCase
    name: "AddRepositoryDialog"
    when: windowShown
    width: 360
    height: 720

    QtObject {
        id: pkgDb
        signal listRepositoriesReady(var repositories)
        signal dbRefreshed()
        function listRepositories() {
            listRepositoriesReady([{id: "test", name: "Test", url: "https://example.com/repo", backend: "rpm",
                                    enabled: true}])
        }
    }

    Component {
        id: windowComponent
        ApplicationWindow {}
    }

    Component {
        id: pageComponent
        RepositoriesPage {}
    }

    function find(item, accept) {
        if (accept(item)) {
            return item
        }
        for (const list of [item.children, item.resources]) {
            for (let i = 0; list && i < list.length; ++i) {
                const found = find(list[i], accept)
                if (found) {
                    return found
                }
            }
        }
        return null
    }

    // An opaque background of the dialog lies over the middle of the item
    function covered(dialog, item) {
        for (let i = 0; i < dialog.children.length; ++i) {
            const child = dialog.children[i]
            if (child.color === undefined || !child.visible || child.opacity < 1) {
                continue
            }
            const point = child.mapFromItem(item, item.width / 2, item.height / 2)
            if (child.contains(point)) {
                return true
            }
        }
        return false
    }

    function test_fullDialog() {
        const window = createTemporaryObject(windowComponent, testCase,
                                             {width: testCase.width, height: testCase.height})
        window.visible = true
        window.pageStack.push(pageComponent)
        const page = window.pageStack.currentItem
        tryVerify(function() { return !window.pageStack.busy && page.height > 0 }, 5000, "page laid out")
        let row = null
        tryVerify(function() { row = find(page, function(item) { return item.label === "Test" }); return row !== null },
                  1000, "repository row")
        const dialog = find(page, function(item) { return item.headingText === "Add repository" })
        verify(dialog, "add repository dialog")
        dialog.open()
        tryCompare(dialog, "y", 0)
        verify(covered(dialog, row), "the dialog covers the repository list")
        const heading = find(dialog, function(item) { return item.text === "Add repository" })
        verify(heading.font.pixelSize >= Theme.fontSizeSmall, "heading of a full dialog")
    }
}
