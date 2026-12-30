import '../models/call_log.dart';
import '../models/enums.dart';

abstract interface class CallRepository {
  Stream<List<CallLog>> watchCalls(String uid);

  Stream<CallLog?> watchCall(String callId);

  Future<String> startCall({
    required String chatId,
    required String callerId,
    required String calleeId,
    required CallType type,
  });

  Future<void> updateState(String callId, CallState state);
}
