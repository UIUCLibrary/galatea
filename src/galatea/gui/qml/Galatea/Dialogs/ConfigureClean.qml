pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "./SettingsDelegates"

Window {
    id: root

    property int labelMargin: 100
    property alias settingsModel: inputModel
    property var settings: []

    signal accepted(var data)
    signal rejected

    function gatherAndSend() {
        let result = {};
        for (let i = 0; i < inputModel.count; i++) {
            const row = inputModel.get(i);
            result[row.variableName] = row.value;
        }
        result['action'] = "clean";
        accepted(result);
    }

    width: 400
    height: 400
    minimumWidth: 300
    minimumHeight: 300
    color: palette.active.window
    title: "Cleaning tsv"
    modality: Qt.WindowModal
    flags: Qt.Dialog | Qt.FramelessWindowHint

    onRejected: () => {
        close();
    }
    onVisibleChanged: {
        settingsModel.clear();
        for (const setting of settings) {
            settingsModel.append(setting);
        }
    }
    onAccepted: () => {
        close();
    }

    ListModel {
        id: inputModel

        dynamicRoles: true
    }
    Shortcut {
        sequences: [StandardKey.Cancel]

        onActivated: root.rejected()
    }
    Shortcut {
        sequences: ["Return", "Enter"]

        onActivated: root.gatherAndSend()
    }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10

        Rectangle {
            color: root.palette.base
            Layout.fillWidth: true
            Layout.fillHeight: true

            ScrollView {
                anchors {
                    fill: parent
                    topMargin: 2
                    bottomMargin: 2
                    leftMargin: 5
                    rightMargin: 5
                }
                ColumnLayout {
                    anchors {
                        fill: parent
                        leftMargin: 5
                        rightMargin: 5
                    }
                    Repeater {
                        id: repeater

                        model: inputModel

                        delegate: Item {
                            id: configDeletate

                            required property string label
                            required property var model
                            required property var index
                            required property var value

                            Layout.fillWidth: true
                            height: editedElement.implicitHeight

                            RowLayout {
                                anchors.fill: parent
                                spacing: 35

                                Label {
                                    text: configDeletate.model.delegate === "booleanDelegate" ? "" : configDeletate.label
                                    Layout.preferredWidth: root.labelMargin
                                }
                                Loader {
                                    id: editedElement

                                    source: DelegateFunctions.getDelegateFileByName(configDeletate.model.delegate)
                                    Layout.fillWidth: true

                                    onLoaded: {
                                        item.label = configDeletate.label;
                                        item.value = configDeletate.value;
                                    }
                                }
                                Connections {
                                    function onValueChanged() {
                                        DelegateFunctions.updateModelValue(configDeletate.model, editedElement.item);
                                    }

                                    target: editedElement.item
                                }
                            }
                        }
                    }
                }
            }
        }
        DialogButtonBox {
            objectName: "buttonBox"
            standardButtons: DialogButtonBox.Ok | DialogButtonBox.Cancel
            Layout.fillWidth: true

            onAccepted: root.gatherAndSend()
            onRejected: root.rejected()
        }
    }
}
