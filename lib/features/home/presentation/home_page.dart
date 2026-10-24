import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/canvas/presentation/master_canvas.dart';
import 'package:lexomasticon/features/entry/presentation/entry_route.dart';
import 'package:lexomasticon/features/home/presentation/center_stage.dart';
import 'package:lexomasticon/features/search/search_cubit.dart';
import 'package:lexomasticon/features/trail/trail_cubit.dart';

/// The search-first home canvas. It stays at the bottom of the stack and
/// opens every found entry, whichever page the search came from.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // Listener callback: a search from home starts a new trail and pushes the
  // entry page; one from an entry page (Recent History) adds to the trail and
  // the open page shows it, so entry pages never stack.
  static void _openEntry(BuildContext context, SearchState state) {
    FocusManager.instance.primaryFocus?.unfocus();
    final trail = context.read<TrailCubit>();
    if (ModalRoute.isCurrentOf(context) ?? true) {
      trail.start(state.entry!);
      Navigator.of(
        context,
      ).push(EntryRoute(duration: context.designRead.motion.pageTransition));
    } else {
      trail.visit(state.entry!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SearchCubit, SearchState>(
      listenWhen: (_, current) => current.status == SearchStatus.found,
      listener: _openEntry,
      child: const MasterCanvas(body: CenterStage()),
    );
  }
}
