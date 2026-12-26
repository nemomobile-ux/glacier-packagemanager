// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick

// Nemo.Configuration.ConfigurationValue of the tests: keeps the value in memory, not in dconf
QtObject {
    property string key
    property var defaultValue
    property var value: defaultValue
}
