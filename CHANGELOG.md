## v0.7.10.dev0 (2026-12-14)

## v0.7.9 (2026-12-14)

### Feat

- Ask user to confirm if opening file with unsaved changes
- clean command has options
- exit application on unhandled error
- clean button
- Added clean command to toolbar
- fatal errors in table editor provide details
- unsaved changes in table editor highlight the cell

### Fix

- set up qml import paths properly
- only show the file name in the window header
- exit shows the Galatea in menu
- menu item for unimplemented "New file" feature removed
- fatal errors are passed to exit_with_fatal_error with the correct number of values
- unable to select tsv file from the speedwagon frontend
- stop printing out the debug message "compare" to the console
- authorized-terms check validate tsv before running

### Refactor

- use pytest bdd for integration tests
- simplified models

## v0.7.7 (2026-10-30)

### Fix

- fix speedwagon frontend not loading on windows

## v0.7.6 (2026-10-29)

### Fix

- running speedwagon frontend ensures required files on startup

## v0.7.5 (2026-10-12)

### Fix

- don't crash on missing Qt version metadata

## v0.7.4 (2026-10-12)

### Feat

- add traceback printing when debugging failure to launch gui

## v0.7.3 (2026-10-12)

### Feat

- DEBUG_GALATEA environment variable for debugging galatea gui

### Fix

- pyside6 support restored for macos versions before 14

## v0.7.1 (2026-10-12)

### Feat

- --verbose provides more information when trying to start galatea gui if fails
- --verbose provides more information when trying to start galatea gui if fails
- galatea.gui is not an executable module

## v0.7.0 (2026-10-01)

### Feat

- Merge Data: Merge from GetMarc displays logging info
- tsv file editor
- Added icon to source repository
- improve AuthorizedTermsCheck performance

### Fix

- Authorized Terms: Resolve no longer crashes speedwagon frontend

### Refactor

- speedwagon plugins can be used without Qt

## v0.6.2 (2026-09-16)

### Fix

- fixed opening files in browser not working

## v0.6.1 (2026-07-27)

### Fix

- Skipped rows no longer create a double record on output

## v0.6.0 (2026-07-10)

### Feat

- add speedwagon gui interface

## v0.5.2 (2026-07-01)

### Feat

- use pylock.toml when creating standalone builds
- Merge data command will continue writing to files on non-fatal exception.
- write_new_rows_to_file now verifies rows are valid

### Fix

- merging rows without Local Bib ID will be skipped instead of crashing
- handle jinja2.exceptions.TemplateError in jinja templates
- _sniff_tsv_dialect defaults tsv file dialog with double quotes.
- better error messages for jinja template throwing a TypeError Exception
- extra mappings in a mapping toml only produces a warning

### Refactor

- updated .pre-commit-config.yaml to new standard

## v0.5.0 (2025-10-29)

### BREAKING CHANGE

- jinja template changed to allow for multiple subfields with the same code letter

### Feat

- all files open and write in utf-8
- jinja template changed to allow for multiple subfields with the same code letter
- added py.typed to package

### Refactor

- use constant for marc namespace

## v0.4.2 (2025-10-14)

### Feat

- jinja template expressions can be written on multiple lines

## v0.4.1 (2025-08-27)

### Feat

- add experimental Jinja2 support for merging data

### Fix

- merge_data.read_mapping_toml_data catches bad toml formatting

## v0.4.0 (2025-07-23)

### Feat

- galatea can merge data from alma records
- galatea uses a config to configure application
- Added 'authorized-terms check' subcommand as a replacement for `authority-check`
- resolving authorized terms with verbose will show diff
- authorized-terms command

### Fix

- init-mapper subcommand is now formatted correctly
- resolve_authorized_terms sniffs input tsv file dialect to match output if unknown dialect
- tab completion support added via argcomplete

## v0.3.1 (2025-03-06)

### Feat

- Remove relator terms
- Remove double quotations from notes fields
- add argcomplete support
- authority-check command added
- clean-tsv prints diff when --verbose flag is used
- Trailing periods are removed in the following fields: 650, 651, 655, 600, 610, 611, 700, 710, and 711
- Double dashes -- are removed and spaces are added after punctuation in the 710 field
- double dashes -- are replace with spaces in 610 field.
- Remove trailing punctuation 300
- Remove trailing punctuation from 260 and 264 fields
- tsv-clean removes brackets appearing in 260 and 264 fields
- Question marks from 260 and 264 fields

### Fix

- error message is shown when galatea is run without a subcommand

### Refactor

- Move tsv related functions into own module
- Use RowTransformer()

## v0.2.0 (2025-01-15)

## v0.1.0 (2024-10-08)

### BREAKING CHANGE

- if no output is selected with clean-tsv, it's assumed to be inplace

### Feat

- clean-tsv cleans up tsv file

### Fix

- version information is retained within the standalone distributions
