import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:painel_central/features/corridas/lancar_corrida_dialog.dart';
import 'package:painel_central/providers/corrida_provider.dart';
import 'package:painel_central/services/corrida_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const _CorridasView(),
      const _MotoristasView(),
      const _RelatoriosView(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Painel Central'),
        actions: [
          IconButton(
            tooltip: 'Sair',
            onPressed: () async => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            labelType: NavigationRailLabelType.all,
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.local_taxi_outlined),
                selectedIcon: Icon(Icons.local_taxi),
                label: Text('Corridas'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.map_outlined),
                selectedIcon: Icon(Icons.map),
                label: Text('Motoristas'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.assessment_outlined),
                selectedIcon: Icon(Icons.assessment),
                label: Text('Relatórios'),
              ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: pages[_index]),
        ],
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              onPressed: () async {
                showDialog(
                  context: context,
                  builder: (_) => const LancarCorridaDialog(),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Lançar Corrida'),
            )
          : null,
    );
  }
}

// # ------------------------------
// EXIBIR AS CORIRDAS NO PAINEL

class _CorridasView extends ConsumerWidget {
  const _CorridasView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final corridasAsync = ref.watch(corridasStreamProvider);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: corridasAsync.when(
        data: (corridas) {
          if (corridas.isEmpty) {
            return const Center(child: Text('Nenhuma corrida lançada.'));
          }
          return ListView.separated(
            itemCount: corridas.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final corrida = corridas[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.local_taxi),
                  title: Text(
                    corrida['cliente'] ?? 'Cliente não informado',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "Origem: ${corrida['origem'] ?? ''}"
                    "${corrida['destino'] != null ? "\nDestino: ${corrida['destino']}" : ""}"
                    "\nMotorista: ${corrida['motoristaNome'] ?? '---'}"
                    "\nStatus: ${corrida['status']}",
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (corrida['status'] == 'cancelado')
                        IconButton(
                          tooltip: 'Lançar novamente',
                          icon: const Icon(Icons.refresh, color: Colors.green),
                          onPressed: () async {
                            final confirmar = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Confirmar Relançamento'),
                                content: const Text(
                                  'Deseja realmente lançar novamente esta corrida?\n'
                                  'Ela voltará para o status "aguardando" e ficará disponível para motoristas.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                    child: const Text('Não'),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                    child: const Text('Sim, lançar novamente'),
                                  ),
                                ],
                              ),
                            );

                            if (confirmar == true) {
                              await CorridaService().relancarCorrida(
                                corrida['id'],
                              );
                            }
                          },
                        ),

                      IconButton(
                        tooltip: 'Editar',
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () async {
                          await _abrirDialogEditar(context, corrida);
                        },
                      ),
                      IconButton(
                        tooltip: 'Cancelar',
                        icon: const Icon(Icons.cancel, color: Colors.red),
                        onPressed: () async {
                          final motivo = await _perguntarMotivo(context);
                          if (motivo != null) {
                            await CorridaService().cancelarCorrida(
                              corrida['id'],
                              motivo,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Erro: $e')),
      ),
    );
  }
}

class _MotoristasView extends StatelessWidget {
  const _MotoristasView();

  @override
  Widget build(BuildContext context) {
    return const _PlaceholderPanel(
      title: 'Motoristas',
      lines: [
        '• Mapa com motoristas online (próximo passo).',
        '• Lista com status (online/offline) e última localização.',
      ],
    );
  }
}

class _RelatoriosView extends StatelessWidget {
  const _RelatoriosView();

  @override
  Widget build(BuildContext context) {
    return const _PlaceholderPanel(
      title: 'Relatórios',
      lines: [
        '• Totais por dia/semana, cancelamentos e motivos.',
        '• Base para cobrança de taxa semanal.',
      ],
    );
  }
}

class _PlaceholderPanel extends StatelessWidget {
  final String title;
  final List<String> lines;
  const _PlaceholderPanel({required this.title, required this.lines});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  ...lines.map(
                    (t) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(t),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/////////////////////////////////////////////
///
Future<void> _abrirDialogEditar(
  BuildContext context,
  Map<String, dynamic> corrida,
) async {
  final clienteController = TextEditingController(text: corrida['cliente']);
  final origemController = TextEditingController(text: corrida['origem']);
  final destinoController = TextEditingController(text: corrida['destino']);
  final obsController = TextEditingController(text: corrida['observacoes']);

  await showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Editar Corrida'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: clienteController,
              decoration: const InputDecoration(labelText: 'Nome do Cliente'),
            ),
            TextField(
              controller: origemController,
              decoration: const InputDecoration(labelText: 'Origem'),
            ),
            TextField(
              controller: destinoController,
              decoration: const InputDecoration(labelText: 'Destino'),
            ),
            TextField(
              controller: obsController,
              decoration: const InputDecoration(labelText: 'Observações'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () async {
            await CorridaService().editarCorrida(corrida['id'], {
              'cliente': clienteController.text,
              'origem': origemController.text,
              'destino': destinoController.text,
              'observacoes': obsController.text,
            });
            Navigator.of(context).pop();
          },
          child: const Text('Salvar'),
        ),
      ],
    ),
  );
}

////////////////////////
Future<String?> _perguntarMotivo(BuildContext context) async {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Motivo do cancelamento'),
      content: TextField(
        controller: controller,
        decoration: const InputDecoration(hintText: 'Digite o motivo'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: const Text('Fechar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(controller.text),
          child: const Text('Confirmar'),
        ),
      ],
    ),
  );
}
