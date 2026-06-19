import 'package:flutter/material.dart';

// ─── Enums ───────────────────────────────────────────────────────────────────

enum TipoProduto {
  pastelCarne,
  pastelQueijo,
  pastelPizza,
  pacoca,
  cocada,
  amendoim,
}

extension TipoProdutoExt on TipoProduto {
  String get nome {
    switch (this) {
      case TipoProduto.pastelCarne:
        return 'Pastel de Carne';
      case TipoProduto.pastelQueijo:
        return 'Pastel de Queijo';
      case TipoProduto.pastelPizza:
        return 'Pastel de Pizza';
      case TipoProduto.pacoca:
        return 'Paçoca';
      case TipoProduto.cocada:
        return 'Cocada';
      case TipoProduto.amendoim:
        return 'Amendoim';
    }
  }

  String get emoji {
    switch (this) {
      case TipoProduto.pastelCarne:
        return '🥩';
      case TipoProduto.pastelQueijo:
        return '🧀';
      case TipoProduto.pastelPizza:
        return '🍕';
      case TipoProduto.pacoca:
        return '🥜';
      case TipoProduto.cocada:
        return '🥥';
      case TipoProduto.amendoim:
        return '🥜';
    }
  }
}

enum StatusPedido { aguardando, pronto }

// ─── ItemPedido ───────────────────────────────────────────────────────────────

class ItemPedido {
  final TipoProduto tipo;
  final int quantidade;
  final double precoUnitario;

  ItemPedido({
    required this.tipo,
    required this.quantidade,
    required this.precoUnitario,
  });

  double get subtotal => quantidade * precoUnitario;

  Map<String, dynamic> toJson() => {
    'tipo': tipo.index,
    'quantidade': quantidade,
    'precoUnitario': precoUnitario,
  };

  factory ItemPedido.fromJson(Map<String, dynamic> json) => ItemPedido(
    tipo: TipoProduto.values[json['tipo']],
    quantidade: json['quantidade'],
    precoUnitario: json['precoUnitario'].toDouble(),
  );
}

// ─── Pedido ───────────────────────────────────────────────────────────────────

class Pedido {
  final String id;
  final String nomeCliente;
  final List<ItemPedido> itens;
  StatusPedido status;
  final DateTime criadoEm;

  Pedido({
    required this.id,
    required this.nomeCliente,
    required this.itens,
    this.status = StatusPedido.aguardando,
    required this.criadoEm,
  });

  double get total => itens.fold(0, (sum, item) => sum + item.subtotal);

  String get idCurto => '#${id.substring(id.length - 6).toUpperCase()}';

  Color get corStatus {
    switch (status) {
      case StatusPedido.aguardando:
        return const Color(0xFFF9A825);
      case StatusPedido.pronto:
        return const Color(0xFF2E7D32);
    }
  }

  String get labelStatus {
    switch (status) {
      case StatusPedido.aguardando:
        return 'Aguardando';
      case StatusPedido.pronto:
        return 'Pronto';
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nomeCliente': nomeCliente,
    'itens': itens.map((i) => i.toJson()).toList(),
    'status': status.index,
    'criadoEm': criadoEm.toIso8601String(),
  };

  factory Pedido.fromJson(Map<String, dynamic> json) => Pedido(
    id: json['id'],
    nomeCliente: json['nomeCliente'],
    itens: (json['itens'] as List).map((i) => ItemPedido.fromJson(i)).toList(),
    status: StatusPedido.values[json['status']],
    criadoEm: DateTime.parse(json['criadoEm']),
  );
}
