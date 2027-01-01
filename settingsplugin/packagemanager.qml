/*
 * Copyright (C) 2026 Chupligin Sergey <neochapay@gmail.com>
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

import Nemo
import Nemo.Controls
import Nemo.Dialogs
import Nemo.Configuration

import Glacier.PackageManager 2.0

Page {
    id: packageManagerPage

    property var repositoriesListModel: []

    headerTools: HeaderToolsLayout {
        showBackButton: true
        title: qsTr("Package manager")
        tools: [
            ToolButton {
                iconSource: "image://theme/plus"
                onClicked: addRepoDialog.open()
            }
        ]
    }

    ConfigurationValue {
        id: connectionPolicyValue
        key: "/home/glacier/packagemanager/updateConnectionPolicy"
        defaultValue: "wifiEthernet"
    }

    PackageDatabase {
        id: pkgDb
    }

    Flickable {
        anchors.fill: parent
        contentHeight: contentColumn.height + Theme.itemSpacingLarge * 2
        clip: true

        Column {
            id: contentColumn
            width: parent.width - Theme.itemSpacingLarge * 2
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: Theme.itemSpacingLarge
            spacing: Theme.itemSpacingLarge

            Label {
                text: qsTr("Update checks")
                font.bold: true
                width: parent.width
            }

            CheckDelegate {
                width: parent.width
                text: qsTr("Use mobile data")
                checked: connectionPolicyValue.value === "any"
                onClicked: connectionPolicyValue.value = checked ? "any" : "wifiEthernet"
            }

            Label {
                text: qsTr("Repositories")
                font.bold: true
                width: parent.width
            }

            Repeater {
                model: repositoriesListModel
                delegate: ListViewItemWithActions {
                    width: contentColumn.width
                    height: Theme.itemHeightLarge
                    label: modelData.name !== "" ? modelData.name : modelData.id
                    description: modelData.url + " [" + modelData.backend + "]"
                    showNext: false
                    iconVisible: false

                    actions: [
                        ActionButton {
                            iconSource: modelData.enabled ? "image://theme/check-square-o" : "image://theme/square-o"
                            onClicked: pkgDb.setRepositoryEnabled(modelData.id, !modelData.enabled, modelData.backend)
                        },
                        ActionButton {
                            iconSource: "image://theme/trash"
                            onClicked: pkgDb.removeRepository(modelData.id, modelData.backend)
                        }
                    ]
                }
            }

            Label {
                visible: repositoriesListModel.length === 0
                width: parent.width
                text: qsTr("No repositories found")
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }

    CustomDialog {
        id: addRepoDialog
        inline: false
        headingText: qsTr("Add repository")
        acceptText: qsTr("Add")
        cancelText: qsTr("Cancel")

        content: [
            Column {
                width: addRepoDialog.width - Theme.itemSpacingMedium * 2
                spacing: Theme.itemSpacingSmall

                TextField {
                    id: repoNameField
                    width: parent.width
                    placeholderText: qsTr("Name")
                }

                TextField {
                    id: repoUrlField
                    width: parent.width
                    placeholderText: qsTr("URL or source line")
                }

                TextField {
                    id: repoBackendField
                    width: parent.width
                    // Only a choice when more than one backend is installed
                    visible: pkgDb.backendIds.length > 1
                    placeholderText: qsTr("Backend (apt/rpm)")
                    text: pkgDb.backendIds.length > 0 ? pkgDb.backendIds[0] : ""
                }
            }
        ]

        onAccepted: {
            if (repoUrlField.text.length > 0) {
                pkgDb.addRepository(repoUrlField.text, repoNameField.text, repoBackendField.text)
                repoNameField.text = ""
                repoUrlField.text = ""
            }
        }
    }

    Connections {
        target: pkgDb
        function onListRepositoriesReady(repositories) {
            repositoriesListModel = repositories
        }
        function onDbRefreshed() {
            pkgDb.listRepositories()
        }
    }

    Component.onCompleted: {
        pkgDb.listRepositories()
    }
}
