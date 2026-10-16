import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:lexomasticon/app/app.dart';
import 'package:lexomasticon/core/design/design_config_loader.dart';
import 'package:lexomasticon/core/design/design_edits_store.dart';
import 'package:lexomasticon/features/entries/entry_count_repository.dart';

/// Loads the design config (defaults + optional JSON override + saved
/// Design Panel edits), then starts
/// the app. M2 swaps the placeholder repository for the corpus-backed one.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = await DesignConfigLoader(
    readAsset: rootBundle.loadString,
  ).load();
  const editsStore = DesignEditsStore();
  final edits = await editsStore.load();
  runApp(
    LexomasticonApp(
      initialConfig: config,
      designEdits: edits,
      saveDesignEdits: editsStore.save,
      entryCountRepository: const PlaceholderEntryCountRepository(),
    ),
  );
}
