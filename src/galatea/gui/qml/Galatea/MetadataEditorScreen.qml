import QtQuick
import QtQuick.Dialogs
import "./Dialogs"

MetadataEditorScreenForm {
    id: form

    property url fileName: ""
    property variant dialect: null
    property alias tools: form.toolBar
    property alias processConfigure: processConfigure

    signal saveFileAs(url fileName)
    signal openFile(url fileName)
    signal processData(var processRequest)

    function handleSaveRequest() {
        if (form.fileName === "") {
            form.saveAs();
        } else {
            console.log(form.fileName);
            console.log("Saving existing file |" + form.fileName + "|");
            form.saveFileAs(form.fileName);
        }
    }
    function saveAs() {
        if (form.state === "empty") {
            console.log("Can not save an empty table");
        } else {
            saveFileDialog.open();
        }
    }

    states: [
        State {
            name: "empty"
            when: form.model ? form.model.count === 0 : true
        },
        State {
            name: "loading"
        },
        State {
            name: "unmodified"
        },
        State {
            name: "modified"
        }
    ]

    toolBar {
        // processButton is not visible until process commands has more than just clean
        processButton.visible: false
        cleanButton.enabled: form.state !== "empty"
        saveButton.enabled: form.state === "modified"
    }
    FileDialog {
        id: openFileDialog

        title: "Please choose a tsv metadata file"
        nameFilters: ["Tab-Separated Value files files (*.tsv)", "All files (*)"]

        onAccepted: {
            form.fileName = openFileDialog.selectedFile;
        }
    }
    FileDialog {
        id: saveFileDialog

        title: "Please choose a tsv metadata file"
        fileMode: FileDialog.SaveFile
        nameFilters: ["Tab-Separated Value files files (*.tsv)", "All files (*)"]

        onAccepted: {
            form.saveFileAs(saveFileDialog.selectedFile);
        }
    }
    ConfigureClean {
        id: processConfigure

        objectName: "processConfigure"
        visible: false

        onAccepted: data => {
            form.processData(data);
        }
    }
    Connections {
        function onFileSaveRequested() {
            form.saveFileRequested();
        }
        function onCleanRequested() {
            processConfigure.show();
        }

        target: form.toolBar
    }
    Connections {
        function onSaveFileRequested() {
            form.handleSaveRequest();
        }
        function onFileNameChanged() {
            form.openFile(form.fileName);
        }
        function onOpenFileRequested() {
            openFileDialog.open();
        }

        target: form
    }
    Connections {
        function onFileOpenRequested() {
            form.openFileRequested();
        }

        target: form.toolBar
    }
}
