// SPDX-FileCopyrightText: 2026 Nemo Mobile contributors
// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo
import Nemo.Controls

import "../../src/qml/components"

// A package without an icon shows a theme icon; it is white and must get the text color to show in a light theme
TestCase {
    id: testCase
    name: "PackageListDelegate"
    when: windowShown
    width: 360
    height: 720

    Component {
        id: delegateComponent
        PackageListDelegate {}
    }

    // The Image child that shows the given icon, with or without a color after "?"
    function iconImage(item, icon) {
        for (const child of item.children) {
            if (child.source !== undefined && child.source.toString().startsWith(icon)) {
                return child
            }
            const image = iconImage(child, icon)
            if (image) {
                return image
            }
        }
        return null
    }

    function test_icon_data() {
        return [
            {tag: "update", pkg: {name: "a", description: "", icon: "", installed: true, haveUpdates: true},
             icon: "image://theme/refresh", source: "image://theme/refresh?" + Theme.textColor},
            {tag: "installed", pkg: {name: "b", description: "", icon: "", installed: true, haveUpdates: false},
             icon: "image://theme/box", source: "image://theme/box?" + Theme.textColor},
            {tag: "not installed", pkg: {name: "c", description: "", icon: "", installed: false, haveUpdates: false},
             icon: "image://theme/download", source: "image://theme/download?" + Theme.textColor},
            {tag: "own icon", pkg: {name: "d", description: "", icon: "file:///tmp/app.png", installed: true,
                                    haveUpdates: false},
             icon: "file:///tmp/app.png", source: "file:///tmp/app.png"}
        ]
    }

    function test_icon(data) {
        const delegate = createTemporaryObject(delegateComponent, testCase, {pkg: data.pkg})
        const image = iconImage(delegate, data.icon)
        verify(image, "the delegate shows " + data.icon)
        compare(image.source.toString(), data.source)
    }
}
