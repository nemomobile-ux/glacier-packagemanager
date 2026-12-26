// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo.Controls

// The package manager page of glacier-settings with a fake package database and configuration
TestCase {
    id: testCase
    name: "SettingsPage"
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

    function test_mobileDataSwitch() {
        const window = createTemporaryObject(windowComponent, testCase, {width: testCase.width, height: testCase.height})
        window.visible = true
        const page = window.pageStack.push(Qt.resolvedUrl("../../settingsplugin/packagemanager.qml"))
        verify(page, "packagemanager.qml loaded")
        tryVerify(function() { return !window.pageStack.busy }, 5000)
        const check = find(page, function(item) { return item.text === "Use mobile data" && item.checked !== undefined })
        verify(check, "mobile data switch")
        const policy = find(page, function(item) { return item.key === "/home/glacier/packagemanager/updateConnectionPolicy" })
        verify(policy, "update connection policy")
        verify(!check.checked)
        compare(check.width, check.parent.width)
        waitForRendering(page)

        mouseClick(check)
        compare(policy.value, "any")
        verify(check.checked)
        mouseClick(check)
        compare(policy.value, "wifiEthernet")
        verify(!check.checked)
    }
}
