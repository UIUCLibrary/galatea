import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Window {
    id: root

    property alias text: informativeText.text

    signal closed

    function open() {
        root.visible = true;
    }

    flags: Qt.Dialog
    title: "Job Finished"
    modality: Qt.WindowModal
    color: palette.active.window
    width: 640
    height: 480

    onClosed: () => {
        root.title = "Job Finished";
        informativeText.text = "";
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10

        Rectangle {
            color: palette.base
            clip: true
            Layout.fillWidth: true
            Layout.fillHeight: true

            ColumnLayout {
                anchors {
                    fill: parent
                }
                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    ScrollBar.vertical.policy: ScrollBar.AsNeeded
                    bottomPadding: ScrollBar.horizontal.height
                    rightPadding: ScrollBar.vertical.width

                    Flickable {
                        contentWidth: informativeText.width
                        contentHeight: informativeText.height
                        boundsBehavior: Flickable.StopAtBounds
                        clip: true

                        Text {
                            id: informativeText

                            wrapMode: Text.WordWrap
                            text: ""
                            color: palette.text
                        }
                    }
                }
            }
        }
        DialogButtonBox {
            objectName: "buttonBox"
            standardButtons: DialogButtonBox.Close
            Layout.fillWidth: true

            onRejected: root.close()
        }
    }
    Shortcut {
        sequences: [StandardKey.Cancel, "Return", "Enter"] // Covers main Return and numpad Enter

        onActivated: root.close()
    }
}
