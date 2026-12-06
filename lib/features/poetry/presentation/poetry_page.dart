import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/canvas/presentation/canopy/canopy.dart';
import 'package:lexomasticon/features/canvas/presentation/master_canvas.dart';
import 'package:lexomasticon/features/poetry/poem_writer.dart';
import 'package:lexomasticon/features/poetry/poetry_cubit.dart';
import 'package:lexomasticon/features/poetry/presentation/poetry_form.dart';
import 'package:lexomasticon/features/poetry/presentation/poetry_output.dart';

/// Poetry Corner (M7). The corner bar is a single crimson X; leaving the
/// page drops the cubit and everything typed here.
class PoetryPage extends StatelessWidget {
  const PoetryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PoetryCubit>(
      create: (context) =>
          PoetryCubit(writer: context.read<PoemWriter>())..checkAvailability(),
      child: const MasterCanvas(nav: CanopyNav.exitOnly, body: _PoetryBody()),
    );
  }
}

class _PoetryBody extends StatefulWidget {
  const _PoetryBody();

  @override
  State<_PoetryBody> createState() => _PoetryBodyState();
}

class _PoetryBodyState extends State<_PoetryBody> {
  // Turning Apple Intelligence on in Settings and coming back re-checks.
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: () => context.read<PoetryCubit>().checkAvailability(),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final copy = design.copy.poetry;
    final styles = context.styles;
    final spacing = design.spacing;
    final size = MediaQuery.sizeOf(context);
    final bool twoColumns = size.width > size.height;
    final Widget header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // His file: the app's name, always in capitals, above the page.
        Text(
          design.copy.title.toUpperCase(),
          key: UiKeys.poetryAppTitle,
          style: styles.canopyLink,
          textAlign: TextAlign.center,
        ),
        Text(
          copy.buttonLabel,
          style: styles.entryTitle,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: spacing.entryTitleGap),
        Text(
          copy.header,
          style: styles.entryMeta.copyWith(fontStyle: FontStyle.italic),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: spacing.entryBlockGap),
      ],
    );
    return SingleChildScrollView(
      key: UiKeys.poetryPage,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.symmetric(horizontal: spacing.screenHorizontal),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: design.layout.contentMaxWidth),
          child: twoColumns
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    header,
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Expanded(child: PoetryForm()),
                        SizedBox(width: spacing.entryBlockGap),
                        const Expanded(child: PoetryOutput()),
                      ],
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    header,
                    const PoetryForm(),
                    SizedBox(height: spacing.entryBlockGap),
                    const PoetryOutput(),
                  ],
                ),
        ),
      ),
    );
  }
}
