import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:proyecto_guia4/data/models/ambiente_model.dart';
import '../../logic/bloc/ambiente_bloc.dart/ambiente_event.dart';
import '../../logic/bloc/ambiente_bloc.dart/ambiente_state.dart';
import '../../logic/bloc/ambiente_bloc.dart/ambiente_bloc.dart';

class AmbienteScreen extends StatelessWidget {
  const AmbienteScreen({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('ambientirijillos')),
      body: BlocBuilder<AmbienteBloc,AmbienteState>(builder: (context, state){
        if(state is AmbienteLoading){
          return const Center(child: CircularProgressIndicator());
        } else if (state is AmbienteLoaded){
          return ListView.builder(
            itemCount: state.ambientes.length,
            itemBuilder: (context, index) {
              final ambiente = state.ambientes[index];
              return ListTile(
                title: Text('NombreAmbiente: ${ambiente.nombre}'),
                subtitle: Text('  Tipo: ${ambiente.tipo}  Observacion:${ambiente.observacion}'),
                trailing: IconButton(
                  onPressed: (){
                    context.read<AmbienteBloc>().add(
                      DeleteAmbiente(ambiente.id),
                    );
                  }, 
                  icon: const Icon(Icons.heart_broken)
                  ),
                  onTap: (){
                    _showAmbienteDialog(context, ambiente);
                  },
              );
            },
          );
        }
        else if(state is AmbienteError){
          return Center(child: Text('error: ${state.message}'),);
        }
        return const Center(child: Text('no hay datos para mostrar'));
      },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAmbienteDialog(context, null),
        child: const Icon(Icons.add),
      ),
    );
  }
    //_showAmbienteDialog//
    void _showAmbienteDialog(BuildContext context, AmbienteModel? ambiente){
      final nombreController =TextEditingController(text: ambiente?.nombre ?? '',);
      final tipoController = TextEditingController(text: ambiente?.tipo ?? '',);
      final observacionController = TextEditingController(text: ambiente?.observacion ?? '');

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(ambiente == null ? 'adicionar ambiente': 'editar ambiente'),
          content: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              TextField(
                controller: nombreController,
                decoration: const InputDecoration(labelText: 'Nombre ambiente' ),
              ),
              TextField(controller: tipoController, decoration:const InputDecoration(labelText: 'tipo ambiente'),
              ),
              TextField(controller: observacionController, decoration:  const InputDecoration(labelText: 'observaciones del ambiente'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('cancelar'),
               ),
               ElevatedButton(
                onPressed: (){
                  final newAmbiente = AmbienteModel(
                    id: ambiente?.id ?? '',
                    nombre: nombreController.text.trim(),
                    tipo: tipoController.text.trim(),
                    observacion: observacionController.text.trim(),
                  );
                  if(ambiente == null){
                    context.read<AmbienteBloc>().add(AddAmbiente(newAmbiente));
                  }
                  else{
                    context.read<AmbienteBloc>().add(UpdateAmbiente(newAmbiente));
                  }
                  Navigator.pop(context);
                },
                child: const Text('Guardar') // AQUI VAMOS//
                ),
          ],
        ));
    }
}