import 'package:lexomasticon/features/canvas/presentation/side_route.dart';
import 'package:lexomasticon/features/poetry/presentation/poetry_page.dart';

/// Poetry Corner above Home.
class PoetryRoute extends SideRoute {
  PoetryRoute({required super.duration})
    : super(builder: (_) => const PoetryPage());
}
