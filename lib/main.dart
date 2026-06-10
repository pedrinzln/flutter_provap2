import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sistema de chamados',
      theme: ThemeData(
        primaryColor: const Color(0xFFB71C1C),
        scaffoldBackgroundColor: Colors.grey[100],
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFB71C1C),
          foregroundColor: Colors.white,
        ),
      ),
      home: HomePage(),
    );
  }
}

// ---------------------------------------------------
// TELA 1: HOME PAGE (Com Lista CRUD Completa)
// ---------------------------------------------------
class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Lista em memória (Simulando o Banco de Dados)
  List<Map<String, String>> _ocorrencias = [];

  // MÉTODOS DO CRUD (UPDATE E DELETE)
  
  // Função para Excluir (Delete)
  void _excluirOcorrencia(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir chamado?'),
        content: const Text('Tem certeza que deseja apagar esta ocorrência?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx), // Fecha o pop-up
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() {
                _ocorrencias.removeAt(index); // Remove da lista
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Chamado excluído.')),
              );
            },
            child: const Text('Excluir', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Função para Editar (Update)
  void _editarOcorrencia(int index) {
    // Preenche o campo de texto com a descrição atual
    TextEditingController editController = TextEditingController(text: _ocorrencias[index]['descricao']);
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar Descrição'),
        content: TextField(
          controller: editController,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            labelText: 'Nova descrição',
          ),
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFB71C1C)),
            onPressed: () {
              setState(() {
                _ocorrencias[index]['descricao'] = editController.text; // Atualiza a lista
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Chamado atualizado com sucesso!')),
              );
            },
            child: const Text('Salvar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chamados T.I'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.support_agent, size: 60, color: Color(0xFFB71C1C)),
            const SizedBox(height: 10),
            const Text(
              'Bem-vindo!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            
            // Botão CREATE (Abre a Tela 2)
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB71C1C),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              label: const Text('Abrir Nova Ocorrência', style: TextStyle(fontSize: 16)),
              onPressed: () async {
                final novaOcorrencia = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => NovaOcorrenciaPage()),
                );

                if (novaOcorrencia != null) {
                  setState(() {
                    _ocorrencias.add(novaOcorrencia);
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Ocorrência adicionada com sucesso!')),
                  );
                }
              },
            ),
            
            const SizedBox(height: 30),
            const Text(
              'Ocorrências Recentes:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(color: Color(0xFFB71C1C)),
            
            // Área do READ, UPDATE e DELETE
            Expanded(
              child: _ocorrencias.isEmpty
                  ? const Center(
                      child: Text(
                        'Nenhuma ocorrência registrada ainda.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _ocorrencias.length,
                      itemBuilder: (context, index) {
                        final ocorrencia = _ocorrencias[index];
                        return Card(
                          elevation: 3,
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Colors.redAccent,
                              child: Icon(Icons.warning, color: Colors.white),
                            ),
                            title: Text(
                              ocorrencia['descricao']!,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text('Local: ${ocorrencia['localizacao']}'),
                            
                            // Botões de Update e Delete
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => _editarOcorrencia(index),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _excluirOcorrencia(index),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------
// TELA 2: NOVA OCORRÊNCIA (Apenas para CREATE)
// ---------------------------------------------------
class NovaOcorrenciaPage extends StatefulWidget {
  @override
  _NovaOcorrenciaPageState createState() => _NovaOcorrenciaPageState();
}

class _NovaOcorrenciaPageState extends State<NovaOcorrenciaPage> {
  final TextEditingController _descricaoController = TextEditingController();
  String _localizacaoAtual = "Localização não capturada";
  bool _carregando = false;

  Future<void> _capturarLocalizacao() async {
    setState(() {
      _carregando = true;
    });

    try {
      LocationPermission permissao = await Geolocator.checkPermission();
      if (permissao == LocationPermission.denied) {
        permissao = await Geolocator.requestPermission();
        if (permissao == LocationPermission.denied) {
          setState(() {
            _localizacaoAtual = "Permissão negada.";
            _carregando = false;
          });
          return;
        }
      }

      Position posicao = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      setState(() {
        _localizacaoAtual = "Lat: ${posicao.latitude.toStringAsFixed(4)}, Lng: ${posicao.longitude.toStringAsFixed(4)}";
        _carregando = false;
      });
      
    } catch (e) {
      setState(() {
        _localizacaoAtual = "Erro ao buscar localização.";
        _carregando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de Ocorrência'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _descricaoController,
              decoration: const InputDecoration(
                labelText: 'Descrição do Problema (Ex: Teclado não funciona)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.red[50],
                border: Border.all(color: const Color(0xFFB71C1C)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  const Icon(Icons.location_on, color: Color(0xFFB71C1C), size: 40),
                  const SizedBox(height: 10),
                  const Text('Local exato da ocorrência:', 
                    style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  _carregando 
                      ? const CircularProgressIndicator() 
                      : Text(_localizacaoAtual, textAlign: TextAlign.center),
                ],
              ),
            ),
            const SizedBox(height: 15),

            OutlinedButton.icon(
              icon: const Icon(Icons.gps_fixed),
              label: const Text('Capturar Minha Localização'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFB71C1C),
                side: const BorderSide(color: Color(0xFFB71C1C)),
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              onPressed: _capturarLocalizacao,
            ),
            
            const SizedBox(height: 50),
            
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB71C1C),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              onPressed: () {
                if (_descricaoController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Por favor, descreva o problema.')),
                  );
                  return;
                }

                Map<String, String> chamadoSalvo = {
                  'descricao': _descricaoController.text,
                  'localizacao': _localizacaoAtual,
                };

                Navigator.pop(context, chamadoSalvo);
              },
              child: const Text('Salvar Chamado', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}