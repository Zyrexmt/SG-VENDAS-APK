import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pedidos_provider.dart';
import '../widgets/card_pedido.dart';
import '../widgets/painel_resumo.dart';

class ConcluidosScreen extends StatelessWidget {
  const ConcluidosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PedidosProvider>(
      builder: (context, provider, _) {
        final pedidos = provider.concluidos;

        return Column(
          children: [
            PainelResumo(
              totalPedidos: provider.quantidadeConcluidos,
              totalArrecadado: provider.totalArrecadado,
            ),
            if (pedidos.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: TextButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Limpar Concluídos'),
                        content: const Text('Deseja remover todos os pedidos concluídos da lista? Isso não pode ser desfeito.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
                          TextButton(
                            onPressed: () {
                              provider.limparConcluidos();
                              Navigator.pop(ctx);
                            }, 
                            child: const Text('Limpar', style: TextStyle(color: Colors.red))
                          ),
                        ],
                      ),
                    );
                  },
                  icon: const Icon(Icons.delete_sweep, color: Colors.grey),
                  label: const Text('Limpar Histórico', style: TextStyle(color: Colors.grey)),
                ),
              ),
            Expanded(
              child: pedidos.isEmpty
                  ? Center(
                      child: Text(
                        'Ainda não há pedidos concluídos.',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 100),
                      itemCount: pedidos.length,
                      itemBuilder: (context, index) {
                        return CardPedido(pedido: pedidos[index]);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
