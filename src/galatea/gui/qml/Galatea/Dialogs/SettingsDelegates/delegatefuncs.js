function updateModelValue(model, delegate) {
    model.value = delegate.value
}

function getDelegateFileByName(delegateName) {
    switch(delegateName){
        case "textEditDelegate":
            return Qt.resolvedUrl("TextEditDelegate.qml")
        case "booleanDelegate":
            return Qt.resolvedUrl("BooleanDelegate.qml")
        default:
            console.error('invalid delegate type: "' + delegateName)
            return Qt.resolvedUrl("TextEditDelegate.qml")
    }
}