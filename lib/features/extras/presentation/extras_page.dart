import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/canvas/presentation/canopy/canopy.dart';
import 'package:lexomasticon/features/canvas/presentation/master_canvas.dart';
import 'package:lexomasticon/features/canvas/presentation/side_route.dart';
import 'package:lexomasticon/features/extras/extra_pages.dart';

/// His own offline pages, one link each. The crimson X goes Home.
class ExtrasPage extends StatelessWidget {
  const ExtrasPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const MasterCanvas(nav: CanopyNav.exitOnly, body: _ExtrasList());
}

class _ExtrasList extends StatefulWidget {
  const _ExtrasList();

  @override
  State<_ExtrasList> createState() => _ExtrasListState();
}

class _ExtrasListState extends State<_ExtrasList> {
  Future<List<ExtraPage>>? _pages;

  // Callback: opens one page above the list.
  static void _open(BuildContext context, ExtraPage page) {
    Navigator.of(context).push(
      SideRoute(
        duration: context.designRead.motion.pageTransition,
        builder: (_) => ExtraViewPage(asset: page.asset),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final styles = context.styles;
    _pages ??= loadExtraPages(DefaultAssetBundle.of(context));
    return SingleChildScrollView(
      key: UiKeys.extrasPage,
      padding: EdgeInsets.symmetric(
        horizontal: design.spacing.screenHorizontal,
      ),
      child: Column(
        children: <Widget>[
          Text(design.copy.extrasButton, style: styles.entryTitle),
          SizedBox(height: design.spacing.entryBlockGap),
          FutureBuilder<List<ExtraPage>>(
            future: _pages,
            builder: (context, snapshot) {
              final List<ExtraPage>? pages = snapshot.data;
              if (pages == null) {
                return const SizedBox.shrink();
              }
              if (pages.isEmpty) {
                return Text(
                  design.copy.extrasEmpty,
                  key: UiKeys.extrasEmpty,
                  style: styles.entryMeta,
                );
              }
              return Column(
                children: <Widget>[
                  for (final ExtraPage page in pages)
                    TextButton(
                      key: UiKeys.extraItem(page.asset),
                      onPressed: () => _open(context, page),
                      child: Text(page.title, style: styles.canopyLink),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// One page, full canvas, offline.
class ExtraViewPage extends StatelessWidget {
  const ExtraViewPage({super.key, required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) => MasterCanvas(
    nav: CanopyNav.exitOnly,
    body: SizedBox.expand(
      key: UiKeys.extraView,
      child: context.read<ExtraViewer>()(asset),
    ),
  );
}
