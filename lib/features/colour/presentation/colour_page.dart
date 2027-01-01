import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/canvas/presentation/canopy/canopy.dart';
import 'package:lexomasticon/features/canvas/presentation/master_canvas.dart';
import 'package:lexomasticon/features/colour/colour_cubit.dart';
import 'package:lexomasticon/features/colour/domain/swatches.dart';
import 'package:lexomasticon/features/colour/presentation/swatch_views.dart';
import 'package:lexomasticon/features/trail/open_entry.dart';

/// Colour Search (M8), from docs/colour-matrix-&-dynamic-swatch-narrowing.md:
/// a colour, 12 swatches, up to four "narrow colour" rows, and the chosen
/// colour in five double-size swatches. The crimson X goes Home.
class ColourPage extends StatelessWidget {
  const ColourPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<ColourCubit>(
    create: (_) => ColourCubit(),
    child: const MasterCanvas(nav: CanopyNav.exitOnly, body: _ColourBody()),
  );
}

class _ColourBody extends StatelessWidget {
  const _ColourBody();

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final copy = design.copy.colour;
    final ColourState state = context.watch<ColourCubit>().state;
    final Rgb? selection = state.selection;
    return SingleChildScrollView(
      key: UiKeys.colourPage,
      padding: EdgeInsets.symmetric(
        horizontal: design.spacing.screenHorizontal,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            copy.buttonLabel,
            style: context.styles.entryTitle,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: design.spacing.entryBlockGap),
          const _ColourField(),
          if (state.unknown)
            Padding(
              padding: EdgeInsets.only(top: design.spacing.paragraphGap),
              child: Text(
                copy.unknown,
                key: UiKeys.colourUnknown,
                style: context.styles.notice,
                textAlign: TextAlign.center,
              ),
            ),
          for (final (int level, SwatchRow row) in state.rows.indexed) ...[
            SizedBox(height: design.spacing.entryBlockGap),
            // The first row's title is the field's own label.
            if (level > 0)
              Text(copy.narrow, style: context.styles.sectionHeading),
            SwatchStrip(
              level: level,
              row: row,
              picked: state.picks.elementAtOrNull(level),
            ),
          ],
          if (selection != null) ...<Widget>[
            SizedBox(height: design.spacing.entryBlockGap),
            ResultStrip(selection: selection),
            const _ResultActions(),
            Text(copy.credit, style: context.styles.swatchCode),
          ],
          SizedBox(height: design.spacing.entryBlockGap),
        ],
      ),
    );
  }
}

/// The first bubble. "Search from this colour" changes it from outside.
class _ColourField extends StatefulWidget {
  const _ColourField();

  @override
  State<_ColourField> createState() => _ColourFieldState();
}

class _ColourFieldState extends State<_ColourField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final copy = design.copy.colour;
    return BlocListener<ColourCubit, ColourState>(
      // Picking a swatch must not touch what is being typed; a new search
      // (nothing picked yet) fills the field.
      listenWhen: (_, ColourState s) =>
          s.picks.isEmpty && s.query != _controller.text,
      listener: (_, ColourState s) => _controller.text = s.query,
      child: TextField(
        key: UiKeys.colourField,
        controller: _controller,
        onSubmitted: context.read<ColourCubit>().search,
        textInputAction: TextInputAction.search,
        autocorrect: false,
        enableSuggestions: false,
        keyboardAppearance: Brightness.dark,
        cursorColor: design.accentColor,
        style: context.styles.searchInput,
        decoration: InputDecoration(
          labelText: copy.title,
          hintText: copy.hint,
          hintStyle: context.styles.searchHint,
        ),
      ),
    );
  }
}

class _ResultActions extends StatelessWidget {
  const _ResultActions();

  @override
  Widget build(BuildContext context) {
    final copy = context.design.copy.colour;
    final ColourCubit cubit = context.read<ColourCubit>();
    return Wrap(
      children: <Widget>[
        TextButton(
          key: UiKeys.colourReuse,
          onPressed: () {
            cubit.reuse();
            // Back up to the first bubble, where the new row is.
            Scrollable.of(context).position.jumpTo(0);
          },
          child: Text(copy.reuse, style: context.styles.canopyLink),
        ),
        TextButton(
          key: UiKeys.colourCopy,
          onPressed: () {
            final String code = cubit.state.selection!.hex;
            Clipboard.setData(ClipboardData(text: code));
            context.showNote(copy.copiedLine(code));
          },
          child: Text(copy.copyCode, style: context.styles.canopyLink),
        ),
      ],
    );
  }
}
