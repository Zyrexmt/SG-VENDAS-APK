import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/pedido.dart';
import '../providers/pedidos_provider.dart';

class NovoPedidoScreen extends StatefulWidget {
  const NovoPedidoScreen({super.key});

  @override
  State<NovoPedidoScreen> createState() => _NovoPedidoScreenState();
}

class _NovoPedidoScreenState extends State<NovoPedidoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final List<ItemPedidoDraft> _itens = [];
  final _brl = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  @override
  void initState() {
    super.initState();
    _adicionarItem();
  }

  void _adicionarItem() {
    setState(() {
      _itens.add(ItemPedidoDraft());
    });
  }

  void _removerItem(int index) {
    if (_itens.length > 1) {
      setState(() {
        _itens.removeAt(index);
      });
    }
  }

  double get _totalGeral => _itens.fold(0, (sum, item) => sum + item.subtotal);

  void _salvar() {
    if (_formKey.currentState!.validate()) {
      final itensFinal = _itens.map((d) => ItemPedido(
        tipo: d.tipo,
        quantidade: d.quantidade,
        precoUnitario: d.precoUnitario,
      )).toList();

      context.read<PedidosProvider>().adicionarPedido(
        nomeCliente: _nomeController.text,
        itens: itensFinal,
      );

      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pedido adicionado com sucesso!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.9,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) {
          return Form(
            key: _formKey,
            child: Column(
              children: [
                // Barra de arrasto
                Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(20),
                    children: [
                      const Text(
                        'Novo Pedido',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                      
                      // Nome do Cliente
                      TextFormField(
                        controller: _nomeController,
                        decoration: InputDecoration(
                          labelText: 'Nome do Cliente',
                          prefixIcon: const Icon(Icons.person_outline),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (value) => value == null || value.isEmpty ? 'Informe o nome' : null,
                      ),
                      
                      const SizedBox(height: 24),
                      const Text(
                        'Itens',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      
                      // Lista de Itens Dinâmica
                      ...List.generate(_itens.length, (index) {
                        return _ItemFormWidget(
                          draft: _itens[index],
                          onRemove: () => _removerItem(index),
                          onChanged: () => setState(() {}),
                          showRemove: _itens.length > 1,
                        );
                      }),
                      
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _adicionarItem,
                        icon: const Icon(Icons.add),
                        label: const Text('Adicionar outro item'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
                
                // Rodapé fixo com Total e Botão Salvar
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, -2))],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total do Pedido:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                          Text(
                            _brl.format(_totalGeral),
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _salvar,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE65C00),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: const Text('CONFIRMAR PEDIDO', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ItemPedidoDraft {
  TipoProduto tipo = TipoProduto.pastelCarne;
  int quantidade = 1;
  double precoUnitario = 0.0;
  
  double get subtotal => quantidade * precoUnitario;
}

class _ItemFormWidget extends StatelessWidget {
  final ItemPedidoDraft draft;
  final VoidCallback onRemove;
  final VoidCallback onChanged;
  final bool showRemove;

  const _ItemFormWidget({
    required this.draft,
    required this.onRemove,
    required this.onChanged,
    required this.showRemove,
  });

  @override
  Widget build(BuildContext context) {
    final brl = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<TipoProduto>(
                    value: draft.tipo,
                    decoration: const InputDecoration(labelText: 'Produto'),
                    items: TipoProduto.values.map((t) => DropdownMenuItem(
                      value: t,
                      child: Text('${t.emoji} ${t.nome}'),
                    )).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        draft.tipo = val;
                        onChanged();
                      }
                    },
                  ),
                ),
                if (showRemove)
                  IconButton(
                    onPressed: onRemove,
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                // Quantidade
                Expanded(
                  child: Row(
                    children: [
                      _qtyBtn(Icons.remove, () {
                        if (draft.quantidade > 1) {
                          draft.quantidade--;
                          onChanged();
                        }
                      }),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('${draft.quantidade}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                      _qtyBtn(Icons.add, () {
                        draft.quantidade++;
                        onChanged();
                      }),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // Preço Unitário
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Preço Unit.',
                      prefixText: 'R\$ ',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (val) {
                      draft.precoUnitario = double.tryParse(val.replaceAll(',', '.')) ?? 0.0;
                      onChanged();
                    },
                    validator: (val) => (double.tryParse(val?.replaceAll(',', '.') ?? '') ?? 0) <= 0 ? 'Inválido' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Subtotal: ${brl.format(draft.subtotal)}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onPressed) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: 20),
        onPressed: onPressed,
      ),
    );
  }
}
