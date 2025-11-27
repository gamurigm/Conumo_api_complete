import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/producto_viewmodel.dart';
import '../../domain/entities/producto_entity.dart';

// falta renderizar el stock !!!s
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductoViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text("Productos")),
      body: vm.loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: vm.productos.length,
              itemBuilder: (_, i) {
                final p = vm.productos[i];
                final stockText = p.stock > 0 ? p.stock.toString() : 'N/D';
                return ListTile(
                  title: Text(p.nombre),
                  isThreeLine: true,
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Precio: \$${p.precio.toStringAsFixed(2)}"),
                      Row(
                        children: [
                          if (p.categoria.isNotEmpty)
                            Text("Categoría: ${p.categoria}"),
                          if (p.categoria.isNotEmpty) const SizedBox(width: 12),
                          Text("Stock: $stockText"),
                        ],
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showProductDialog(context, vm, p),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => vm.deleteProductos(p.id),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showProductDialog(context, vm, null),
      ),
    );
  }

  void _showProductDialog(
    BuildContext context,
    ProductoViewModel vm,
    ProductoEntity? product,
  ) {
    final nombreController = TextEditingController(text: product?.nombre ?? '');
    final precioController = TextEditingController(
      text: product?.precio.toString() ?? '',
    );
    final stockController = TextEditingController(
      text: product?.stock.toString() ?? '',
    );
    final categoriaController = TextEditingController(
      text: product?.categoria ?? '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(product == null ? "Agregar Producto" : "Editar Producto"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreController,
                decoration: const InputDecoration(labelText: "Nombre"),
              ),
              TextField(
                controller: precioController,
                decoration: const InputDecoration(labelText: "Precio"),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: stockController,
                decoration: const InputDecoration(labelText: "Stock"),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: categoriaController,
                decoration: const InputDecoration(labelText: "Categoría"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () {
              final nombre = nombreController.text;
              final precio = double.tryParse(precioController.text) ?? 0.0;
              final stock = int.tryParse(stockController.text) ?? 0;
              final categoria = categoriaController.text;

              if (product == null) {
                // Create
                final newProduct = ProductoEntity(
                  id: '',
                  nombre: nombre,
                  precio: precio,
                  stock: stock,
                  categoria: categoria,
                );
                vm.createProductos(newProduct);
              } else {
                // Update
                final updatedProduct = ProductoEntity(
                  id: product.id,
                  nombre: nombre,
                  precio: precio,
                  stock: stock,
                  categoria: categoria,
                );
                vm.updateProductos(product.id, updatedProduct);
              }
              Navigator.pop(ctx);
            },
            child: const Text("Guardar"),
          ),
        ],
      ),
    );
  }
}
