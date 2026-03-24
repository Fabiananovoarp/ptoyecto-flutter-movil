import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart'; // Para ImagePicker, XFile, ImageSource

import 'package:proyecto_guia4/data/models/elemento_model.dart';
import 'package:proyecto_guia4/logic/bloc/elemento_bloc/elemento_bloc.dart' as elemento_bloc;
import 'package:proyecto_guia4/logic/bloc/elemento_bloc/elemento_event.dart';
import 'package:proyecto_guia4/logic/bloc/elemento_bloc/elemento_state.dart';

import 'package:proyecto_guia4/logic/bloc/ambiente_bloc.dart/ambiente_bloc.dart';
import 'package:proyecto_guia4/logic/bloc/ambiente_bloc.dart/ambiente_state.dart';

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/widgets.dart';
// import 'package:image_picker/image_picker.dart';
// import '../../logic/bloc/ambiente_bloc.dart/ambiente_bloc.dart';

class ElementoScreen extends StatelessWidget{
 const ElementoScreen({super.key});
 
  @override  //en caso de error hay que hacer un casqueo
  Widget build(BuildContext context) {
      return BlocListener<elemento_bloc.ElementoBloc, ElementoState>(
        listener: (context, state){
          if(state is ElementoSucces){
            final msg = state.message;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
          }
          if(state is ElementoError){
            final msg = state.message;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
          }
        },
        child: Scaffold(appBar: AppBar(title: const Text('elementirijillos')),
        body: BlocBuilder<elemento_bloc.ElementoBloc, ElementoState>(builder: (context, state){
          if(state is ElementoLoading){
            return const Center(child: CircularProgressIndicator());
          }
          else if(state is ElementoLoaded){
            return _buildList(context, state);
          }
          else if(state is ElementoError){
            return Center(child: Text('error: ${state.message}'));
          }
            return const Center(child: Text('no hay datos'));
          },
        ),
        floatingActionButton: FloatingActionButton(onPressed: () => _showElementoDialog(context, null),
        child: const Icon(Icons.add)
        ),
        ),
        );  
  }

   Widget _buildList(BuildContext context, ElementoLoaded state){
    return ListView.builder(
    itemCount: state.elementos.length,
    itemBuilder: (context, index){
      final elemento = state.elementos[index];
      final hasFoto = (elemento.foto?.isNotEmpty ?? false);

      return ListTile(
        leading: hasFoto ? ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.network(
            elemento.foto!,
            width: 50,
            height: 50,
            fit: BoxFit.cover,
          ),
        ):const Icon(Icons.image_not_supported),
        title: Text(elemento.nombre),
        subtitle: Text('${elemento.tipo} - ${elemento.observacion}'),
        trailing: IconButton(onPressed: ()async{
          final bloc = context.read<elemento_bloc.ElementoBloc>();
          final elementoId = elemento.id;
          
          final confirm = await _confirmDelete(context);
          if(confirm == true){
            bloc.add(DeleteElemento(elementoId));
          }
        },
         icon: const Icon(Icons.delete_forever),
         tooltip: 'eliminar',
         ),
         onTap: () => _showElementoDialog(context, elemento),
      );
    }
    );
   }
   //Cuadro de confirmacion de eliminar
   Future<bool?> _confirmDelete(BuildContext context){
    return showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Confirmar eliminacion de elementos'),
      content: const Text('¿Desea eliminar este elemento?, esta acción no se puede deshacer'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false),
         child: const Text('cancelar'),
         ),
         ElevatedButton.icon(onPressed: () => Navigator.pop(ctx, true),
         icon: Icon(Icons.delete_forever_rounded),
         label:const Text('eliminar'),
         style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 185, 57, 111)),
         ),
      ],
    )
    );
   }
   //Formulario para crear y editar elementos
   void _showElementoDialog(BuildContext context, ElementoModel? elemento){
    //Controladores de texto
    final nombreController = TextEditingController(text: elemento?.nombre ?? '');
    final tipoController = TextEditingController(text: elemento?.tipo ?? '');
    final observacionController = TextEditingController(text: elemento?.observacion ?? '');
  //Variables estado local//
    String? fotoUrl = elemento?.foto;
    String? selectedAmbienteI = elemento?.ambienteId;
    String? imagePath;
    bool removeFoto = false;

    showDialog(
    context: context ,
    barrierDismissible: false,
    builder: (BuildContext dCtx){
      return StatefulBuilder(builder: (localCtx, setStateDialog){
        //Seleccion de imagen desde la galeria
        Future<void> pickImage() async{
          final messenger = ScaffoldMessenger.of(dCtx);
          try {
            final picker = ImagePicker();
            final XFile? picked = await picker.pickImage(source: ImageSource.gallery,imageQuality: 80,);
            if(picked == null) return;
            setStateDialog((){
              imagePath = picked.path;
              removeFoto = false;
            });
            messenger.showSnackBar(const SnackBar(content: Text('imagen seleccionada')));
          } catch (e) {
            messenger.showSnackBar(SnackBar(content: Text('error al seleccionar la imagen: $e')));
          }
        }
        //Alert dialog completo
        return AlertDialog(
          title: Text(elemento == null ? 'adicionar  elemento' :'Editar elemento'),
          content: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            //Campo nombre
            TextField(
              controller: nombreController,
              decoration:  const InputDecoration(
                labelText: 'nombre del elemento',
                border: OutlineInputBorder(), 
              ),
            ),
            const SizedBox(height: 8),
            TextField( controller: tipoController,
            decoration: const InputDecoration(
              labelText: 'tipo de elemento',
              border: OutlineInputBorder(),
            ) 
            ),
            const SizedBox(height: 8),
            TextField(controller: observacionController,
            decoration: InputDecoration(
              labelText: 'observacion del elemento',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
            ),
            const SizedBox(height: 12),
            //control de imagen
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: pickImage,
                  icon: const Icon(Icons.photo),
                  label: Text(
                    imagePath == null
                    ? 'seleecionar foto'
                    : 'foto seleccionada',
                  ),
                  ),
                  const SizedBox(width: 12,),
                  FilterChip(
                    selected: removeFoto,
                    onSelected: (sel){
                      setStateDialog((){
                        removeFoto = sel;
                        if(removeFoto){
                          imagePath =null;
                        }
                      });
                    },
                    label: const Text('quitar foto'),
                    selectedColor: const Color.fromARGB(255, 195, 84, 84),
                   ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 200,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: _buildPreviewImage(
                  imagePath: imagePath,
                  fotoUrl: fotoUrl,
                  removeFoto: removeFoto,
                ),
              ),
            ),
            //selector de ambientes
            BlocBuilder<AmbienteBloc, AmbienteState>(
              builder: (context, ambienteState){
                if(ambienteState is AmbienteLoading){
                  return const LinearProgressIndicator();
                }
                if(ambienteState is AmbienteLoaded){
                  final ambientes = ambienteState.ambientes;
                  return SizedBox(width: double.maxFinite,
                  child: DropdownButtonFormField<String>(
                    initialValue: (selectedAmbienteI?.isNotEmpty ?? false) ? selectedAmbienteI : null,
                    decoration: const InputDecoration(
                      labelText: 'seleccione ambiente',
                      border: OutlineInputBorder(),
                    ),
                    items: ambientes.map((a) => DropdownMenuItem<String>(value: a.id,child: Text(a.nombre)),
                    ) 
                    .toList(),
                    onChanged: (val) => setStateDialog(()=> selectedAmbienteI = val),
                    validator: (val) => (val == null || val.isEmpty) ? 'seleccione un ambiente' :null,
                    ),
                  );
                }
                if(AmbienteState is AmbienteError){
                  return Text('error cargando ambientes: ', style: const TextStyle(color: Color.fromARGB(255, 190, 20, 8)),
                  );
                }
                return const SizedBox.shrink();
              }),

          ],),
          )
          ),
          //ACCIONES
          actions: [
            TextButton(onPressed: () => Navigator.pop(dCtx,false), child: const Text('cancelar'),
            ),
            ElevatedButton.icon(icon: const Icon(Icons.save),label: const Text('guardar'),onPressed: (){final messenger = ScaffoldMessenger.of(dCtx);
            if(selectedAmbienteI == null || selectedAmbienteI!.isEmpty){
              messenger.showSnackBar(const SnackBar(content: Text('seleccione un ambiente')),
              );
              return;
            }
            if(nombreController.text.trim().isEmpty){
              messenger.showSnackBar(const SnackBar(content: Text('ingrese el nombre del elemento'),
              ),
              );
              return;
            }
            if(tipoController.text.trim().isEmpty){
              messenger.showSnackBar(const SnackBar(content: Text('ingrese el tipo del elemento')
              ),
              );
              return;
            }
            //Construir el elemento con copywhit
            final actualizado = elemento?.copywith(
              nombre: nombreController.text.trim(),
              tipo: tipoController.text.trim(),
              observacion: observacionController.text.trim(),
              ambienteId: selectedAmbienteI,
            ) ?? ElementoModel(
              id: '',
              nombre: nombreController.text.trim(),
              tipo: tipoController.text.trim(),
              observacion: observacionController.text.trim(),
              ambienteId: selectedAmbienteI!,
              foto: null,
              );
              //capturar el bloc antes de enviar
              final bloc = context.read<elemento_bloc.ElementoBloc>();
              //emitir el evento bloc
              if(elemento == null){
                bloc.add(AddElementoConFoto(elemento: actualizado, imagePath: imagePath,
                ),
                );
              }
              else{bloc.add(UpdateElementoConFoto(elemento: actualizado, imagePath: imagePath,removeFoto: removeFoto,
              ),
              );
              }
                Navigator.pop(dCtx, true);
            },
            ),
          ],
        );

      });
    });
   }
   //Construccion del preview de imagen
   Widget _buildPreviewImage({
    required String? imagePath,
    required String? fotoUrl,
    required bool removeFoto,
   }){
    final hasNewLocal = (imagePath?.isNotEmpty ?? false);
    final hasExisting = (fotoUrl?.isNotEmpty ?? false);

    if(hasNewLocal){
      return AspectRatio(aspectRatio: 4 / 3,
      child: Image.file(File(imagePath!),fit: BoxFit.cover),
      );
    }
    if(removeFoto){
      return _placeholderPreview('sin foto');
    }
    if(hasExisting){
      return AspectRatio(aspectRatio: 4/3, child: Image.network(fotoUrl!, fit: BoxFit.cover,),
      );
    }
    return  _placeholderPreview('no hay foto ');
   }
   Widget _placeholderPreview(String text){
    return Container(
      height: 120,
      decoration: BoxDecoration( 
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey.shade200,
        border: Border.all(color: Colors.grey.shade400),
        ),
        child: Center(
          child: Text(text,style: TextStyle(color: Colors.grey.shade700)),
        ),
     
    );
   }
 }