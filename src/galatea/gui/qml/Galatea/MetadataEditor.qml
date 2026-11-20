pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQml
import "MetadataEditor.js" as Script

// import Galatea 1.0

Item {
    id: root

    property alias tableModel: tableView.model
    property alias table: tableView
    property color headingCellColor: palette.button
    property color headingTextColor: palette.buttonText
    property color cellColor: palette.base
    property color cellColorSelected: palette.highlight
    property color cellTextColor: palette.text
    property color borderColor: palette.mid

    implicitWidth: 600
    implicitHeight: 400

    Rectangle {
        color: root.headingCellColor

        anchors {
            top: horizontalHeader.top
            left: horizontalHeader.left
            right: root.right
            bottom: horizontalHeader.bottom
        }
    }
    HorizontalHeaderView {
        id: horizontalHeader

        syncView: tableView
        anchors.top: parent.top

        delegate: HeaderDelegate {
            id: headerDelegate

            headingCellColor: root.headingCellColor

            TapHandler {
                onTapped: {
                    Script.selectColumnCells(tableView, headerDelegate.model.column);
                }
            }
        }
    }
    Rectangle {
        color: palette.base

        anchors {
            top: horizontalHeader.bottom
            bottom: root.bottom
            left: root.left
            right: root.right
        }
    }
    TableView {
        id: tableView

        selectionBehavior: TableView.SelectCells
        boundsBehavior: Flickable.StopAtBounds
        editTriggers: TableView.SingleTapped | TableView.EditKeyPressed
        clip: true

        selectionModel: ItemSelectionModel {
            model: tableView.model
        }
        model: SampleModel {
        }
        delegate: CellDelegate {
            id: tableCell

            padding: 2
        }
        ScrollBar.horizontal: ScrollBar {
            policy: ScrollBar.AsNeeded // Options: AlwaysOn, AlwaysOff, AsNeeded
        }
        ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded // Options: AlwaysOn, AlwaysOff, AsNeeded
        }

        Keys.onPressed: event => Script.handelKeyPressed(event)
        Component.onCompleted: () => forceActiveFocus()

        anchors {
            top: horizontalHeader.bottom
            bottom: root.bottom
            left: root.left
            right: root.right
        }
        SelectionRectangle {
            target: tableView
            selectionMode: SelectionRectangle.Drag
            enabled: false

            onDraggingChanged: {
                console.debug("Selection of multiple cells not yet implemented");
            }
        }
        // NOTE: This to be added later
        // TapHandler{
        //     acceptedButtons: Qt.RightButton
        //     onTapped: {
        //         if (tableView.selectionModel.selectedIndexes.length === 0) {
        //
        //         } else {
        //             contextMenu.targetRows = tableView.selectionModel.selectedIndexes
        //         }
        //         // console.debug("context menu is not implemented")
        //         contextMenu.popup()
        //     }
        // }
        // MetadataEditorContextMenu{
        //     id: contextMenu
        // }
    }
}
