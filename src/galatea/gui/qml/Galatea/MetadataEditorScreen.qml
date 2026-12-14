import Galatea
import QtQuick
import QtQuick.Dialogs
import "./Dialogs"

MetadataEditorScreenForm {
    id: form

    property url fileName: ""
    property variant dialect: null
    property alias tools: form.toolBar
    property alias processConfigure: processConfigure
    property GalateaActionsManager actionsManager: defaultActionsManager

    signal saveFileAs(url fileName)
    signal openFile(url fileName)
    signal fileLoaded()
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

    GalateaActionsManager {
        id: defaultActionsManager
    }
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
    VerifyDiscardingChanges {
        id: confirmDiscardDialog
        objectName: "confirmDialogDialogBox"
        onAccepted: {
            confirmDiscardDialog.close();
            openFileDialog.open();
        }
        onRejected: {
            confirmDiscardDialog.close();
        }
    }
    Window {
        id: processWindows

        title: "Cleaning tsv"
        modality: Qt.WindowModal
        flags: Qt.Dialog | Qt.FramelessWindowHint
        color: palette.active.window
        width: 400
        height: 400
        minimumWidth: 300
        minimumHeight: 300
        objectName: "processConfigureDialogBox"

        ConfigureClean {
            id: processConfigure

            anchors.fill: parent
            objectName: "processConfigure"

            onRejected: () => {
                processWindows.close();
            }
            onAccepted: data => {
                form.processData(data);
                processWindows.close();
            }
        }
    }
    Connections {
        function onFileSaveRequested() {
            form.saveFileRequested();
        }
        function onCleanRequested() {
            const actionName = "clean";
            const action = form.actionsManager.getActionByName(actionName);
            if (!action) {
                console.error("No action found for " + actionName);
                return;
            }
            processConfigure.settings = form.actionsManager.getActionSettings(action, form.model);
            processWindows.show();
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
            if(form.state === "modified") {
                confirmDiscardDialog.open();
            } else {
                openFileDialog.open();
            }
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
