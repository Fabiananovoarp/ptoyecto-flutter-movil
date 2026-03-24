import 'package:flutter/material.dart';
import 'package:proyecto_guia4/data/models/instructor_model.dart';
import 'package:proyecto_guia4/data/repositories/instructor_repository.dart';

class InstructorSelectorDialog  extends StatefulWidget{
  final InstructorRepository repository;
  const InstructorSelectorDialog({super.key, required this.repository});

  @override
  State<InstructorSelectorDialog> createState() =>
  _InstructorSelectorDialogState();
}
class _InstructorSelectorDialogState extends State<InstructorSelectorDialog>{
  String? _selectedId;
  String? _selectedNombre;

  @override
  Widget build(BuildContext context){
    return AlertDialog(
      title: const Text('seleccionar  instructor'),
      content: SizedBox(
        width: 400,
        child: StreamBuilder<List<InstructorModel>>(stream: widget.repository.watchAll(),
        builder: (context, snapshot){
          if(snapshot.hasError){
            return const Text('error cargando instructores');
          }
          if(!snapshot.hasData){
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!;
          if(items.isEmpty){
            return const Text('no hay instructores registrados');
          }
          return DropdownButtonFormField<String>(
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'instructor'),
            initialValue: _selectedId,
            items: items.map((item){
              return DropdownMenuItem<String>(
                value: item.id,
                child: Text(
                  item.nombrecompleto.isNotEmpty
                  ? item.nombrecompleto
                  : item.id,
                ),
              );
            }).toList(),
            onChanged: (valor){
              setState(() {
                _selectedId = valor;
                final found = items.firstWhere((item) => item.id == valor);
                _selectedNombre = found.nombrecompleto;
              });
            },
            );
        },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, null),
           child: const Text('cancelar'),
           ),
           ElevatedButton.icon(
            icon: const Icon(Icons.check),
            label: const Text('continuar'),
            onPressed: _selectedId == null
            ? null
            : (){
              Navigator.pop(context,{
                'id': _selectedId!,
                'nombre': _selectedNombre,
              }
              );
            }
            )
      ],
    );
  }
}