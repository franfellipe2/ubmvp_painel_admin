import 'package:flutter/material.dart';
import '../../services/corrida_service.dart';

class LancarCorridaDialog extends StatefulWidget {
  const LancarCorridaDialog({super.key});

  @override
  State<LancarCorridaDialog> createState() => _LancarCorridaDialogState();
}

class _LancarCorridaDialogState extends State<LancarCorridaDialog> {
  final _formKey = GlobalKey<FormState>();
  final _cliente = TextEditingController();
  final _origem = TextEditingController();
  final _destino = TextEditingController();
  final _observacoes = TextEditingController();
  final _valor = TextEditingController();
  bool _loading = false;
  String? _erro;

  @override
  void dispose() {
    _cliente.dispose();
    _origem.dispose();
    _destino.dispose();
    _observacoes.dispose();
    _valor.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _erro = null;
    });

    try {
      await CorridaService().criarCorrida(
        cliente: _cliente.text,
        origem: _origem.text,
        destino: _destino.text.isEmpty ? null : _destino.text,
        observacoes: _observacoes.text.isEmpty ? null : _observacoes.text,
        valor: _valor.text.isEmpty ? null : double.tryParse(_valor.text),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(() => _erro = 'Erro ao salvar corrida: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Lançar Corrida'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextFormField(
                controller: _cliente,
                decoration: const InputDecoration(labelText: 'Nome do Cliente'),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Informe o nome do cliente'
                    : null,
              ),
              TextFormField(
                controller: _origem,
                decoration: const InputDecoration(labelText: 'Origem'),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Informe a origem' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _destino,
                decoration: const InputDecoration(
                  labelText: 'Destino (opcional)',
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _observacoes,
                decoration: const InputDecoration(
                  labelText: 'Observações (opcional)',
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _valor,
                decoration: const InputDecoration(
                  labelText: 'Valor (opcional)',
                ),
                keyboardType: TextInputType.number,
              ),
              if (_erro != null) ...[
                const SizedBox(height: 8),
                Text(_erro!, style: const TextStyle(color: Colors.red)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _loading ? null : _salvar,
          child: _loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Salvar'),
        ),
      ],
    );
  }
}
