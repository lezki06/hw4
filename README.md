# BIM 493 - Mobile Programming I (Assignment 4)

A responsive Flutter store inventory & barcode lookup application backed by local **SQLite (`sqflite`)** persistence and **`Provider`** state management.

## Features
- **Fast Barcode Lookup**: Query products instantly by `BarcodeNo`.
  - Highlights matching products right at the top of the responsive grid/table.
  - Prompts `"Product not found. Would you like to add a new product?"` when a barcode is missing and pre-fills the Add Product form.
- **Full CRUD Operations**:
  - **Create & Update**: Shared `ProductFormDialog` with live tax-inclusive `Price` calculation, duplicate barcode prevention, required-field validation, non-negative constraints, and optional (`nullable`) `StockInfo`.
  - **Delete**: Confirmation dialog before removing records from SQLite.
- **Single-Table SQLite Schema (`ProductTable`)**:
  - `BarcodeNo` (`TEXT PRIMARY KEY`)
  - `ProductName` (`TEXT NOT NULL`)
  - `Category` (`TEXT NOT NULL`)
  - `UnitPrice` (`REAL NOT NULL`)
  - `TaxRate` (`INTEGER NOT NULL`)
  - `Price` (`REAL NOT NULL`)
  - `StockInfo` (`INTEGER NULL`)
- **Responsive Custom UI**: Off-white (`#FAF7F2` / `#FFFDF9`) and crimson red (`#B91C1C`) theme adapting automatically between mobile `ListView + Card` and wide desktop `DataTable`.

## Running & Testing
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
