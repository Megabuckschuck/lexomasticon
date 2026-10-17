import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/app/ui_keys.dart';
import 'package:lexomasticon/core/design/design_context.dart';
import 'package:lexomasticon/core/text/count_format.dart';
import 'package:lexomasticon/features/entries/entry_counter_cubit.dart';

/// The small, unobtrusive entry counter (bottom-right). Its number comes
/// from `EntryCountRepository` via [EntryCounterCubit].
class EntryCounterLabel extends StatelessWidget {
  const EntryCounterLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final copy = context.design.copy;
    final styles = context.styles;
    return BlocBuilder<EntryCounterCubit, EntryCounterState>(
      builder: (context, state) {
        final text = formatCount(
          state.count,
          one: copy.entryCounterFormatOne,
          many: copy.entryCounterFormatMany,
          placeholder: copy.entryCounterPlaceholder,
        );
        final semanticsLabel = formatCount(
          state.count,
          one: copy.entryCounterSemanticsFormatOne,
          many: copy.entryCounterSemanticsFormat,
          placeholder: copy.entryCounterSemanticsPlaceholder,
        );
        return Text(
          text,
          key: UiKeys.entryCounter,
          semanticsLabel: semanticsLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: styles.counter,
        );
      },
    );
  }
}
