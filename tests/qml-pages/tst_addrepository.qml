// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo.Controls

import "../../src/qml/pages"

// The Add repository dialog of the repositories page uses a backend that is installed
TestCase {
    id: testCase
    name: "AddRepository"
    when: windowShown
    width: 360
    height: 720

    QtObject {
        id: pkgDb
        property var backendIds: ["rpm"]
        property var added: []
        signal listRepositoriesReady(var repositories)
        signal dbRefreshed()
        function listRepositories() {
            listRepositoriesReady([])
        }
        function addRepository(url, name, backend) {
            added = [url, name, backend]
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

    function openDialog() {
        const window = createTemporaryObject(windowComponent, testCase)
        window.pageStack.push(pageComponent)
        const page = window.pageStack.currentItem
        const dialog = find(page, function(item) { return item.headingText === "Add repository" })
        verify(dialog, "add repository dialog")
        dialog.open()
        return dialog
    }

    function field(dialog, placeholder) {
        const item = find(dialog, function(item) { return item.placeholderText === placeholder })
        verify(item, placeholder)
        return item
    }

    function test_oneBackend() {
        pkgDb.backendIds = ["rpm"]
        const dialog = openDialog()
        verify(!field(dialog, "Backend (apt/rpm)").visible, "no backend to choose")
        field(dialog, "URL or source line").text = "https://example.com/repo"
        dialog.accepted()
        compare(pkgDb.added, ["https://example.com/repo", "", "rpm"])
    }

    function test_twoBackends() {
        pkgDb.backendIds = ["rpm", "flatpak"]
        const dialog = openDialog()
        const backend = field(dialog, "Backend (apt/rpm)")
        verify(backend.visible)
        compare(backend.text, "rpm")
    }
}
