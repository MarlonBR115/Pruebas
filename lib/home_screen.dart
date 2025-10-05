import 'dart:math';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// No necesitas 'firebase_database' si solo usas Firestore.
// import 'package:firebase_database/firebase_database.dart';

void main() async {
  // Asegura que Flutter esté inicializado antes de usar plugins.
  WidgetsFlutterBinding.ensureInitialized();
  // Inicializa Firebase.
  await Firebase.initializeApp();
  runApp(const HomeScreen());
}

// 1. HomeScreen ahora es un StatefulWidget.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// 2. Se creó _HomeScreenState para manejar el estado.
class _HomeScreenState extends State<HomeScreen> {
  // 3. Las variables (controladores) ahora viven en este estado.
  final TextEditingController _nombre = TextEditingController();
  final TextEditingController _precio = TextEditingController();

  // Es una buena práctica liberar los recursos de los controladores
  // cuando el widget ya no es necesario para evitar fugas de memoria.
  @override
  void dispose() {
    _nombre.dispose();
    _precio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // Pasamos los controladores a ProductosScreen a través de su constructor.
      home: ProductosScreen(
        nombreController: _nombre,
        precioController: _precio,
      ),
    );
  }
}

class ProductosScreen extends StatefulWidget {
  // Definimos los controladores que recibirá esta pantalla.
  final TextEditingController nombreController;
  final TextEditingController precioController;

  const ProductosScreen({
    super.key,
    required this.nombreController,
    required this.precioController,
  });

  @override
  State<ProductosScreen> createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  // La lista almacenará los productos obtenidos de Firestore.
  List<Map<String, dynamic>> productos = [];

  @override
  void initState() {
    super.initState();
    // Llamamos a la función para obtener los datos cuando la pantalla se carga.
    obtenerProductos();
  }

  // Función corregida para CREAR un nuevo producto.
  Future<void> crearProducto() async {
    // Validar que los campos no estén vacíos.
    if (widget.nombreController.text.isEmpty ||
        widget.precioController.text.isEmpty) {
      print('El nombre y el precio no pueden estar vacíos.');
      return; // Detiene la ejecución si los campos están vacíos.
    }
    try {
      await FirebaseFirestore.instance.collection('Producto').add({
        'nombre': widget.nombreController.text,
        'precio': double.tryParse(widget.precioController.text)
      });

      // Limpia los campos de texto después de agregar el producto.
      widget.nombreController.clear();
      widget.precioController.clear();
      
      // Vuelve a cargar la lista de productos para mostrar el nuevo.
      obtenerProductos();

    } catch (e) {
      print('Error al crear el producto: $e');
    }
  }

  // Función para OBTENER los datos de Firestore.
  Future<void> obtenerProductos() async {
    try {
      final snapshot =
          await FirebaseFirestore.instance.collection('Producto').get();

      if (!mounted) return;

      setState(() {
        productos = snapshot.docs
            .map((doc) => {
                  'id': doc.id,
                  ...doc.data(),
                })
            .toList();
      });
    } catch (e) {
      print('Error al obtener productos: $e');
    }
  }

  Future<void> actualizarProducto(String id) async {
    try{
    await FirebaseFirestore.instance.collection('Producto').doc(id).update({
      'nombre': widget.nombreController.text,
      'precio': widget.precioController.text,
    });
    widget.nombreController.clear();
    widget.precioController.clear();
    } catch (e) {
      print('Error al actualizar el producto: $e');
    }
  }

  Future<void> eliminarProducto(String id) async {
    try{
    await FirebaseFirestore.instance.collection('Producto').doc(id).delete();
    } catch (e) {
      print('Error al eliminar el producto: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Productos (Firestore)'),
        backgroundColor: Colors.blueAccent,
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              // Usamos el controlador pasado desde HomeScreen.
              controller: widget.nombreController,
              decoration: const InputDecoration(
                labelText: 'Nombre del producto',
                hintText: 'Coloque el nombre del producto',
              ),
            ),
            const SizedBox(height: 10), // Espacio entre los campos
            TextField(
              // Usamos el controlador pasado desde HomeScreen.
              controller: widget.precioController,
              decoration: const InputDecoration(
                labelText: 'Precio del producto',
                hintText: 'Coloque el precio del producto',
              ),
              keyboardType: TextInputType.number, // Teclado numérico para el precio
            ),
            const SizedBox(height: 20), // Espacio antes del botón
            ElevatedButton(
              onPressed: crearProducto, // Llama a la función corregida.
              child: const Text('Agregar Producto'),
            ),
            const SizedBox(height: 20),
            // Widget para mostrar la lista de productos.
            Expanded(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance.collection('Producto').snapshots(),
                builder: (context, snapshot) {
                  if(!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator(),);
                  }
                  final docs = snapshot.data!.docs;
                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final lista = docs[index];
                      return ListTile(
                        title: Text(lista['nombre']),
                        subtitle: Text('Precio: S/${lista['precio']}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: (){
                                widget.nombreController.text = lista['nombre'];
                                widget.precioController.text = lista['precio'.toString()];
                                actualizarProducto(lista.id);
                              },
                              icon: const Icon(Icons.update, color: Colors.purple,),
                              ),
                            IconButton(
                              onPressed: (){
                                eliminarProducto(lista.id);
                              },
                              icon: const Icon(Icons.delete, color: Colors.red,),
                              )
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}