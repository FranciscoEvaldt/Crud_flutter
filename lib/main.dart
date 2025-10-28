import 'package:flutter/material.dart';
import 'database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.init();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cadastro Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Color(0xFFF4F6FA),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: DashboardPage(),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  DashboardPageState createState() => DashboardPageState();
}

class DashboardPageState extends State<DashboardPage> {
  final _nomeController = TextEditingController();
  final _numeroController = TextEditingController();
  final _filterController = TextEditingController();

  List<Map<String, dynamic>> _cadastros = [];
  List<Map<String, dynamic>> _filteredCadastros = [];
  int? _editingId;
  int _selectedIndex = 0; // 0 = Cadastros, 1 = Logs

  @override
  void initState() {
    super.initState();
    _atualizarLista();
    _filterController.addListener(_aplicarFiltro);
  }

  void _atualizarLista() async {
    var cadastros = await DatabaseHelper.listarCadastros();
    setState(() {
      _cadastros = cadastros;
      _aplicarFiltro();
    });
  }

  void _aplicarFiltro() {
    String filtro = _filterController.text.toLowerCase();
    setState(() {
      _filteredCadastros = _cadastros.where((c) =>
          c['nome'].toString().toLowerCase().contains(filtro) ||
          c['numero'].toString().contains(filtro)).toList();
    });
  }

  void _salvarOuAtualizar() async {
    String nome = _nomeController.text.trim();
    int? numero = int.tryParse(_numeroController.text.trim());

    if (nome.isEmpty || numero == null || numero <= 0) {
      _mostrarErro('Preencha os campos corretamente.');
      return;
    }

    try {
      if (_editingId == null) {
        await DatabaseHelper.inserirCadastro(nome, numero);
      } else {
        await DatabaseHelper.atualizarCadastro(_editingId!, nome, numero);
        _editingId = null;
      }
      _nomeController.clear();
      _numeroController.clear();
      _atualizarLista();
    } catch (e) {
      _mostrarErro('Número já existe!');
    }
  }

  void _editar(Map<String, dynamic> cadastro) {
    setState(() {
      _editingId = cadastro['id'];
      _nomeController.text = cadastro['nome'];
      _numeroController.text = cadastro['numero'].toString();
      _selectedIndex = 0; // volta para tela de cadastro
    });
  }

  void _deletar(int id) async {
    await DatabaseHelper.deletarCadastro(id);
    _atualizarLista();
  }

  void _mostrarErro(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Erro'),
        content: Text(msg),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('OK'))
        ],
      ),
    );
  }

  Widget _buildMenu() {
    return NavigationRail(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (int index) {
        setState(() {
          _selectedIndex = index;
        });
      },
      labelType: NavigationRailLabelType.all,
      destinations: [
        NavigationRailDestination(
          icon: Icon(Icons.list_alt),
          label: Text('Cadastros'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.history),
          label: Text('Logs'),
        ),
      ],
    );
  }

  Widget _buildCadastroForm() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: TextField(
                controller: _nomeController,
                decoration: InputDecoration(
                  labelText: 'Nome',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: TextField(
                controller: _numeroController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Número',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            SizedBox(width: 16),
            ElevatedButton(
              onPressed: _salvarOuAtualizar,
              child: Text(_editingId == null ? 'Salvar' : 'Atualizar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCadastroList() {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: TextField(
            controller: _filterController,
            decoration: InputDecoration(
              labelText: 'Filtrar cadastros',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _filteredCadastros.length,
            itemBuilder: (context, index) {
              var item = _filteredCadastros[index];
              return Card(
                margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigoAccent,
                    child: Text(item['numero'].toString(), style: TextStyle(color: Colors.white)),
                  ),
                  title: Text(item['nome']),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, color: Colors.orange),
                        onPressed: () => _editar(item),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deletar(item['id']),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLogs() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: DatabaseHelper.listarLogs(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
        var logs = snapshot.data!;
        return ListView.builder(
          itemCount: logs.length,
          itemBuilder: (context, index) {
            var log = logs[index];
            Color cor = log['operacao'] == 'Insert'
                ? Colors.green
                : log['operacao'] == 'Update'
                    ? Colors.orange
                    : Colors.red;
            IconData icon = log['operacao'] == 'Insert'
                ? Icons.add_circle
                : log['operacao'] == 'Update'
                    ? Icons.edit
                    : Icons.delete;
            return Card(
              margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: Icon(icon, color: cor),
                title: Text(log['operacao']),
                subtitle: Text(log['datahora']),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          _buildMenu(),
          VerticalDivider(thickness: 1, width: 1),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: _selectedIndex == 0
                  ? Column(
                      children: [
                        _buildCadastroForm(),
                        SizedBox(height: 16),
                        Expanded(child: _buildCadastroList()),
                      ],
                    )
                  : _buildLogs(),
            ),
          ),
        ],
      ),
    );
  }
}
