import 'view_models/scan_viewmodel.dart';

/// Hands the result of the scan screen back to Beranda.
///
/// The result cannot travel through the router. go_router rebuilds its route
/// list when the integrity gate notifies, which happens after every submit. The
/// future of the first `context.push` then never completes and the route
/// `extra` is gone, so Beranda never saw the outcome and stayed on "Belum
/// presensi" until the user pulled to refresh. This object is provided once and
/// outlives the router rebuild.
class ScanOutcomeInbox {
  /// Beranda sets this while it is on screen and clears it on dispose.
  void Function(ScanScreenOutcome outcome)? listener;

  /// Called by the scan screen right before it closes.
  void deliver(ScanScreenOutcome outcome) => listener?.call(outcome);
}
