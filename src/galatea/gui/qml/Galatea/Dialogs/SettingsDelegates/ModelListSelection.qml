pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

FocusScope {
    id: root

    property alias model: delegateModel.model
    property alias view: listView
    property alias contextMenu: contextMenu
    property int maxItemsShown: 4
    property string label: ""
    property ListModel selectionModel: onlySelected

    function updateSelectedValues() {
        selectionModel.clear();
        for (let i = 0; i < selectedGroup.count; i++) {
            const item = selectedGroup.get(i);
            if (item.inSelected) {
                selectionModel.append({
                    "value": item.model.modelData.value,
                    index: item.model.modelData.index
                });
            }
        }
    }

    objectName: "modelListSelection"
    implicitWidth: contentLayout.implicitWidth
    implicitHeight: contentLayout.implicitHeight

    ListModel {
        id: onlySelected
    }
    ColumnLayout {
        id: contentLayout

        anchors.fill: parent
        implicitHeight: listView.contentHeight

        Rectangle {
            id: listContainer

            color: palette.base
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: listView.contentHeight
            Layout.maximumHeight: (listView.contentHeight / listView.count) * root.maxItemsShown

            DelegateModel {
                id: delegateModel

                groups: [
                    DelegateModelGroup {
                        id: selectedGroup

                        name: "selected"
                        includeByDefault: false

                        onChanged: {
                            root.updateSelectedValues();
                        }
                    }
                ]
                delegate: CheckDelegate {
                    id: item

                    required property var modelData
                    required property int index

                    text: modelData["value"]
                    width: listView.width - (scrollBar.visible ? scrollBar.width : 0)
                    checked: item.DelegateModel.inSelected
                    focusPolicy: Qt.StrongFocus
                    focus: index === 0

                    onCheckedChanged: {
                        item.DelegateModel.inSelected = checked;
                    }
                }
            }
            GroupBox {
                anchors.fill: parent
                clip: true
                topPadding: 1
                bottomPadding: 1
                leftPadding: 1
                rightPadding: 1

                Menu {
                    id: contextMenu

                    objectName: "contextMenu"

                    MenuItem {
                        text: "Select All"
                        objectName: "selectAllMenuItem"

                        onTriggered: {
                            if (delegateModel.model.count > 0) {
                                delegateModel.items.addGroups(0, delegateModel.model.count, "selected");
                            }
                        }
                    }
                    MenuItem {
                        text: "Deselect All"

                        onTriggered: {
                            if (selectedGroup.count > 0) {
                                selectedGroup.remove(0, selectedGroup.count);
                            }
                        }
                    }
                }
                TapHandler {
                    acceptedButtons: Qt.RightButton

                    onTapped: {
                        contextMenu.popup();
                    }
                }
                ListView {
                    id: listView

                    objectName: "listView"
                    anchors.fill: parent
                    boundsBehavior: Flickable.StopAtBounds
                    spacing: 1
                    model: delegateModel

                    ScrollBar.vertical: ScrollBar {
                        id: scrollBar

                        policy: listView.count > 0 ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
                    }
                }
            }
        }
    }
}
