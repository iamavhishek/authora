import 'package:freezed_annotation/freezed_annotation.dart';

part 'security_query_event.freezed.dart';

@Freezed(toStringOverride: false)
sealed class SecurityQueryEvent with _$SecurityQueryEvent {
  const factory SecurityQueryEvent.load() = SecurityQueryLoad;
  const factory SecurityQueryEvent.refresh() = SecurityQueryRefresh;
  const factory SecurityQueryEvent.lock() = SecurityQueryLock;
  const factory SecurityQueryEvent.resume() = SecurityQueryResume;
  const factory SecurityQueryEvent.unlock({
    Future<String?> Function()? requestPassword,
  }) = SecurityQueryUnlock;
}
