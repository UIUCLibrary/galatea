import QtQuick
import QtQuick.Controls

TextField {
    id: root

    property string label: ""
    property alias value: root.text
}
