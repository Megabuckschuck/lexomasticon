import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/core/design/design_config.dart';

/// Holds the live [DesignConfig]. Widgets read it via `context.design`.
///
/// M1 only loads the config once at start-up. A future Design Panel would
/// call [replace] with a `copyWith` result; no widget changes are needed.
class DesignConfigCubit extends Cubit<DesignConfig> {
  DesignConfigCubit(super.initialState);

  void replace(DesignConfig next) => emit(next);
}
