"""Table Application."""

from __future__ import annotations

import functools
import importlib.resources
import os
import sys
from typing import Optional, Callable, TYPE_CHECKING, List, Set

from PySide6 import QtGui, QtQml, QtCore
from galatea.gui.qml import error_handling as qml_exceptions

if TYPE_CHECKING:
    from PySide6.QtQml import QQmlApplicationEngine, QQmlEngine, QQmlComponent
    from galatea.gui.qml.backend import Backend


def get_icon() -> str:
    """Return the path to the application icon."""
    return str(importlib.resources.files("galatea").joinpath("galatea.ico"))


def configure_root_window_with_window_title(
    component: QQmlComponent, window_title: str
) -> Optional[QtCore.QObject]:
    """Configure the root object of the QML component with a window title."""
    return component.createWithInitialProperties({
        "windowTitle": window_title,
    })


def create_component(file: str, engine: QQmlEngine) -> QtQml.QQmlComponent:
    """Create a QML component from a file."""
    engine.addImportPath(str(importlib.resources.files("galatea.gui.qml")))
    component = QtQml.QQmlComponent(engine, QtCore.QUrl.fromLocalFile(file))
    if component.isError():
        raise qml_exceptions.QMLLoadingError(
            file=str(file), errors=component.errors()
        )
    return component


def set_app_icon(app: QtGui.QGuiApplication, icon: str) -> None:
    """Set application icon."""
    app.setWindowIcon(QtGui.QIcon(str(icon)))


def setup_qml_import_path(
    engine: QtQml.QQmlEngine, possible_locations: Optional[Set[str]] = None
) -> None:
    """Set up the QML import path for the engine to run Galatea."""
    possible_locations: Set[str] = possible_locations or {
        str(importlib.resources.files("galatea.gui.qml")),
        os.path.join(os.getcwd(), "qml"),
        os.path.join(os.getcwd(), "..", "qml"),
        os.path.join(QtCore.QCoreApplication.applicationDirPath(), "qml"),
    }
    for location in possible_locations:
        if os.path.exists(location):
            print(f"Adding qml import path {location}")
            engine.addImportPath(location)
            assert os.path.normpath(location) in {
                os.path.normpath(p) for p in engine.importPathList()
            }


class TableAppBuilder:
    """Table Application configuration builder."""

    create_component_strategy = create_component
    configure_root_object_strategy: Callable[
        [QQmlComponent], Optional[QtCore.QObject]
    ] = functools.partial(
        configure_root_window_with_window_title,
        window_title="Metadata Editor with Python backend",
    )
    set_app_icon_strategy = set_app_icon
    setup_qml_import_path_strategy = setup_qml_import_path

    def __init__(self, app: QtGui.QGuiApplication, **kwargs) -> None:
        """Initialize the TableAppBuilder."""
        super().__init__()
        self.app = app
        self.icon: Optional[str] = kwargs.get("icon", None)
        self.backend: Optional[Backend] = kwargs.get("backend", None)
        self.engine: Optional[QQmlApplicationEngine] = kwargs.get(
            "engine", None
        )

        self.entry_point: Optional[str] = kwargs.get("entry_point", None)
        self.post_tasks: List[Callable[[QtCore.QObject], None]] = []

    def set_app_icon(self, app: QtGui.QGuiApplication) -> None:
        """Set the application icon."""
        if not self.icon:
            raise RuntimeError("Icon not initialized")
        TableAppBuilder.set_app_icon_strategy(app, self.icon)

    def add_post_creation_task(
        self, task: Callable[[QtCore.QObject], None]
    ) -> None:
        """Add a task to be executed after the QML engine is initialized."""
        self.post_tasks.append(task)

    def set_up_engine(self) -> None:
        """Set up the QML engine with the backend."""
        if not self.engine:
            raise RuntimeError("Engine not initialized")

        self.engine.quit.connect(self.app.quit)

        TableAppBuilder.setup_qml_import_path_strategy(self.engine)

        if not self.backend:
            raise RuntimeError("Backend not initialized")

        self.engine.rootContext().setContextProperty(
            "backend",
            self.backend,
        )
        # prevent the issue with python object being removed too soon when exiting
        self.app.aboutToQuit.connect(self.engine.deleteLater)

        self.app.aboutToQuit.connect(
            lambda: QtCore.QThreadPool.globalInstance().waitForDone()
        )

    def create_component(self, file: str) -> QQmlComponent:
        """Create a QML component from a file."""
        if not self.engine:
            raise RuntimeError("Engine not initialized")
        return TableAppBuilder.create_component_strategy(file, self.engine)

    def configure_root_object(
        self, component: QQmlComponent
    ) -> Optional[QtCore.QObject]:
        """Configure the root object of the application."""
        return TableAppBuilder.configure_root_object_strategy(
            component,
        )

    def build(self) -> None:
        """Build the application."""
        self.set_up_engine()
        if not self.entry_point:
            raise ValueError("entry_point required to build application")
        component = self.create_component(self.entry_point)
        self.set_app_icon(self.app)
        root_object = self.configure_root_object(component)
        if not root_object:
            raise qml_exceptions.QMLLoadingError(file=str(self.entry_point))

        for task in self.post_tasks:
            task(root_object)


def get_qt_style(platform: str = sys.platform) -> str:
    """Get the Qt style based on the platform."""
    match platform:
        case "win32":
            return "Windows"
        case "darwin":
            return "macOS"
    return "Fusion"
