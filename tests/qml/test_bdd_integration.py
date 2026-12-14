import csv

import pytest
from pytest_bdd import scenario, given, when, then, parsers
from PySide6 import QtCore, QtQml, QtTest
from galatea.gui.qml import backend as qml_backend
import importlib.resources


@scenario(
    "clean.feature", "Clean a tsv file with duplicates values in content"
)
def test_clean_tsv():
    pass


@scenario(
    "clean.feature",
    "Clean a tsv file with duplicates values in content but open another file before saving",
)
def test_clean_tsv_open_without_saving():
    pass


@pytest.fixture
def generated_test_files_path(tmp_path):
    path = tmp_path / "generated_test_files"
    path.mkdir()
    return path


@given(
    parsers.parse("Tsv file with duplicate values named {filename}"),
    target_fixture="test_file_with_duplicates",
)
def tsv_with_duplicates(generated_test_files_path, filename):
    test_file = generated_test_files_path / filename
    test_file.write_text(
        """uuid	parentId	preservationMasterPathname	preservationMasterFilename	preservationMasterUUID	accessMasterPathname	accessMasterFilename	accessMasterUUID	variant	pageNumber	subpageNumber	published	contentdmAlias	contentdmPointer	IGNORE	Title	Alternative Title	Creator	Coverage-Spatial	Genre	Subject	Publisher	Date of Publication	Place of Publication	Scale	Language	Notes	Extent	Dimensions	Coordinates	rights:Rights	Rights Description	resourceType:Type	provider:Repository	Local Bib ID	Collection Title
8104f370-b18b-013c-4bcb-02d0d7bfd6e4-5											FALSE			0	Taylorville, Christian County, Illinois, May 1931	Taylorville, Ill.	Sanborn Map Company.	Illinois||Taylorville||Illinois||Taylorville||Taylorville (Ill.)	Maps.||Maps.||Maps.||Fire insurance maps.	Fire insurance||Fire risk assessment	Sanborn Map Company,	c1931.	New York :	Scale [ca. 1:600]. 50 ft. to one inch		Also shows factories, commercial occupancy of buildings, property boundaries and house and block numbers.||Fire insurance map hand colored to show building construction, locations of windows and doors, elevators, and available water facilities.||Sheet 1 includes symbol key, index, and location and index maps.||Partial cadastral map.	28 maps : col. ;	on sheets 65 x 55 cm.	(W 89⁰17ʹ40ʺ/N 39⁰32ʹ56ʺ)					99162599612205899	
355adbe0-b19c-013c-4bcb-02d0d7bfd6e4-7	8104f370-b18b-013c-4bcb-02d0d7bfd6e4-5	162/2204/99162599612205899/preservation/99162599612205899-002.tif	99162599612205899-002.tif	355adbe0-b19c-013c-4bcb-02d0d7bfd6e4-7	162/2204/99162599612205899/access/99162599612205899-002.jp2	99162599612205899-002.jp2	34fccd20-b19c-013c-4bcb-02d0d7bfd6e4-4	Page			TRUE			0	99162599612205899-002.tif																				
355adbe0-b19c-013c-4bcb-02d0d7bfd6e4-7	8104f370-b18b-013c-4bcb-02d0d7bfd6e4-5	162/2204/99162599612205899/preservation/99162599612205899-002.tif	99162599612205899-002.tif	355adbe0-b19c-013c-4bcb-02d0d7bfd6e4-7	162/2204/99162599612205899/access/99162599612205899-002.jp2	99162599612205899-002.jp2	34fccd20-b19c-013c-4bcb-02d0d7bfd6e4-4	Page			TRUE			0	99162599612205899-002.tif	Taylorville, Ill.	Sanborn Map Company.	Illinois||Taylorville||Illinois||Taylorville||Taylorville (Ill.)	Maps.||Maps.||Maps.||Fire insurance maps.	Fire insurance||Fire risk assessment	Sanborn Map Company,	c1931.	New York :	Scale [ca. 1:600]. 50 ft. to one inch		Also shows factories, commercial occupancy of buildings, property boundaries and house and block numbers.||Fire insurance map hand colored to show building construction, locations of windows and doors, elevators, and available water facilities.||Sheet 1 includes symbol key, index, and location and index maps.||Partial cadastral map.	28 maps : col. ;	on sheets 65 x 55 cm.	(W 89⁰17ʹ40ʺ/N 39⁰32ʹ56ʺ)						
        """.strip(),
        encoding="utf-8",
    )
    with open(str(test_file), mode="r", encoding="utf-8") as file:
        reader = csv.DictReader(file, dialect="excel-tab")
        rows = list(reader)
    assert rows[0]["Genre"] == "Maps.||Maps.||Maps.||Fire insurance maps."
    return test_file


@given(
    "I have an output directory to save the cleaned tsv file",
    target_fixture="output_directory",
)
def have_a_output_directory(tmp_path):
    # out_file = main_screen.findChild(QtCore.QObject, "outputFile")
    sub_dir = tmp_path / "generated"
    sub_dir.mkdir()
    return sub_dir


@given("I have opened the application", target_fixture="main_screen")
def setup_application(qtbot):
    root = QtCore.QObject()
    engine = QtQml.QQmlApplicationEngine(root)
    engine.addImportPath(
        str(importlib.resources.files("galatea.gui.qml")),
    )
    qml_file = str(
        importlib.resources.files("galatea.gui.qml").joinpath("main.qml")
    )
    backend = qml_backend.Backend()
    context = engine.rootContext()
    context.setContextProperty("backend", backend)
    engine.load(qml_file)
    assert engine.hasError() is False, (
        f"Error with {qml_file}: {engine.catchError().toString()}"
    )
    assert len(engine.rootObjects()) > 0
    window = engine.rootObjects()[0]
    main_screen = window.findChild(QtCore.QObject, "mainScreen")
    yield main_screen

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
            QtQml.QQmlProperty.read(report_dialog_window, "visible") is False
        )


@when("I open the clean dialog box")
def open_clean_dialog_box(qtbot, main_screen):
    toolbar = QtQml.QQmlProperty.read(main_screen, "tools")
    assert toolbar
    process_configure_dialog_window = main_screen.findChild(
        QtCore.QObject, "processConfigureDialogBox"
    )
    with qtbot.wait_signal(process_configure_dialog_window.visibleChanged):
        clean_button = QtQml.QQmlProperty.read(toolbar, "cleanButton")
        assert clean_button
        clean_button.click()


@then("the clean dialog box should be displayed")
def clean_clean_dialog_box_is_visible(main_screen):
    process_configure_dialog_window = main_screen.findChild(
        QtCore.QObject, "processConfigureDialogBox"
    )
    assert process_configure_dialog_window

    assert (
        QtQml.QQmlProperty.read(process_configure_dialog_window, "visible")
        is True
    )


@when("set the clean options")
def set_clean_options(main_screen, qtbot):
    process_configure_dialog_window = main_screen.findChild(
        QtCore.QObject, "processConfigureDialogBox"
    )
    assert process_configure_dialog_window
    repeater = process_configure_dialog_window.findChild(
        QtCore.QObject, "repeater"
    )
    assert repeater

    repeater = process_configure_dialog_window.findChild(
        QtCore.QObject, "repeater"
    )
    assert repeater.objectName() == "repeater"
    item = QtCore.QMetaObject.invokeMethod(
        repeater,
        "itemAt",
        QtCore.Qt.DirectConnection,
        QtCore.Q_RETURN_ARG("QQuickItem*"),
        QtCore.Q_ARG(int, 0),
    )
    assert item.objectName() == "Fields"
    selection_delegate = item.findChild(QtCore.QObject, "modelListSelection")
    assert selection_delegate
    view = QtQml.QQmlProperty.read(selection_delegate, "view")
    assert view
    view.forceActiveFocus()
    contextMenu = QtQml.QQmlProperty.read(selection_delegate, "contextMenu")
    assert contextMenu
    QtTest.QTest.qWaitForWindowExposed(process_configure_dialog_window)
    with qtbot.wait_signal(contextMenu.visibleChanged):
        assert view.objectName() == "listView"
        pos = view.mapToScene(view.boundingRect().center()).toPoint()
        assert process_configure_dialog_window.isWindowType()
        QtTest.QTest.mouseClick(
            process_configure_dialog_window,
            QtCore.Qt.MouseButton.RightButton,
            QtCore.Qt.KeyboardModifier.NoModifier,
            pos,
        )
    select_all_times = contextMenu.findChild(
        QtCore.QObject, "selectAllMenuItem"
    )
    assert select_all_times

    QtTest.QTest.mouseClick(
        process_configure_dialog_window,
        QtCore.Qt.MouseButton.LeftButton,
        QtCore.Qt.KeyboardModifier.NoModifier,
        select_all_times.mapToScene(
            select_all_times.boundingRect().center()
        ).toPoint(),
    )


@when(parsers.parse("I load {filename} into the application"))
def load_tsv_file(main_screen, qtbot, generated_test_files_path, filename):
    file_to_load = generated_test_files_path / filename
    assert file_to_load.exists()
    with qtbot.wait_signal(main_screen.fileLoaded):
        main_screen.openFile.emit(QtCore.QUrl.fromLocalFile(str(file_to_load)))


@when("I click the ok button")
def click_clean_dialog_ok(qtbot, main_screen):
    process_configure_dialog_window = main_screen.findChild(
        QtCore.QObject, "processConfigureDialogBox"
    )
    assert process_configure_dialog_window
    button_box = process_configure_dialog_window.findChild(
        QtCore.QObject, "buttonBox"
    )
    assert button_box
    modelProcessor = QtQml.QQmlProperty.read(
        main_screen.parent(), "modelProcessor"
    )
    assert modelProcessor
    with qtbot.wait_signal(modelProcessor.finished):
        button_box.accepted.emit()
    report_dialog_window = QtQml.QQmlProperty.read(
        main_screen.parent(), "notification"
    )
    #
    assert report_dialog_window
    if QtQml.QQmlProperty.read(report_dialog_window, "visible"):
        button_box = report_dialog_window.findChild(
            QtCore.QObject, "buttonBox"
        )
        assert button_box
        with qtbot.wait_signal(report_dialog_window.visibleChanged):
            report_dialog_window.close()
        assert (
            QtQml.QQmlProperty.read(report_dialog_window, "visible") is False
        )


@when(
    parsers.parse("I save the current document as a new file named {filename}")
)
def save_file(main_screen, output_directory, filename):
    out_file = output_directory / filename
    main_screen.saveFileAs.emit(QtCore.QUrl.fromLocalFile(str(out_file)))
    assert out_file.exists()


@then(parsers.parse("{filename} file should contain the cleaned tsv data"))
def tsv_file_was_cleaned(output_directory, filename):
    expected_file = output_directory / filename
    assert expected_file.exists()
    with open(str(expected_file), mode="r", encoding="utf-8") as file:
        reader = csv.DictReader(file, dialect="excel-tab")
        rows = list(reader)
    assert rows[0]["Genre"] == "Maps||Fire insurance maps"


@then("trying to load another file triggers a confirmation dialog box")
def loading_triggers_confirmation(main_screen, qtbot):

    confirm_dialog = main_screen.findChild(
        QtCore.QObject, "confirmDialogDialogBox"
    )
    with qtbot.waitSignal(confirm_dialog.visibleChanged):
        main_screen.openFileRequested.emit()
