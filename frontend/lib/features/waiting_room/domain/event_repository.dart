import 'event_status.dart';

abstract interface class EventRepository {
  /// Lit `GET /event/status`. Sans réseau, renvoie le dernier état connu
  /// marqué `isStale`, ou lève une `AppFailure` s'il n'y en a aucun.
  Future<EventStatus> fetchStatus();
}
