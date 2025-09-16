import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/corrida_service.dart';

/// Providers do Riverpod relacionados às corridas.
/// São responsáveis por:
/// - Expor o serviço `CorridaService` para toda a aplicação
/// - Fornecer uma Stream de corridas em tempo real (`corridasStreamProvider`)
///
/// Isso permite que a UI (Widgets) apenas "escutem" os dados, sem precisar
/// conhecer diretamente a lógica de acesso ao Firestore.

final corridaServiceProvider = Provider<CorridaService>((ref) {
  return CorridaService();
});

final corridasStreamProvider = StreamProvider<List<Map<String, dynamic>>>((
  ref,
) {
  return ref.watch(corridaServiceProvider).listarCorridas();
});
