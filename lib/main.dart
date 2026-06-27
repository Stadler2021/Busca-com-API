import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';

void main() {
  runApp(const PokedexApp());
}

class PokedexApp extends StatelessWidget {
  const PokedexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pokédex',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.red,
      ),
      home: const PokedexPage(),
    );
  }
}

class PokedexPage extends StatefulWidget {
  const PokedexPage({super.key});

  @override
  State<PokedexPage> createState() => _PokedexPageState();
}

class _PokedexPageState extends State<PokedexPage> {
  final TextEditingController controller = TextEditingController();
  Map<String, dynamic>? pokemon;
  bool loading = false;

  Future<void> fetchPokemon() async {
    final input = controller.text.toLowerCase().trim();
    if (input.isEmpty) return;

    setState(() => loading = true);

    final url = Uri.parse("https://pokeapi.co/api/v2/pokemon/$input");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        setState(() {
          pokemon = jsonDecode(response.body);
        });
      } else {
        pokemon = null;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Pokémon não encontrado")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erro de conexão")),
      );
    }

    setState(() => loading = false);
  }

  Color getColor(String type) {
    switch (type) {
      case 'fire':
        return Colors.red;
      case 'water':
        return Colors.blue;
      case 'grass':
        return Colors.green;
      case 'electric':
        return Colors.amber;
      case 'psychic':
        return Colors.purple;
      case 'ice':
        return Colors.lightBlue;
      case 'dragon':
        return Colors.indigo;
      case 'dark':
        return Colors.brown;
      case 'fairy':
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final mainType = pokemon != null
        ? pokemon!['types'][0]['type']['name']
        : 'normal';

    final bgColor = getColor(mainType);

    return Scaffold(
      backgroundColor: bgColor.withOpacity(0.15),
      appBar: AppBar(
        title: const Text("Pokédex"),
        centerTitle: true,
        backgroundColor: bgColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: controller,
              onSubmitted: (_) => fetchPokemon(),
              decoration: InputDecoration(
                hintText: "Nome ou ID do Pokémon",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: loading ? null : fetchPokemon,
              child: loading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text("Buscar"),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: pokemon == null
                  ? const Center(
                      child: Text(
                        "Pesquise um Pokémon",
                        style: TextStyle(fontSize: 18),
                      ),
                    )
                  : buildPokemonCard(bgColor),
            )
          ],
        ),
      ),
    );
  }

  Widget buildPokemonCard(Color color) {
    final sprites = pokemon!['sprites']['other']['official-artwork']['front_default'];

    return SingleChildScrollView(
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                "#${pokemon!['id']}",
                style: const TextStyle(color: Colors.grey),
              ),

              Text(
                pokemon!['name'].toString().toUpperCase(),
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              CachedNetworkImage(
                imageUrl: sprites,
                height: 180,
              ),

              const SizedBox(height: 10),

              Wrap(
                spacing: 8,
                children: (pokemon!['types'] as List)
                    .map((t) => Chip(
                          backgroundColor: color.withOpacity(0.2),
                          label: Text(
                            t['type']['name'].toString().toUpperCase(),
                          ),
                        ))
                    .toList(),
              ),

              const SizedBox(height: 10),

              Text("Altura: ${pokemon!['height']}"),
              Text("Peso: ${pokemon!['weight']}"),

              const SizedBox(height: 20),

              const Text(
                "Status",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              ...pokemon!['stats'].map<Widget>((stat) {
                final value = stat['base_stat'];

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 90,
                        child: Text(stat['stat']['name']),
                      ),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: (value / 150).clamp(0.0, 1.0),
                          backgroundColor: Colors.grey.shade300,
                          color: color,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(value.toString()),
                    ],
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }
}