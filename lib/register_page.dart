import 'package:flutter/material.dart';
import 'models/product.dart';
import 'services/api_service.dart';

class RegisterPage extends StatefulWidget {
  final Product? product;
  const RegisterPage({super.key, this.product});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _api = ApiService();

  late TextEditingController _nameC;
  late TextEditingController _descC;
  late TextEditingController _priceC;
  late TextEditingController _catC;

  @override
  void initState() {
    super.initState();
    _nameC = TextEditingController(text: widget.product?.name ?? '');
    _descC = TextEditingController(text: widget.product?.description ?? '');
    _priceC = TextEditingController(
      text: widget.product?.price.toString() ?? '',
    );
    _catC = TextEditingController(text: widget.product?.category ?? '');
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameC.text.trim();
    final desc = _descC.text.trim();
    final price = int.tryParse(_priceC.text.trim()) ?? 0;
    final cat = _catC.text.trim();

    if (widget.product == null) {
      // crear
      final p = Product(
        id: 0,
        name: name,
        description: desc,
        price: price,
        category: cat,
      );
      await _api.createProduct(p);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Producto creado')));
      Navigator.pop(context, true);
    } else {
      // actualizar
      final p = Product(
        id: widget.product!.id,
        name: name,
        description: desc,
        price: price,
        category: cat,
      );
      await _api.updateProduct(p);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Producto actualizado')));
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Editar Producto' : 'Registrar Producto'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameC,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) => v!.isEmpty ? 'Ingrese nombre' : null,
              ),
              TextFormField(
                controller: _descC,
                decoration: const InputDecoration(labelText: 'Descripción'),
                validator: (v) => v!.isEmpty ? 'Ingrese descripción' : null,
              ),
              TextFormField(
                controller: _priceC,
                decoration: const InputDecoration(labelText: 'Precio'),
                keyboardType: TextInputType.number,
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Ingrese precio' : null,
              ),
              TextFormField(
                controller: _catC,
                decoration: const InputDecoration(labelText: 'Categoría'),
                validator: (v) => v!.isEmpty ? 'Ingrese categoría' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _save, child: const Text('Guardar')),
            ],
          ),
        ),
      ),
    );
  }
}
