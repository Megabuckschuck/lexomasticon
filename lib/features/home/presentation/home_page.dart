import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/canvas/presentation/master_canvas.dart';
import 'package:lexomasticon/features/canvas/presentation/side_route.dart';
import 'package:lexomasticon/features/colour/presentation/colour_page.dart';
import 'package:lexomasticon/features/entry/presentation/entry_route.dart';
import 'package:lexomasticon/features/extras/presentation/extras_page.dart';
import 'package:lexomasticon/features/home/presentation/center_stage.dart';
import 'package:lexomasticon/features/poetry/presentation/poetry_route.dart';
import 'package:lexomasticon/features/search/launch_page.dart';
import 'package:lexomasticon/features/search/search_cubit.dart';
import 'package:lexomasticon/features/trail/trail_cubit.dart';

/// The search-first home canvas. It stays at the bottom of the stack and
/// opens every found entry, whichever page the search came from.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // Listener callback: every found word is added to the trail. From home it
  // also pushes the entry page; from an entry page (Recent History) the open
  // page shows it, so entry pages never stack.
  static void _openEntry(BuildContext context, SearchState state) {
    FocusManager.instance.primaryFocus?.unfocus();
    context.read<TrailCubit>().visit(state.entry!);
    if (ModalRoute.isCurrentOf(context) ?? true) {
      Navigator.of(
        context,
      ).push(EntryRoute(duration: context.designRead.motion.pageTransition));
    }
  }

  // Listener callback: a page name typed in the bubble opens that page.
  static void _openLaunchPage(BuildContext context, SearchState state) {
    FocusManager.instance.primaryFocus?.unfocus();
    switch (state.launch) {
      case LaunchPage.poetryCorner:
        openPoetryCorner(context);
      case LaunchPage.colourSearch:
        openColourSearch(context);
      case null:
        break;
    }
  }

  /// Pushes Poetry Corner above Home (search phrase and Home button).
  static void openPoetryCorner(BuildContext context) {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(
      context,
    ).push(PoetryRoute(duration: context.designRead.motion.pageTransition));
  }

  /// Pushes Colour Search above Home (search phrase and Home button).
  static void openColourSearch(BuildContext context) {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).push(
      SideRoute(
        duration: context.designRead.motion.pageTransition,
        builder: (_) => const ColourPage(),
      ),
    );
  }

  /// Pushes his Extras list above Home (Home button).
  static void openExtras(BuildContext context) {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).push(
      SideRoute(
        duration: context.designRead.motion.pageTransition,
        builder: (_) => const ExtrasPage(),
      ),
    );
  }

  static void _onSearch(BuildContext context, SearchState state) =>
      state.status == SearchStatus.launch
      ? _openLaunchPage(context, state)
      : _openEntry(context, state);

  @override
  Widget build(BuildContext context) {
    return BlocListener<SearchCubit, SearchState>(
      listenWhen: (_, current) =>
          current.status == SearchStatus.found ||
          current.status == SearchStatus.launch,
      listener: _onSearch,
      child: const MasterCanvas(body: CenterStage()),
    );
  }
}
