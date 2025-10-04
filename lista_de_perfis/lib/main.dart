import 'dart:convert';
import 'package:flutter/material.dart';

// Ponto de entrada da aplicação
void main() {
  runApp(const UserProfileApp());
}

class UserProfileApp extends StatelessWidget {
  const UserProfileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lista de Perfis',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const UserProfileScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// ----------------- MODELO DE DADOS (DATA MODEL) -----------------
// Classe que representa o perfil de um usuário
class User {
  final String name;
  final int age;
  final String city;

  User({
    required this.name,
    required this.age,
    required this.city,
  });

  // Factory constructor para criar um User a partir de um Map (JSON)
  // AQUI ACONTECE A VALIDAÇÃO DE DADOS INDIVIDUAIS
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      // Se 'name' for nulo ou não existir, usa 'Nome Indisponível'
      name: json['name'] ?? 'Nome Indisponível',
      // Se 'age' for nulo ou não for um inteiro, usa 0
      age: (json['age'] is int) ? json['age'] : 0,
      // Se 'city' for nulo ou não existir, usa 'Cidade Desconhecida'
      city: json['city'] ?? 'Cidade Desconhecida',
    );
  }
}

// ----------------- TELA PRINCIPAL (UI) -----------------
class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  // Usamos um Future para representar a busca de dados que pode demorar
  late Future<List<User>> _usersFuture;

  @override
  void initState() {
    super.initState();
    // Inicia a "busca" dos dados quando a tela é criada
    _usersFuture = _fetchUsers();
  }

  // Função que SIMULA uma chamada de API para buscar os dados
  Future<List<User>> _fetchUsers() async {
    // Simula um atraso de 2 segundos, como se fosse uma chamada de rede
    await Future.delayed(const Duration(seconds: 2));

    // ---- DADOS SIMULANDO UM JSON ----
    // Note que o terceiro usuário não tem a chave 'city' para testar a validação
    const jsonString = '''
      [
        {
          "name": "Emilly Pessutti",
          "age": 25,
          "city": "Medianeira"
        },
        {
          "name": "João Silva",
          "age": 32,
          "city": "São Paulo"
        },
        {
          "name": "Ana Souza",
          "age": 28
        },
        {
          "name": "Pedro Santos",
          "age": "idade_invalida",
          "city": "Curitiba"
        }
      ]
    ''';
    
    // Descomente a linha abaixo para testar o cenário de lista vazia
    // const jsonString = '[]'; 
    
    // Descomente a linha abaixo para testar o cenário de erro no JSON
    // const jsonString = 'json_invalido'; 

    try {
      // Decodifica a string JSON para uma lista de Maps
      final List<dynamic> jsonList = jsonDecode(jsonString);

      // Converte a lista de Maps em uma lista de objetos User
      // O método User.fromJson() é chamado para cada item, validando os dados
      return jsonList.map((jsonItem) => User.fromJson(jsonItem)).toList();
    } catch (e) {
      // Se o JSON for malformado, lança um erro que o FutureBuilder irá capturar
      throw Exception('Falha ao decodificar o JSON.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfis de Usuários'),
      ),
      // FutureBuilder é o widget ideal para construir a UI a partir de um Future
      body: FutureBuilder<List<User>>(
        future: _usersFuture,
        builder: (context, snapshot) {
          // VALIDAÇÃO 1: Enquanto os dados estão carregando
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // VALIDAÇÃO 2: Se ocorreu um erro na busca dos dados
          if (snapshot.hasError) {
            return Center(child: Text('Erro ao carregar perfis: ${snapshot.error}'));
          }

          // VALIDAÇÃO 3: Se os dados foram carregados, mas a lista é nula ou vazia
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Nenhum usuário encontrado.'));
          }

          // SUCESSO: Se tudo deu certo, exibe a lista
          final users = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(user.name.isNotEmpty ? user.name[0] : '?'),
                  ),
                  title: Text(user.name),
                  subtitle: Text('Idade: ${user.age} | Cidade: ${user.city}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}