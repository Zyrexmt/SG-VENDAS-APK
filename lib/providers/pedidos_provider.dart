import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pedido.dart';

class PedidosProvider extends ChangeNotifier {
  List<Pedido> _pedidos = [];
  final _uuid = const Uuid();
  static const String _storageKey = 'banca_pastel_pedidos';

  PedidosProvider() {
    _carregarPedidos();
  }

  // ─── Getters ──────────────────────────────────────────────────────────────

  List<Pedido> get emAndamento {
    final lista = _pedidos
        .where((p) => p.status == StatusPedido.aguardando)
        .toList();
    lista.sort((a, b) => a.criadoEm.compareTo(b.criadoEm));
    return lista;
  }

  List<Pedido> get concluidos {
    final lista = _pedidos
        .where((p) => p.status == StatusPedido.pronto)
        .toList();
    lista.sort((a, b) => b.criadoEm.compareTo(a.criadoEm));
    return lista;
  }

  double get totalArrecadado =>
      concluidos.fold(0, (sum, p) => sum + p.total);

  int get quantidadeConcluidos => concluidos.length;

  // ─── Persistência ─────────────────────────────────────────────────────────

  Future<void> _salvarPedidos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String encodedData = json.encode(
        _pedidos.map((p) => p.toJson()).toList(),
      );
      await prefs.setString(_storageKey, encodedData);
    } catch (e) {
      debugPrint('Erro ao salvar pedidos: $e');
    }
  }

  Future<void> _carregarPedidos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? encodedData = prefs.getString(_storageKey);
      if (encodedData != null) {
        final List<dynamic> decodedData = json.decode(encodedData);
        _pedidos = decodedData.map((p) => Pedido.fromJson(p)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Erro ao carregar pedidos: $e');
    }
  }

  // ─── Ações ────────────────────────────────────────────────────────────────

  void adicionarPedido({
    required String nomeCliente,
    required List<ItemPedido> itens,
  }) {
    final pedido = Pedido(
      id: _uuid.v4(),
      nomeCliente: nomeCliente,
      itens: itens,
      criadoEm: DateTime.now(),
    );
    _pedidos.add(pedido);
    _salvarPedidos();
    notifyListeners();
  }

  void marcarComoPronto(String id) {
    final index = _pedidos.indexWhere((p) => p.id == id);
    if (index != -1) {
      _pedidos[index].status = StatusPedido.pronto;
      _salvarPedidos();
      notifyListeners();
    }
  }

  /// Limpa todos os pedidos concluídos (útil para o final do dia)
  void limparConcluidos() {
    _pedidos.removeWhere((p) => p.status == StatusPedido.pronto);
    _salvarPedidos();
    notifyListeners();
  }
}
