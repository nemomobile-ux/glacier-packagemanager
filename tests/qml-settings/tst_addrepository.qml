// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo.Controls

// The Add repository dialog of the settings page uses the installed backend (the fake database has only rpm)
TestCase {
    id: testCase
    name: "SettingsAddRepository"
    when: windowShown
    width: 360
    height: 720

    Component {
        id: windowComponent
        ApplicationWindow {}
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

    function test_oneBackend() {
        const window = createTemporaryObject(windowComponent, testCase,
                                             {width: testCase.width, height: testCase.height})
        window.visible = true
        const page = window.pageStack.push(Qt.resolvedUrl("../../settingsplugin/packagemanager.qml"))
        verify(page, "packagemanager.qml loaded")
        const dialog = find(page, function(item) { return item.headingText === "Add repository" })
        verify(dialog, "add repository dialog")
        const database = find(page, function(item) { return item.added !== undefined })
        verify(database, "package database")
        dialog.open()
        const backend = find(dialog, function(item) { return item.placeholderText === "Backend (apt/rpm)" })
        verify(!backend.visible, "no backend to choose")
        const url = find(dialog, function(item) { return item.placeholderText === "URL or source line" })
        url.text = "https://example.com/r"
        dialog.accepted()
        compare(database.added, ["https://example.com/r", "", "rpm"])
    }
}
