import 'package:cloud_firestore/cloud_firestore.dart';

/// Serviço responsável por todas as operações de "Corrida" no Firestore.
/// Aqui centralizamos a lógica de comunicação com o banco de dados:
/// - Criar nova corrida (lançada pela central)
/// - Listar corridas em tempo real (Stream)
/// - Atualizar status (ex.: cancelar, finalizar)
///
/// Isso garante separação entre a lógica de negócio e a camada de interface.

class CorridaService {
  final _db = FirebaseFirestore.instance;

  Future<void> criarCorrida({
    required String cliente,
    required String origem,
    String? destino,
    String? observacoes,
    double? valor,
  }) async {
    final doc = _db.collection('corridas').doc();

    await doc.set({
      'id': doc.id,
      'cliente': cliente,
      'origem': origem,
      'destino': destino,
      'observacoes': observacoes,
      'valor': valor,
      'status': 'aguardando',
      'motoristaId': null,
      'motivoCancelamento': null,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Retorna stream de corridas em tempo real
  Stream<List<Map<String, dynamic>>> listarCorridas() {
    return _db
        .collection('corridas')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  /// Atualiza status de uma corrida (ex: cancelar, finalizar)
  Future<void> atualizarStatus(
    String corridaId,
    String novoStatus, {
    String? motivoCancelamento,
  }) async {
    await _db.collection('corridas').doc(corridaId).update({
      'status': novoStatus,
      'motivoCancelamento': motivoCancelamento,
    });
  }

  /// Atualiza campos da corrida (ex.: editar cliente, origem, destino, observações)
  Future<void> editarCorrida(
    String corridaId,
    Map<String, dynamic> dados,
  ) async {
    await _db.collection('corridas').doc(corridaId).update(dados);
  }

  /// Cancela corrida com motivo
  Future<void> cancelarCorrida(String corridaId, String motivo) async {
    await _db.collection('corridas').doc(corridaId).update({
      'status': 'cancelado',
      'motivoCancelamento': motivo,
    });
  }

  /// Reabre corrida cancelada para redistribuição
  Future<void> relancarCorrida(String corridaId) async {
    await _db.collection('corridas').doc(corridaId).update({
      'status': 'aguardando',
      'motivoCancelamento': null,
      'motoristaId': null,
      'motoristaNome': null,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
