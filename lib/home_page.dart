import 'package:flutter/material.dart';
import 'models/product.dart';
import 'services/api_service.dart';
import 'detail_page.dart';
import 'register_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService _api = ApiService(); // usa mock para probar
  List<Product> _products = [];
  List<Product> _filtered = [];
  bool _loading = false;
  String _query = "";

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _loading = true);
    try {
      final products = await _api.getProducts();
      setState(() {
        _products = products;
        _applyFilter();
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error cargando productos: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  void _applyFilter() {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) {
      _filtered = List<Product>.from(_products);
    } else {
      _filtered = _products
          .where(
            (p) =>
                p.name.toLowerCase().contains(q) ||
                p.category.toLowerCase().contains(q),
          )
          .toList();
    }
  }

  void _onSearchChanged(String val) {
    setState(() {
      _query = val;
      _applyFilter();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Productos')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Buscar por nombre o categoría...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _filtered.isEmpty
                ? const Center(child: Text('No hay productos'))
                : ListView.builder(
                    itemCount: _filtered.length,
                    itemBuilder: (context, idx) {
                      final p = _filtered[idx];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: ListTile(
                          title: Text(p.name),
                          subtitle: Text(
                            'Categoria: ${p.category}  •  \$${p.price}',
                          ),
                          trailing: TextButton(
                            child: const Text('Ver detalle'),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DetailPage(product: p),
                                ),
                              ).then((value) {
                                // si viene true, recargamos la lista
                                if (value == true) _loadProducts();
                              });
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),

          Padding(
            padding: const EdgeInsets.all(12.0),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const RegisterPage()),
                ).then((value) {
                  if (value == true) _loadProducts();
                });
              },
              icon: const Icon(Icons.add),
              label: const Text('Agregar producto'),
            ),
          ),
        ],
      ),
    );
  }
}
