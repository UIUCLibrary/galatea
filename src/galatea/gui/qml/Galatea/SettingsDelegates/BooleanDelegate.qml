import QtQuick
import QtQuick.Controls

CheckBox {
    id: root
    function onValueUpdated(value) {
        print("here")
    }
    // required property bool itemIndex
    // property string label: "ASDads"
    property alias label: root.text
    property alias value: root.checked
    // required property string label
    // required property bool startingValue
    text: label
    checked: value ? value : false
    // Layout.fillWidth: true
    // onToggled: {
    //     // onValueUpdated(checked)
    //     sourceModel.setProperty(itemIndex, "value", checked)
    // }
}