pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "./SettingsDelegates"

Rectangle {
    id: root

    property int labelMargin: 100
    property alias settingsModel: inputModel
    property var settings: []

    signal accepted(var data)
    signal rejected

    function gatherSettings() {
        let result = {};
        for (let i = 0; i < inputModel.count; i++) {
            const row = inputModel.get(i);
            result[row.variableName] = row.value;
        }
        result['action'] = "clean";
        let fields = [];
        for (let i = 0; i < result['fields'].count; i++) {
            fields.push({
                "name": result['fields'].get(i).value,
                "index": result['fields'].get(i).index
            });
        }
        result['fields'] = fields;
        return result;
    }
    function gatherAndSend() {
        accepted(gatherSettings());
    }
    function updateSettingsModel() {
        inputModel.clear();
        for (const setting of settings) {
            inputModel.append(setting);
        }
    }

    implicitWidth: 400
    implicitHeight: 400
    color: palette.active.window

    onSettingsChanged: {
        updateSettingsModel();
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
                id: view

                Component.onCompleted: {
                    contentItem.boundsBehavior = Flickable.StopAtBounds;
                }

                anchors {
                    fill: parent
                    topMargin: 2
                    bottomMargin: 2
                    leftMargin: 5
                    rightMargin: 5
                }
                ColumnLayout {
                    spacing: 10
                    width: view.width

                    anchors {
                        top: parent.top
                        bottom: parent.bottom
                        topMargin: 5
                        bottomMargin: 5
                        leftMargin: 50
                        rightMargin: 5
                    }
                    Repeater {
                        id: repeater

                        focus: true
                        objectName: "repeater"
                        model: inputModel

                        delegate: DelegateChooser {
                            id: chooser

                            objectName: "chooser"
                            role: "delegate"

                            DelegateChoice {
                                roleValue: "textEditDelegate"

                                FocusScope {
                                    id: textEditScope

                                    required property string value
                                    required property string label
                                    required property int index

                                    objectName: label
                                    implicitHeight: textEditField.implicitHeight

                                    onActiveFocusChanged: print("focusing on " + index)

                                    RowLayout {
                                        width: view.width
                                        spacing: 35

                                        Label {
                                            text: textEditScope.label
                                            Layout.preferredWidth: root.labelMargin
                                            Layout.leftMargin: 10
                                            Layout.alignment: Qt.AlignTop
                                        }
                                        TextField {
                                            id: textEditField

                                            Layout.fillWidth: true
                                            Layout.rightMargin: 20
                                            text: textEditScope.value
                                            focus: true
                                            KeyNavigation.tab: textEditScope.index < repeater.count - 1 ? repeater.itemAt(textEditScope.index + 1) : repeater.itemAt(0)
                                            KeyNavigation.backtab: textEditScope.index > 0 ? repeater.itemAt(textEditScope.index - 1) : repeater.itemAt(repeater.count - 1)
                                        }
                                    }
                                }
                            }
                            DelegateChoice {
                                id: boolChoice

                                roleValue: "booleanDelegate"

                                FocusScope {
                                    id: boolScope

                                    required property bool value
                                    required property string label
                                    required property int index

                                    objectName: label
                                    implicitWidth: 200
                                    implicitHeight: checkBox.implicitHeight

                                    RowLayout {
                                        spacing: 35

                                        Label {
                                            Layout.preferredWidth: root.labelMargin
                                        }
                                        CheckBox {
                                            id: checkBox

                                            text: boolScope.label
                                            Layout.leftMargin: 10
                                            // Layout.bottomMargin: 10
                                            checked: boolScope.value ? boolScope.value : false
                                            focusPolicy: Qt.StrongFocus
                                            focus: true
                                            Layout.fillWidth: true
                                            KeyNavigation.tab: boolScope.index < repeater.count - 1 ? repeater.itemAt(boolScope.index + 1) : repeater.itemAt(0)
                                            KeyNavigation.backtab: boolScope.index > 0 ? repeater.itemAt(boolScope.index - 1) : repeater.itemAt(repeater.count - 1)
                                        }
                                    }
                                }
                            }
                            DelegateChoice {
                                roleValue: "stringListSelect"

                                FocusScope {
                                    id: stringListScope

                                    required property var possibleValues
                                    required property var value
                                    required property string label
                                    required property int index

                                    objectName: label
                                    implicitHeight: stringSelection.implicitHeight
                                    Layout.fillWidth: true

                                    RowLayout {
                                        anchors.fill: parent
                                        spacing: 35

                                        Label {
                                            text: stringListScope.label
                                            Layout.leftMargin: 10
                                            Layout.preferredWidth: root.labelMargin
                                            Layout.alignment: Qt.AlignTop
                                        }
                                        ModelListSelection {
                                            id: stringSelection

                                            focus: true
                                            focusPolicy: Qt.StrongFocus
                                            Layout.fillWidth: true
                                            Layout.rightMargin: 20
                                            selectionModel: stringListScope.value
                                            model: stringListScope.possibleValues
                                            KeyNavigation.tab: stringListScope.index < repeater.count ? repeater.itemAt(stringListScope.index + 1) : repeater.itemAt(0)
                                            KeyNavigation.backtab: stringListScope.index > 0 ? repeater.itemAt(stringListScope.index - 1) : repeater.itemAt(repeater.count - 1)
                                        }
                                    }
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
