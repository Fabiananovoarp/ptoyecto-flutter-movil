import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:proyecto_guia4/data/models/instructor_model.dart';
import 'package:proyecto_guia4/logic/bloc/instructor_bloc.dart/instructor_bloc.dart';
import 'package:proyecto_guia4/logic/bloc/instructor_bloc.dart/instructor_event.dart';
import 'package:proyecto_guia4/logic/bloc/instructor_bloc.dart/instructor_state.dart';

class InstructorScreen extends StatelessWidget {
  const InstructorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Instructores')),
      body: BlocBuilder<InstructorBloc, InstructorState>(
        builder: (context, state) {
          if (state is InstructorLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is InstructorLoaded) {
            return ListView.builder(
              itemCount: state.instructores.length,
              itemBuilder: (context, index) {
                final instructor = state.instructores[index];
                return ListTile(
                  title: Text('Nombre: ${instructor.nombrecompleto}'),
                  subtitle: Text('Area: ${instructor.area} * Celular:  ${instructor.celular}'),
                  trailing: IconButton(
                    onPressed: () {
                      context.read<InstructorBloc>().add(
                        DeleteInstructor(instructor.id),
                      );
                    },
                    icon: const Icon(Icons.delete),
                  ),
                  onTap: () {
                    _showInstructorDialog(context, instructor);
                  },
                );
              },
            );
          } else if (state is InstructorError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          return const Center(child: Text('No hay datos'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showInstructorDialog(context, null),
        child: const Icon(Icons.add),
      ),
    );
  }

  //Metodo _showInstructorDialog
  void _showInstructorDialog(
    BuildContext context,
    InstructorModel? instructor,
  ) {
    final nombrecompletoController = TextEditingController(
      text: instructor?.nombrecompleto ?? '',
    );
    final areaController = TextEditingController(text: instructor?.area ?? '');
    final celularController = TextEditingController(
      text: instructor?.celular ?? '',
    );
    final cedulaController = TextEditingController(
      text: instructor?.cedula ?? '',
    );
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          instructor == null ? 'Adicionar instructor ' : 'Editar instructor',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            TextField(
              controller: nombrecompletoController,
              decoration: const InputDecoration(labelText: 'nombre instructor'),
            ),
            TextField(
              controller: areaController,
              decoration: const InputDecoration(labelText: 'area instructor'),
            ),
            TextField(
              controller: celularController,
              decoration: const InputDecoration(labelText: 'número celular'),
            ),
            TextField(
              keyboardType: TextInputType.number,
              controller: cedulaController,
              decoration: const InputDecoration(labelText: 'numero documento'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final newInstructor = InstructorModel(
                id: instructor?.id ?? '',
                nombrecompleto: nombrecompletoController.text.trim(),
                area: areaController.text.trim(),
                celular: celularController.text.trim(),
                cedula: cedulaController.text.trim(),
              );
              if (instructor == null) {
                context.read<InstructorBloc>().add(
                  AddInstructor(newInstructor),
                );
              }
              Navigator.pop(context);
            },
            child: const Text('guardar'),
          ),
        ],
      ),
    );
  }
}
