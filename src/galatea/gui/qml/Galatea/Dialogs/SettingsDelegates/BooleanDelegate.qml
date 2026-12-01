import QtQuick
import QtQuick.Controls

CheckBox {
    id: root

    property alias label: root.text
    property alias value: root.checked

    text: label
    checked: value ? value : false
}
