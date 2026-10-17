import 'package:flutter/material.dart';

import 'package:lexomasticon/features/canvas/presentation/master_canvas.dart';
import 'package:lexomasticon/features/home/presentation/center_stage.dart';

/// The search-first home canvas.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const MasterCanvas(body: CenterStage());
  }
}
