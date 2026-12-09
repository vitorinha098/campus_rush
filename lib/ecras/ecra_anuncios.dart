import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../modelos/anuncio_modelo.dart';
import '../servicos/config_servico.dart';

/// Lista dos anúncios enviados pelo administrador.
class EcraAnuncios extends StatefulWidget {
  const EcraAnuncios({super.key});

  @override
  State<EcraAnuncios> createState() => _EcraAnunciosState();
}

class _EcraAnunciosState extends State<EcraAnuncios> {
  final ConfigServico servico = ConfigServico();
  late Future<List<AnuncioModelo>> anuncios;

  @override
  void initState() {
    super.initState();
    anuncios = servico.obterAnuncios();
  }

  String formatarData(DateTime d) {
    String dois(int n) => n.toString().padLeft(2, '0');
    return '${dois(d.day)}/${dois(d.month)}/${d.year} ${dois(d.hour)}:${dois(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Anúncios'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/menu')),
      ),
      body: RefreshIndicator(
        onRefresh: () async => setState(() => anuncios = servico.obterAnuncios()),
        child: FutureBuilder<List<AnuncioModelo>>(
          future: anuncios,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return ListView(children: [Text('Erro: ${snapshot.error}')]);
            }
            final lista = snapshot.requireData;
            if (lista.isEmpty) {
              return ListView(
                children: const [
                  Padding(padding: EdgeInsets.all(24), child: Text('Ainda não há anúncios.')),
                ],
              );
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final a in lista)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.campaign),
                      title: Text(a.titulo),
                      subtitle: Text('${a.mensagem}\n${formatarData(a.data)}'),
                      isThreeLine: true,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
