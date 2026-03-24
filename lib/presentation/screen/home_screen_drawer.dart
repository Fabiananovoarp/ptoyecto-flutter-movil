import 'package:flutter/material.dart';
import 'package:proyecto_guia4/data/repositories/instructor_repository.dart';
import 'package:proyecto_guia4/presentation/screen/ambiente_screen.dart';
import 'package:proyecto_guia4/presentation/screen/cuentadante_screen.dart';
import 'package:proyecto_guia4/presentation/screen/elemento_screen.dart';
import 'package:proyecto_guia4/presentation/screen/instructor_screen.dart';
import 'package:proyecto_guia4/presentation/widgets/instructor_selector_dialog.dart';

class HomeScreenDrawer  extends StatefulWidget{
  const HomeScreenDrawer ({super.key});
  @override
  State<HomeScreenDrawer> createState()=> _HomeScreenDrawerState();
}
 class _HomeScreenDrawerState extends State<HomeScreenDrawer>{
   int _currentIndex = 0;
  final List<Widget> _screens =[
    const AmbienteScreen(),
    const InstructorScreen(), //PARA HACER INSTRUCTOR//
    const ElementoScreen(),
  ];
   final InstructorRepository _instructorRepository = InstructorRepository();
   Future<void> _openCuentadanteFlow() async{
    //abrir el selector para instructores (dialog)
    final resultado = await showDialog<Map<String, String?>>(
      context: context,
      builder: (_) =>
      InstructorSelectorDialog(repository: _instructorRepository),
    );
    //si el usuario cancela la accion
    if(resultado == null){
      return;
    }
    final instructorId = resultado['id']!;
    final instructorNombre = resultado['nombre'];

    if(!mounted) return;
    //abrir la ventana cuentadante con el instructor seleccionado
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => CuentadanteScreen(
        instructorId: instructorId,
        instructorNombre: instructorNombre,),
        ),
        );
   }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('aplicacion ambientes sena')),
      drawer: Drawer(
        child: ListView(
          children: [const DrawerHeader(child: Text('Menu principal')),
          ListTile(title: const Text('Ambientes de formacion'), //AMBIENTES//
             onTap: (){
            setState(() =>_currentIndex = 0);
            Navigator.pop(context);
          },
          ),
           ListTile(
             leading: const Icon(Icons.meeting_room),
            title: const Text('instructores'), //INSTRUCTORES//
          onTap: (){
            setState(() =>_currentIndex = 1);
            Navigator.pop(context);
          },
          ),
         ListTile(
          leading:  const Icon(Icons.inventory_2),
          title: const Text('elementos'), //elementos//
          onTap: (){
            setState(() =>_currentIndex = 2);
            Navigator.pop(context);
          },
          ),
          const Divider(),
          //ventana cuentadante con instructor seleccionado
          ListTile(
            leading: const Icon(Icons.assignment_ind),
            title: const Text('cuentadante(asignar elementos)'),
            onTap: (){
              Navigator.pop(context); //se crea el drawer
              _openCuentadanteFlow(); //se abre el selector de instructor
            },
          )
          ],
        )
      ),
      body: _screens[_currentIndex],
    );
  }
  }
 