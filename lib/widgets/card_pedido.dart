import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/pedido.dart';

final _brl = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

class CardPedido extends StatelessWidget {
  final Pedido pedido;
  final VoidCallback? onMarcarPronto;

  const CardPedido({
    super.key,
    required this.pedido,
    this.onMarcarPronto,
  });

  @override
  Widget build(BuildContext context) {
    final isAguardando = pedido.status == StatusPedido.aguardando;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Cabeçalho ──────────────────────────────────────────────────
            Row(
              children: [
                Text(
                  pedido.idCurto,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    pedido.nomeCliente,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _BadgeStatus(pedido: pedido),
              ],
            ),

            const Divider(height: 20),

            // ── Itens ───────────────────────────────────────────────────────
            ...pedido.itens.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Text(
                        item.tipo.emoji,
                        style: const TextStyle(fontSize: 20),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${item.quantidade}× ${item.tipo.nome}',
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),
                      Text(
                        _brl.format(item.subtotal),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )),

            const Divider(height: 20),

            // ── Total ───────────────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text(
                  'Total: ',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                Text(
                  _brl.format(pedido.total),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32),
                  ),
                ),
              ],
            ),

            // ── Botão Marcar como Pronto (só para aguardando) ───────────────
            if (isAguardando && onMarcarPronto != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: onMarcarPronto,
                  icon: const Icon(Icons.check_circle_outline, size: 22),
                  label: const Text(
                    'Marcar como PRONTO',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Badge de Status ─────────────────────────────────────────────────────────

class _BadgeStatus extends StatelessWidget {
  final Pedido pedido;
  const _BadgeStatus({required this.pedido});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: pedido.corStatus.withOpacity(0.15),
        border: Border.all(color: pedido.corStatus, width: 1.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        pedido.labelStatus,
        style: TextStyle(
          color: pedido.corStatus,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }
}
