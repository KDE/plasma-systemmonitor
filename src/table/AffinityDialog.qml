/*
 * SPDX-FileCopyrightText: 2025 Matthieu Carteron <rubisetcie@gmail.com>
 * SPDX-FileCopyrightText: 2026 Taras Oleksyn <taras.oleksyn@gmail.com>
 *
 * SPDX-License-Identifier: LGPL-2.1-only OR LGPL-3.0-only OR LicenseRef-KDE-Accepted-LGPL
 */
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.kirigami as Kirigami

import org.kde.ksysguard.sensors as Sensors

Dialog {
    id: dialog

    property var affinity: []
    readonly property int cpuCount: cpuCountSensor.value
    property string labelText
    // only count CPUs shown in the grid, the affinity mask may include offline ones
    readonly property int selectedCount: affinity ? affinity.filter(cpu => cpu < cpuCount).length : 0

    function allCpus() {
        return Array.from({ length: cpuCount }, (_, i) => i)
    }

    title: i18ndc("plasma-systemmonitor", "@title:window", "Set Affinity")
    focus: true
    modal: true

    standardButtons: Dialog.Ok | Dialog.Cancel

    Component.onCompleted: standardButton(Dialog.Ok).enabled = Qt.binding(() => dialog.selectedCount > 0)

    header: Kirigami.DialogHeader {
        dialog: dialog

        contentItem: Kirigami.DialogHeaderTopContent {
            dialog: dialog
            showCloseButton: false
        }
    }

    contentItem: ColumnLayout {
        spacing: Kirigami.Units.largeSpacing

        Label {
            text: dialog.labelText
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: 3
            elide: Text.ElideRight
            Layout.fillWidth: true
            // so long process/application names don't stretch the dialog
            Layout.preferredWidth: 0

            ToolTip.visible: truncated && labelHoverHandler.hovered
            ToolTip.text: dialog.labelText

            HoverHandler {
                id: labelHoverHandler
            }
        }

        RowLayout {
            spacing: Kirigami.Units.largeSpacing

            CheckBox {
                id: allCpusCheckbox

                function stateFromAffinity() {
                    if (dialog.selectedCount === 0) {
                        return Qt.Unchecked
                    }
                    return dialog.selectedCount === dialog.cpuCount ? Qt.Checked : Qt.PartiallyChecked
                }

                Layout.fillWidth: true
                text: i18ndc("plasma-systemmonitor", "@option:check select or deselect all CPU cores", "All CPUs")
                tristate: true
                checkState: stateFromAffinity()

                // clicking selects all or none if all are selected
                nextCheckState: function() {
                    return checkState === Qt.Checked ? Qt.Unchecked : Qt.Checked
                }

                onClicked: {
                    if (checkState === Qt.Checked) {
                        dialog.affinity = dialog.allCpus()
                    } else {
                        dialog.affinity = []
                    }
                    // keep following the CPU checkboxes after the click
                    checkState = Qt.binding(stateFromAffinity)
                }
            }

            Button {
                text: i18ndc("plasma-systemmonitor", "@action:button", "Invert")
                icon.name: "edit-select-invert"
                onClicked: dialog.affinity = dialog.allCpus().filter(i => !dialog.affinity?.includes(i))
            }
        }

        Kirigami.Separator {
            Layout.fillWidth: true
        }

        GridLayout {
            id: cpuGrid
            Layout.fillWidth: true
            columns: Math.ceil(Math.sqrt(dialog.cpuCount))
            rowSpacing: Kirigami.Units.smallSpacing
            columnSpacing: Kirigami.Units.largeSpacing

            Repeater {
                model: dialog.cpuCount

                CheckBox {
                    id: cpuCheckbox
                    required property int index

                    text: i18ndc("plasma-systemmonitor", "@option:check CPU core number", "CPU %1", index + 1)

                    Connections {
                        target: dialog
                        function onAffinityChanged() {
                            cpuCheckbox.checked = dialog.affinity ? dialog.affinity.indexOf(cpuCheckbox.index) !== -1 : false
                        }
                    }

                    Component.onCompleted: {
                        checked = dialog.affinity ? dialog.affinity.indexOf(index) !== -1 : false
                    }

                    onClicked: {
                        let newAffinity = dialog.affinity ? dialog.affinity.slice() : []
                        const currentIndex = newAffinity.indexOf(index)

                        if (checked && currentIndex === -1) {
                            newAffinity.push(index)
                            newAffinity.sort((a, b) => a - b)
                        } else if (!checked && currentIndex !== -1) {
                            newAffinity.splice(currentIndex, 1)
                        }

                        dialog.affinity = newAffinity
                    }
                }
            }
        }
    }

    Sensors.Sensor {
        id: cpuCountSensor
        sensorId: "cpu/all/coreCount"
    }
}
