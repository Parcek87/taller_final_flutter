import 'package:flutter/material.dart';
import 'models/product.dart';
import 'services/api_service.dart';
import 'register_page.dart';

class DetailPage extends StatefulWidget {
  final Product product;
  const DetailPage({super.key, required this.product});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final ApiService _api = ApiService();

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Confirmar'),
        content: const Text('¿Eliminar este producto?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _api.deleteProduct(widget.product.id);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Producto eliminado')));
      Navigator.pop(context, true); // regresamos true para que Home recargue
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(
      appBar: AppBar(title: Text(p.name)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ID: ${p.id}'),
            const SizedBox(height: 8),
            Text('Nombre: ${p.name}'),
            const SizedBox(height: 8),
            Text('Descripción: ${p.description}'),
            const SizedBox(height: 8),
            Text('Precio: \$${p.price}'),
            const SizedBox(height: 8),
            Text('Categoría: ${p.category}'),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.edit),
              label: const Text('Editar'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => RegisterPage(product: p)),
                ).then((value) {
                  if (value == true)
                    Navigator.pop(context, true); // indica que hubo cambio
                });
              },
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              icon: const Icon(Icons.delete),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              label: const Text('Eliminar'),
              onPressed: _delete,
            ),
          ],
        ),
      ),
    );
  }
}
