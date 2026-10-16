import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexomasticon/core/design/design_config.dart';
import 'package:lexomasticon/core/design/design_config_cubit.dart';
import 'package:lexomasticon/core/design/design_text_styles.dart';

/// Config access for widgets.
///
/// * [design] and [styles] WATCH the config: use them in `build` only.
/// * [designRead] READS it once: use it inside callbacks (`onPressed`,
///   `onSubmitted`, listeners), where watching is not allowed.
extension DesignContext on BuildContext {
  DesignConfig get design =>
      BlocProvider.of<DesignConfigCubit>(this, listen: true).state;

  DesignConfig get designRead => BlocProvider.of<DesignConfigCubit>(this).state;

  DesignTextStyles get styles => DesignTextStyles(design);
}
