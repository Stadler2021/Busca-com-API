import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Book Finder',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController searchController = TextEditingController();

  List books = [];

  Future<void> searchBooks() async {
    final query = searchController.text;

    if (query.isEmpty) return;

    final url = Uri.parse(
      'https://www.googleapis.com/books/v1/volumes?q=$query',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      setState(() {
        books = data['items'] ?? [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Finder'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Pesquisar livro',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: searchBooks,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: books.length,
                itemBuilder: (context, index) {
                  final book = books[index]['volumeInfo'];

                  final title = book['title'] ?? 'Sem título';

                  final authors =
                      book['authors']?.join(', ') ?? 'Autor desconhecido';

                  final image = book['imageLinks']?['thumbnail'];

                  return Card(
                    child: ListTile(
                      leading: image != null
                          ? CachedNetworkImage(
                              imageUrl: image,
                              width: 50,
                              fit: BoxFit.cover,
                            )
                          : const Icon(Icons.book),

                      title: Text(title),

                      subtitle: Text(authors),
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