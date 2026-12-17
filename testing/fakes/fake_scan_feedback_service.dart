import 'package:arsita_mobile/data/services/scan_feedback_service.dart';

/// In-memory fake recording scan audio/haptic feedback calls for widget tests.
class FakeScanFeedbackService extends ScanFeedbackService {
  int recognizedCount = 0;
  int successCount = 0;
  int errorCount = 0;
  final List<String> events = <String>[];

  @override
  Future<void> onQrRecognized() async {
    recognizedCount++;
    events.add('recognized');
  }

  @override
  Future<void> onSuccess() async {
    successCount++;
    events.add('success');
  }

  @override
  Future<void> onError() async {
    errorCount++;
    events.add('error');
  }
}
