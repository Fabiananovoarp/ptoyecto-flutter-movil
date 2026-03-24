import 'package:flutter/material.dart';
import 'package:proyecto_guia4/data/repositories/instructor_repository.dart';
import 'package:proyecto_guia4/presentation/screen/ambiente_screen.dart';
import 'package:proyecto_guia4/presentation/screen/cuentadante_screen.dart';
import 'package:proyecto_guia4/presentation/screen/elemento_screen.dart';
import 'package:proyecto_guia4/presentation/screen/instructor_screen.dart';
import 'package:proyecto_guia4/presentation/widgets/instructor_selector_dialog.dart';

class HomeScreenBottomNav extends StatefulWidget {
  const HomeScreenBottomNav({super.key});

  @override
  State<HomeScreenBottomNav> createState() => _HomeScreenBottomNavState();
}

class _HomeScreenBottomNavState extends State<HomeScreenBottomNav> {
  int _currentIndex = 0;
  final InstructorRepository _instructorRepository = InstructorRepository();
  final List<Widget> _screens = const [
    AmbienteScreen(),
    InstructorScreen(),
    ElementoScreen(),
    
  ];
  //METODO especial para abrir cuentadantes
  Future<void> _openCuentadanteFlow() async {
    final resultado = await showDialog(
      context: context,
      builder: (_) =>
          InstructorSelectorDialog(repository: _instructorRepository),
    );
    if (resultado == null) return;
    final instructorId = resultado['id']!;
    final instructorNombre = resultado['nombre'];

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CuentadanteScreen(
          instructorId: instructorId,
          instructorNombre: instructorNombre,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('gestion de ambientes SENA')),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.pinkAccent,
        unselectedItemColor: Colors.pink,
        onTap: (index) {
          if (index == 3) {
            //boton cuentadantes
            _openCuentadanteFlow();
            return;
          }
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.meeting_room),
            label: 'ambientes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'instructores',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory),
            label: 'Elementos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_ind),
            label: 'cuentadantes',
          ),
        ],
      ),
    );
  }
}
