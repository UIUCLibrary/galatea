import QtQuick
import QtQuick.Controls
Dialog {
    id: confirmDiscardDialog
    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape
    anchors.centerIn: Overlay.overlay
    header: Label {
        text: "Are you sure?"
        font.bold: true
        font.pixelSize: 18
        padding: 20
        bottomPadding: 0
    }
    contentItem: Label {
        text: "Your document contains unsaved changes."
        padding: 20
    }
    footer: DialogButtonBox {
        standardButtons: DialogButtonBox.Yes | DialogButtonBox.No
    }
}