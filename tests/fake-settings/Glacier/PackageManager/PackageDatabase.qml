// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick

// Glacier.PackageManager.PackageDatabase of the tests: one repository, no PackageKit
QtObject {
    property var backendIds: ["rpm"]
    property var added: []
    signal listRepositoriesReady(var repositories)
    signal dbRefreshed()

    function listRepositories() {
        listRepositoriesReady([{id: "test", name: "Test", url: "https://example.com/repo", backend: "rpm",
                                enabled: true}])
    }
    function setRepositoryEnabled(id, enabled, backend) {}
    function removeRepository(id, backend) {}
    function addRepository(url, name, backend) {
        added = [url, name, backend]
    }
}
