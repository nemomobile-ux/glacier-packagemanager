/*
 * Copyright (C) 2021 Chupligin Sergey <neochapay@gmail.com>
 *
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Library General Public
 * License as published by the Free Software Foundation; either
 * version 2 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * Library General Public License for more details.
 *
 * You should have received a copy of the GNU Library General Public License
 * along with this library; see the file COPYING.LIB.  If not, write to
 * the Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
 * Boston, MA 02110-1301, USA.
 */

import QtQuick
import Nemo.Controls

ListViewItemWithActions {
    id: delegate

    property var pkg

    label: pkg.name
    description: pkg.description
    icon: calcIcon(pkg)
    // A package icon keeps its colors; a theme icon is white and gets the text color
    iconColorized: icon.startsWith("image://theme/")

    onClicked: {
        pageStack.push(Qt.resolvedUrl("../pages/PackageInfoPage.qml"), {item: pkg});
    }

    function calcIcon(item) {
        if(item.icon != "") {
            return item.icon
        }

        if(item.haveUpdates && item.installed) {
            return "image://theme/refresh"
        }

        if(item.installed) {
            return "image://theme/box"
        }

        return "image://theme/download"
    }
}
