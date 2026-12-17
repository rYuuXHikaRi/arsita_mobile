import 'package:flutter/widgets.dart';

import '../strings/app_strings.dart';
import 'empty_view.dart';
import 'error_view.dart';
import 'loading_view.dart';

/// Switches between the loading, error, empty and content states of a list
/// or a form, so a screen never draws its own versions of them.
///
/// Order of precedence: loading, then error, then empty, then [child].
///
/// ```dart
/// AsyncStateBody(
///   isLoading: vm.isLoading,
///   errorMessage: vm.errorMessage,
///   isEmpty: vm.items.isEmpty,
///   emptyMessage: 'Tidak ada pengajuan.',
///   onRetry: vm.load,
///   child: ListView(...),
/// )
/// ```
class AsyncStateBody extends StatelessWidget {
  const AsyncStateBody({
    super.key,
    required this.child,
    this.isLoading = false,
    this.errorMessage,
    this.isEmpty = false,
    this.emptyMessage = AppStrings.emptyDefault,
    this.loadingMessage = AppStrings.loading,
    this.onRetry,
  });

  final Widget child;
  final bool isLoading;

  /// Non-empty text switches to the error state.
  final String? errorMessage;
  final bool isEmpty;
  final String emptyMessage;
  final String loadingMessage;

  /// Shown as the retry button of the error state when not null.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading) return LoadingView(message: loadingMessage);
    if (errorMessage != null && errorMessage!.isNotEmpty) {
      return ErrorView(message: errorMessage!, onRetry: onRetry);
    }
    if (isEmpty) return EmptyView(message: emptyMessage);
    return child;
  }
}
