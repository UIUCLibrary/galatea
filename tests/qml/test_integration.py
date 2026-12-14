import importlib.resources

from galatea.gui.qml import backend, process_actions

import pytest
from PySide6 import QtCore, QtQml

QML_IMPORT_NAME = "Galatea"
QML_IMPORT_MAJOR_VERSION = 0


@QtQml.QmlElement
class DummyAction(process_actions.ProcessingAction):
    def __init__(self, *args, **kwargs) -> None:
        super().__init__(*args, **kwargs)
        self.actionName = "dummy"

    def process_data(self) -> None:
        print("Dummy action")


class TestApp:
    @pytest.fixture(autouse=True)
    def setup_engine(self):
        self.root = QtCore.QObject()
        self.engine = QtQml.QQmlApplicationEngine(self.root)
        self.engine.addImportPath(
            str(importlib.resources.files("galatea.gui.qml")),
        )
        qml_file = str(
            importlib.resources.files("galatea.gui.qml").joinpath("main.qml")
        )
        self.backend = backend.Backend()
        context = self.engine.rootContext()
        context.setContextProperty("backend", self.backend)
        self.engine.load(qml_file)
        assert self.engine.hasError() is False, (
            f"Error with {qml_file}: {self.engine.catchError().toString()}"
        )
        assert len(self.engine.rootObjects()) > 0

    def test_window_change(self, qtbot):

        root = self.engine.rootObjects()[0]

        assert root.property("windowTitle") != "Something else"
        root.setProperty("windowTitle", "Something else")
        assert root.property("windowTitle") == "Something else"

    def test_process_data(self, qtbot):
        root = self.engine.rootObjects()[0]
        model_processor = QtQml.QQmlProperty.read(root, "modelProcessor")
        action = DummyAction()
        list_ref = QtQml.QQmlListReference(model_processor, "enabledActions")
        assert all([
            list_ref.isValid(),
            list_ref.canAppend(),
            list_ref.canClear(),
            list_ref.canCount(),
        ])
        list_ref.clear()
        assert list_ref.count() == 0
        assert list_ref.append(action)
        assert list_ref.count() > 0
        with qtbot.wait_signal(model_processor.finished):
            model_processor.processData({"action": action})

    @pytest.fixture
    def main_window(self, qtbot):
        window = self.engine.rootObjects()[0]
        yield window
        report_dialog_window = QtQml.QQmlProperty.read(window, "notification")
        assert report_dialog_window
        if QtQml.QQmlProperty.read(report_dialog_window, "visible"):
            button_box = report_dialog_window.findChild(
                QtCore.QObject, "buttonBox"
            )
            assert button_box
            with qtbot.wait_signal(report_dialog_window.visibleChanged):
                report_dialog_window.close()
            assert (
                QtQml.QQmlProperty.read(report_dialog_window, "visible")
                is False
            )
