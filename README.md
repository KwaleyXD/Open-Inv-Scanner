# Inventory Scanner

Inventory Scanner is a Flutter app for counting stock against imported
inventory sheets. It imports a product catalog and text-based PDF count sheets,
records counts using a camera, a keyboard-wedge scanner, or manual entry, and
exports an inventory-system CSV.

Counts are stored in a local SQLite database. The app does not implement
accounts, server synchronization, or cloud backup.

## Contents

- [Features](#features)
- [Setup and platform support](#setup-and-platform-support)
- [Using the app](#using-the-app)
- [Import and export formats](#import-and-export-formats)
- [Data and architecture](#data-and-architecture)
- [Dependencies](#dependencies)
- [Development](#development)
- [Troubleshooting](#troubleshooting)
- [Licensing](#licensing)

## Features

- Import a master product catalog and one or more count sheets.
- Keep each sheet's quantities separate, and resume a saved count.
- Scan with a camera or a Bluetooth/USB HID scanner; adjust quantities manually.
- Search and filter by status, category, or screen size, and change sort order.
- Review progress, edit count details, mark a count done, and export a CSV.
- Use Material 3 themes with system dynamic colors where available and a
  red-seeded fallback. Roboto fonts and scan sounds are bundled with the app.

## Setup and platform support

### Prerequisites

- A [Flutter SDK](https://docs.flutter.dev/get-started/install) with Dart
  `>=3.14.0 <4.0.0`, as required by [pubspec.yaml](pubspec.yaml). The current
  [lockfile](pubspec.lock) also requires Flutter `>=3.47.0`; Flutter 3.50.1
  with Dart 3.14.0 is the validation baseline for this checkout.
- The build tools for the target platform. For Android, install the Android SDK
  and a JDK compatible with the project's Gradle configuration. The project
  targets Java and Kotlin 17. Building for iOS requires macOS and Xcode.
- A camera-enabled device for camera scanning, or a scanner configured as a
  keyboard for HID scanning. A physical device is recommended for camera tests.
- An appropriate license for the PDF dependency; see [Licensing](#licensing).

Run `flutter doctor -v` to check the local toolchain. Initial dependency and
platform-tool downloads require network access.

### Run the app

From the project directory:

```bash
flutter pub get
flutter devices
flutter run
```

Select the desired device when prompted, or pass its ID to
`flutter run -d <device-id>`, replacing `<device-id>` with the listed ID.

### Platform considerations

The repository includes Flutter runner scaffolding for several platforms. That
does not mean every feature is configured or supported on every platform:

| Platform | Current considerations |
| --- | --- |
| Android | Camera scanning uses `mobile_scanner`; its Android plugin declares the camera permission. The app's minimum SDK follows Flutter's Gradle configuration and plugin requirements. |
| iOS | The project targets iOS 15 and includes a camera usage description in [Info.plist](ios/Runner/Info.plist). Grant camera access when prompted. |
| macOS | The scanner plugin supports macOS, but the current runner does not declare camera usage or the necessary camera/file-access entitlements. Photo capture also needs an `image_picker` desktop camera delegate, which this app does not configure. |
| Linux and Windows | The current `mobile_scanner` package does not provide a camera implementation for these platforms. Desktop photo capture also needs an `image_picker` camera delegate. Other workflows require platform-specific verification. |
| Web | The data layer uses `dart:io` and Drift's native SQLite backend; a web database implementation is not configured. The scanner plugin also does not support image analysis on web. |

See the platform setup and feature matrices for
[`mobile_scanner`](https://pub.dev/packages/mobile_scanner) and
[`image_picker`](https://pub.dev/packages/image_picker) when targeting another
platform or upgrading dependencies.

### Build an Android APK

```bash
flutter build apk --release
```

The universal APK is written to
`build/app/outputs/flutter-apk/app-release.apk`.

**Release builds currently use the debug signing key.** Configure a release
signing key and review the application ID in
[android/app/build.gradle.kts](android/app/build.gradle.kts) before distributing
an APK or publishing it to an app store.

## Using the app

1. **Import master data** (optional): select an `Items.csv` catalog, review the
   number of valid items, and choose **Import** or **Replace**. Import adds new
   barcodes and updates matches; Replace clears the existing master catalog.
   Import the catalog before the PDF if you want to use it to enrich missing
   product details.
2. **Import count sheet**: select a compatible PDF, review its line count, and
   choose **Import** to create a new count. See the warning about **Replace**
   in [Count sheet PDF](#count-sheet-pdf).
3. **Start counting**: select a sheet if more than one exists, confirm the
   title, date, location, and counter name, then select **Start**. Enter the
   date as `dd.MM.yyyy HH:mm`; a date without a time defaults to midnight.
4. Count using one or more of the methods below. Changes are saved to the
   selected sheet.
5. Open **View count results** to review progress, edit details, export, mark a
   count done, or delete it. Marking a count done is a manual status change;
   **Continue count** remains available.

### Camera and photo scanning

Select **Camera** and allow camera access:

- Live scans require at least 80% of the barcode to be inside the guide.
- **Automatic** processes codes as they are detected. A code must be
  absent for at least 1.8 seconds after its last sighting before it can count
  again, preventing a label held in view from counting repeatedly.
- **Manual** requires the bottom-center **Tap to scan** button before every
  successful scan, including the first. Unknown codes leave it armed so you
  can aim at the correct label. A deliberate tap allows the same label to be
  scanned again. The button changes color and icon while armed.
- **Minimum scan delay** sets the interval between successful live-camera
  scans, across all products, from **0.1 to 2.0 seconds** in 0.1-second steps.
  The default is 1.8 seconds. Unknown codes do not start this interval.
  This delay applies in both modes, in addition to Automatic's leave-frame
  protection. Mode and delay are kept for the current app session.
- **Torch** toggles the device's flashlight where supported.
- **Scan Photo** opens the camera app, analyzes the captured image, and lets
  you review detected matches and their quantities before adding them. Unknown
  codes are listed but cannot be selected.

A recognized barcode adds one unit. An unknown camera code is reported without
changing quantities. Sound and haptic feedback depend on device support; audio
is best-effort.

For an item without an EAN/UPC barcode, scanning its exact product code (SKU)
also adds one unit. This fallback works with the live camera, HID scanners,
and photo confirmation, but only for lines with an empty/missing barcode;
existing barcodes take priority. Product codes are case-sensitive and retain
punctuation. Scanning by SKU does not create an EAN/UPC for CSV export.

### Bluetooth or USB scanner

Select **Scanner**, connect a scanner in HID/keyboard-wedge mode, and configure
it to send **Enter** after each barcode. Keep the count screen active and the
search field unfocused. A match adds one unit; an unknown code displays a
banner.

The listener requires at least three characters and a maximum gap of 60 ms
between keys, including the final Enter. This helps distinguish a scanner from
ordinary typing.

### Manual counts, filters, and progress

- Use **+** and **-** on an item card, or tap its quantity to enter a
  non-negative whole number of up to six digits. Counts can exceed expected
  quantities but cannot go below zero.
- Search by barcode, SKU, or description. Filter by status, category, and size;
  sort by sheet order, size, discrepancy, or most recently updated.
- The progress display shows counted lines / total lines and counted units /
  expected units. A line is counted when its actual quantity is greater than
  zero; the displayed SKU totals count lines, not distinct SKU strings.
- **Uncounted** means actual quantity is zero; **Under** means it is positive
  but below expected; **Matched** means actual equals expected; **Over** means
  actual exceeds expected. A `0 / 0` line is both uncounted and matched.
- Cards use green for matched quantities, rose for over-counts, and the neutral
  surface for other quantities.

When multiple lines have the same barcode (or the same SKU without a barcode),
each scan increments the first line
in sheet order that is below its expected quantity. Once none are below
expected, further scans increment the first matching line in sheet order.

### Appearance

In **Settings**, choose **System**, **Light**, or **Dark**. The app uses a
platform dynamic color scheme where available, otherwise a scheme seeded with
`#9E0B0F`. Count-status colors are separate from that scheme. Theme selection
is held in memory and returns to **System** when the app restarts.

## Import and export formats

### Product master CSV

The importer expects UTF-8 text with a semicolon-separated header:

```text
Barcode;ProductName;UoM;SellingPrice
0001234567890;32" example display;pcs;24999
```

`SellingPrice` is an integer in cents; `24999` represents 249.99. Header
matching ignores case and surrounding whitespace, and a UTF-8 BOM is accepted.
Barcode values are kept as text.

This is the source system's format, not a general RFC 4180 CSV parser: quotes
are treated as literal characters and quoted multiline fields are not
supported. Semicolons between the barcode and the final two fields are treated
as part of the product name.

Blank lines, rows with fewer than four fields, blank or `_` barcodes, and rows
with a non-integer price are skipped. Duplicate barcodes within a file keep
the last occurrence. The preview count is the number of valid unique barcodes;
invalid rows are not reported individually.

### Count sheet PDF

The PDF importer is designed for the text-based Estonian-style
`Inventuuri loendusleht` export, not arbitrary PDFs or scanned images. It
locates the `EAN`, `Kirjeldus`, and `Ühiku` or `hind` column headings and uses
the extracted text positions to interpret rows. There is no OCR.

Numeric EAN-8, UPC-A (12 digits), EAN-13, and GTIN-14 values are retained as
barcode text, including leading zeroes. A line without one can still be counted
manually or by SKU and is exported in a separate manual-entry PDF. UPC-A and its
zero-prefixed EAN-13 representation match the same product during catalog lookup,
live/HID scanning, and photo confirmation; other leading zeroes are not removed.
Wrapped SKU and description cells are joined around their price/quantity row.
Where available, the importer extracts the document ID, location, printed date,
counter, categories, size information, and unit price.

It matches barcodes against the master catalog present at import time to fill
missing descriptions and derive sizes. Importing master data later does not
retroactively update displayed lines; CSV export uses the current catalog.

Sheets imported by older app versions must be reimported to recover previously
discarded UPC barcodes, wrapped rows, and PDF prices. Updating the app preserves
existing orders and quantities, but cannot reconstruct those missing fields.
Keep an existing count until its quantities have been transferred or verified
against the newly imported sheet.

**Replace is destructive.** The importer detects a document ID such as
`INV12345` in the PDF text or filename. Replace deletes every saved count whose
**current title** equals that ID, including its counted quantities, and then
imports the new sheet. A renamed count will not match its original ID unless
its title is changed back. Replace is unavailable when no document ID is
detected.

### Inventory CSV export

The results screen exports the selected count in sheet order with these columns:

```text
Barcode,ProductName,Inspector,Location,Quantity,UoM,SellingPrice
```

Every sheet row with an EAN is included, including zero counts. `Quantity` is the actual
count, not the expected quantity, and is written as `1.0`, `0.0`, etc.
`Inspector` and `Location` come from the editable count details.
`ProductName`, `UoM`, and `SellingPrice` come from the current master catalog.
`SellingPrice` stays in cents with a decimal suffix: `14999.0` means 149.99,
matching the inventory-system CSV format.

For a barcode missing from the catalog or sheet, export uses the PDF description
and saved unit price, with `TK` as the unit. Rows without a barcode (including
the placeholder `0`) are excluded from the BC CSV. Use **Export products without
EAN (PDF)** on the sheet's results card to save their product numbers, names and
actual counted quantities for manual entry. They do not require a selling price.
Export stops with an explicit error if any CSV row lacks a price;
it does not invent a zero price.
For older sheets with missing data, import the catalog or reimport the PDF.

Alternate EANs in the imported catalog count toward the same sheet product when
their catalog product names match exactly (case-sensitive). Similar names are
not matched, and a barcode-less PDF row is not assigned an EAN by guessing its
description. The PDF still supplies product numbers, expected quantities and
sheet categories/order; the catalog supplies export names, units and prices
when the sheet EAN matches.

Output is UTF-8 with a BOM, comma separated, and uses CRLF line endings;
fields are quoted when needed. Text fields beginning with `=`, `+`, `-`, `@`,
tab, or carriage return are prefixed with an apostrophe to reduce spreadsheet
formula interpretation.

When opening the file in a spreadsheet, import the Barcode column as text to
preserve leading zeroes. The export is not a database backup or a file that can
be imported into this app as a count sheet.

## Data and architecture

### Local storage

The database is named `inventory_scanner.sqlite` and is opened in the
platform's application documents directory. Its location depends on the
operating system. The app does not provide a database backup or restore flow;
export reports and use an appropriate device backup before removing app data or
uninstalling.

The Drift schema has three tables:

- `MasterItems`: catalog records keyed by barcode.
- `CountOrders`: sheet title, date, location, counter, and completion state.
- `CountLineItems`: per-order product details and expected/actual quantities.
  Deleting an order cascades to its lines.

Imported lines belong to their order and retain their own details rather than
looking them up from the catalog on every screen update.

### How the pieces fit together

```text
Home / counting / results screens
             |
     Riverpod providers
             |
    Import/export services and DAOs
             |
      Drift -> SQLite
```

- **State and dependencies:** Riverpod providers share the database and
  services, expose streams to the UI, and allow tests to replace real services
  with in-memory databases or fakes.
- **Local persistence:** SQLite keeps counts without requiring a server.
  Drift adds typed queries, transactions, and reactive updates; the trade-off
  is generated code and migration work when the schema changes. The native
  connection runs in a background isolate. Local storage does not provide
  multi-device sync or a built-in backup.
- **PDF and CSV imports:** parsing runs in a separate Dart isolate to avoid
  blocking the UI, and the result is previewed before database writes. PDF
  text positions help reconstruct columns, at the cost of depending on the
  expected ERP layout.
- **Files and photos:** `file_picker` provides document selection and export
  destinations, whereas `image_picker` captures an image using the system
  camera; these are different workflows.
- **Camera scanning:** `mobile_scanner` handles live detection and image
  analysis, while `image_picker` opens the system camera to capture a photo.
  The live preview is stopped during photo capture so both do not compete for
  the camera.
- **HID scanning:** Flutter keyboard events are buffered without a text field,
  avoiding the on-screen keyboard and requiring no scanner-specific plugin.
- **Material 3:** `material_ui` supplies the widgets, `dynamic_color` supplies
  supported platform palettes, and `CountStatusColors` keeps inventory status
  colors independent of the chosen palette.

### Project layout

```text
lib/
  main.dart                    App entry point and theme wiring
  core/theme/                  Material 3 theme and theme-mode state
  core/utils/                  Count-date formatting and parsing
  data/database/               Drift tables, DAOs, and generated code
  data/services/               CSV import/export and PDF import
  data/providers.dart          Shared database and service providers
  features/home/               Import, sheet selection, and settings
  features/counting/           Counting state, scanners, and item widgets
  features/results/            Saved counts and export actions
assets/fonts/                  Bundled Roboto fonts
assets/icon/                   Source artwork for platform app icons
assets/sounds/                 Scan success and error sounds
test/                          Data, scanning, and widget tests
```

The [app icon](assets/icon/app_icon.png) is the source artwork for the platform
icon files. Android packages include adaptive and legacy launcher icons; install
a newly built APK to update them (hot reload does not update launcher icons).
If a launcher still shows an old icon, remove and re-add the home-screen
shortcut or restart the launcher. Keep the app installed to preserve local data.
Linux uses the artwork for its window icon; desktop shortcuts require a
separately configured desktop entry.

## Dependencies

The tables describe direct dependencies declared in
[pubspec.yaml](pubspec.yaml), their roles in this project, and the declared
version constraints. [pubspec.lock](pubspec.lock) records the exact resolved
versions, including transitive dependencies. The explanations describe the
roles and trade-offs visible in the implementation.

### Runtime

| Dependency | Constraint | Role in this project |
| --- | --- | --- |
| [Flutter SDK](https://flutter.dev/) | SDK | Application framework, platform integration, keyboard events, and haptic feedback. |
| [material_ui](https://pub.dev/packages/material_ui) | `^1.1.0` | Material components, themes, and icons used by the UI. |
| [cupertino_icons](https://pub.dev/packages/cupertino_icons) | `^1.0.8` | Declared icon-font dependency; the current app code uses Material icons rather than `CupertinoIcons`. |
| [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) | `^3.5.0` | Shares services and reactive state between screens and permits dependency overrides in tests. |
| [drift](https://pub.dev/packages/drift) | `^2.35.4` | Typed SQLite tables, DAOs, transactions, and watched queries for locally persisted counts. |
| [sqlite3_flutter_libs](https://pub.dev/packages/sqlite3_flutter_libs) | `^0.6.0+eol` | Legacy dependency still declared in the manifest. The currently resolved `0.6.0+eol` is a no-op; transitive `sqlite3` 3.x supplies SQLite through Dart build hooks. |
| [path_provider](https://pub.dev/packages/path_provider) | `^2.1.6` | Finds the platform's application documents directory for the database. |
| [path](https://pub.dev/packages/path) | `^1.9.1` | Joins the database path and extracts PDF filenames portably. |
| [file_picker](https://pub.dev/packages/file_picker) | `^13.4.1` | Uses platform file dialogs to select imports and save CSV exports. |
| [syncfusion_flutter_pdf](https://pub.dev/packages/syncfusion_flutter_pdf) | `^35.2.13` | Extracts positioned PDF text used to reconstruct count-sheet rows; see its license requirements below. |
| [mobile_scanner](https://pub.dev/packages/mobile_scanner) | `^7.5.0` | Detects barcodes in live camera frames and analyzes captured photos on supported platforms. |
| [image_picker](https://pub.dev/packages/image_picker) | `^1.2.4` | Invokes the system camera to capture a photo for `mobile_scanner` to analyze. |
| [audioplayers](https://pub.dev/packages/audioplayers) | `^6.8.1` | Plays the bundled success and error sounds with low-latency players. |
| [dynamic_color](https://pub.dev/packages/dynamic_color) | `^2.1.0` | Supplies supported system color schemes; the app falls back to its seeded light/dark schemes. |

### Development and testing

| Dependency | Constraint | Role in this project |
| --- | --- | --- |
| [flutter_test](https://api.flutter.dev/flutter/flutter_test/) | SDK | Unit and widget test framework. |
| [flutter_lints](https://pub.dev/packages/flutter_lints) | `^6.0.0` | Recommended lint rules enabled by [analysis_options.yaml](analysis_options.yaml). |
| [drift_dev](https://pub.dev/packages/drift_dev) | `^2.35.3` | Generates Drift database and DAO code from the schema. |
| [build_runner](https://pub.dev/packages/build_runner) | `^2.17.1` | Runs the Drift code generator. |
| [dynamic_color_testing](https://pub.dev/packages/dynamic_color_testing) | `^1.0.0` | Mocks platform color palettes in theme widget tests. |

The implementation also uses Dart SDK libraries such as `dart:io`,
`dart:isolate`, and `dart:convert`; these do not need separate Pub dependencies.

## Development

Run static analysis and the full test suite from the project root:

```bash
flutter analyze
flutter test
```

For a focused test, for example:

```bash
flutter test test/features/counting_screen_test.dart
```

The tests cover import/export parsing, database queries and count updates,
scanner buffering and cooldown, counting widgets, and theme/results behavior.
Database tests use an in-memory SQLite database.

### Regenerate Drift code

After changing tables or DAOs, regenerate the checked-in
[app_database.g.dart](lib/data/database/app_database.g.dart):

```bash
dart run build_runner build
```

Review and commit the generated changes with the source changes. The database
currently has schema version 1 and no explicit upgrade migration. A schema
change that affects existing installations also needs a version change and a
tested migration; regenerating code alone does not migrate stored data.

## Troubleshooting

- **No items in the CSV preview:** check the exact header, delimiter, barcode,
  and integer price format. Invalid rows are skipped.
- **No count lines found in the PDF:** use the expected text-based ERP export;
  image-only PDFs and different table layouts are not supported.
- **Replace did not remove an earlier count:** it matches the detected document
  ID against the count's current title. Renamed titles no longer match the
  original ID.
- **A hardware scan is ignored:** check keyboard-wedge mode, the Enter suffix,
  the 60 ms key-gap limit, and that search or another control does not have
  focus.
- **Camera or photo scan is unavailable:** check device permission and the
  platform limitations above. Test camera features on the target device.
- **An exported barcode loses leading zeroes:** import the Barcode column as
  text in the spreadsheet application.

## Licensing

This repository currently has no project-wide `LICENSE` file. Third-party
packages and bundled assets have their own licensing terms; review them before
redistribution.

`syncfusion_flutter_pdf` is a commercial package and requires a Syncfusion
commercial license or an eligible
[free Community License](https://www.syncfusion.com/products/communitylicense).
Check Syncfusion's current terms and your eligibility before using or
distributing the app.
