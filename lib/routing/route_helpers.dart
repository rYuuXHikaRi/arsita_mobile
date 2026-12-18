import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

/// Keeps a route-scoped view model alive across GoRouter rebuilds while the
/// route stays on the stack; the child screen remains responsible for disposal.
///
/// Feature route files use it to build a view model from `context.read` in
/// the route builder:
///
/// ```dart
/// GoRoute(
///   path: Routes.riwayatRelative,
///   builder: (context, state) => RouteViewModelHost<RiwayatViewModel>(
///     key: state.pageKey,
///     create: (ctx) => RiwayatViewModel(attendanceRepository: ctx.read()),
///     builder: (_, vm) => RiwayatScreen(viewModel: vm),
///   ),
/// )
/// ```
class RouteViewModelHost<T> extends StatefulWidget {
  const RouteViewModelHost({
    super.key,
    required this.create,
    required this.builder,
  });

  final T Function(BuildContext context) create;
  final Widget Function(BuildContext context, T viewModel) builder;

  @override
  State<RouteViewModelHost<T>> createState() => _RouteViewModelHostState<T>();
}

class _RouteViewModelHostState<T> extends State<RouteViewModelHost<T>> {
  late final T _viewModel;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _viewModel = widget.create(context);
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _viewModel);
}

/// Reads [T] from the providers, or null when no provider of [T] exists (a test
/// with fewer providers).
T? readOptional<T>(BuildContext context) {
  try {
    return Provider.of<T>(context, listen: false);
  } on ProviderNotFoundException {
    return null;
  }
}
