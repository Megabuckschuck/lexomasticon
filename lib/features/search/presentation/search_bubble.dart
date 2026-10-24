import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/features/search/search_cubit.dart';

/// The centred, empty search bubble.
///
/// In M1 pressing Search shows the pending notice (word search arrives in
/// M2). The Home anchor resets [SearchCubit] and Recent Words reruns a word;
/// the listener below mirrors either into the field.
class SearchBubble extends StatefulWidget {
  const SearchBubble({super.key, required this.width});

  /// Computed by the centre stage from the width formulas in DesignConfig.
  final double width;

  @override
  State<SearchBubble> createState() => _SearchBubbleState();
}

class _SearchBubbleState extends State<SearchBubble> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChanged() => setState(() {});

  // Listener callback: the query changed from outside the field (Home reset
  // or a Recent Words tap), so mirror it in the text.
  void _onQueryChanged(BuildContext context, SearchState state) {
    if (state.query.isEmpty) {
      _controller.clear();
      _focusNode.unfocus();
      return;
    }
    _controller.text = state.query;
  }

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final styles = context.styles;
    final colors = design.colors;
    final sizes = design.sizes;
    final focused = _focusNode.hasFocus;
    return BlocListener<SearchCubit, SearchState>(
      listenWhen: (_, current) => current.query != _controller.text,
      listener: _onQueryChanged,
      child: Semantics(
        label: design.copy.searchSemanticsLabel,
        child: AnimatedContainer(
          key: UiKeys.searchBubble,
          duration: design.motion.focusBorder,
          width: widget.width,
          height: sizes.searchHeight,
          padding: EdgeInsets.symmetric(
            horizontal: design.spacing.searchInnerHorizontal,
          ),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(sizes.searchCornerRadius),
            border: Border.all(
              color: focused
                  ? design.accentColor.withValues(
                      alpha: colors.focusRingOpacity,
                    )
                  : colors.border,
              width: focused
                  ? sizes.searchFocusedBorderWidth
                  : sizes.searchBorderWidth,
            ),
          ),
          child: Row(
            children: <Widget>[
              if (design.toggles.showSearchIcon) ...<Widget>[
                Icon(
                  design.searchIcon,
                  size: sizes.searchIconSize,
                  color: colors.textMuted,
                ),
                SizedBox(width: design.spacing.searchIconGap),
              ],
              Expanded(
                child: TextField(
                  key: UiKeys.searchField,
                  controller: _controller,
                  focusNode: _focusNode,
                  onChanged: (text) =>
                      context.read<SearchCubit>().changed(text),
                  onSubmitted: (_) => context.read<SearchCubit>().submit(),
                  // Keep the keyboard up after a miss so a typo can be fixed;
                  // opening an entry unfocuses (HomePage).
                  onEditingComplete: () {},
                  onTapOutside: (_) => _focusNode.unfocus(),
                  textInputAction: TextInputAction.search,
                  // Autocorrect would "fix" rare headwords (e.g. epicheirema).
                  autocorrect: false,
                  enableSuggestions: false,
                  textCapitalization: TextCapitalization.none,
                  keyboardAppearance: Brightness.dark,
                  cursorColor: design.accentColor,
                  style: styles.searchInput,
                  decoration: InputDecoration(
                    hintText: design.copy.searchHint,
                    hintStyle: styles.searchHint,
                    border: InputBorder.none,
                    isCollapsed: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
