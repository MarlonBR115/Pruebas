import 'package:flutter/material.dart';
import "package:firebase_core/firebase_core.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import 'package:firebase_database/firebase_database.dart';
import 'home_screen.dart';
import 'clients_screen.dart';
import 'ubications_screen.dart';

void main()async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const BottomNav(),
      theme: ThemeData(primarySwatch: Colors.blue,
      ),
    );
  }
}

class BottomNav extends StatefulWidget {
  const BottomNav({super.key});

  @override
  State<BottomNav> createState() => _BottomNavState();
  }

class _BottomNavState extends State<BottomNav> {
  int _posicion = 0;
  final List<Widget> _pantallas = const [
    HomeScreen(),
    ClientsScreen(),
    UbicationsScreen(),
  ];
  void _onItemTapped(int index) {
    setState(() {
      _posicion = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pantallas[_posicion],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _posicion,
        onTap: _onItemTapped,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Inicio",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: "Clientes",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: "Ubicación",
          ),
        ],
      ),
    );
  }
}