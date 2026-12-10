import '../../waiting_room/domain/event_status.dart';
import 'admin_models.dart';

/// Back-office. Le serveur revérifie le rôle (editor ou super_admin) sur
/// chaque appel : un 403 est toujours possible.
abstract interface class AdminRepository {
  Future<AdminDashboard> fetchDashboard();

  Future<ParticipantPage> fetchParticipants(ParticipantQuery query);

  /// Force une phase, ou `null` pour revenir au calendrier.
  Future<void> setManualPhase(EventPhase? phase);

  Future<void> setRegistrationOpen({required bool open});

  /// Démonstration : l'événement ouvre dans [minutes] minutes.
  Future<void> startDemo({required int minutes});
}
