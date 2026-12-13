// Source of web/drift_worker.js: the web worker that runs the database in
// the browser. Compiled from this project's own drift + sqlite3 versions so
// it always matches web/sqlite3.wasm. Rebuild after upgrading drift/sqlite3:
//   dart compile js -O4 tool/drift_worker.dart -o web/drift_worker.js
import 'package:drift/wasm.dart';

void main() => WasmDatabase.workerMainForOpen();
