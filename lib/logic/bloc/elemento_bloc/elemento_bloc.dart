import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:proyecto_guia4/core/cloudinary_service.dart';
import 'package:proyecto_guia4/data/models/elemento_model.dart';
import 'package:proyecto_guia4/data/repositories/elemento_repository.dart';
// import 'package:proyecto_guia4/logic/bloc/ambiente_bloc.dart/ambiente_event.dart';
import 'package:proyecto_guia4/logic/bloc/elemento_bloc/elemento_event.dart';
import 'package:proyecto_guia4/logic/bloc/elemento_bloc/elemento_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// import 'elemento_event.dart';

class ElementoBloc extends Bloc<ElementoEvent, ElementoState> {
 final ElementoRepository repository;
 final CloudinaryService cloudinary;

  ElementoBloc(this.repository, this.cloudinary): super(ElementoInitial()){
    on<LoadElementos>(_onLoadElementos);
    on<AddElemento>(_onAddElemento);
    on<UpdateElemento>(_onUpdateElemento);
    on<DeleteElemento>(_onDeleteElemento);
      //CON FOTO
     on<AddElementoConFoto>(_onAddElementoConFoto);
     on<UpdateElementoConFoto>(_onUpdateElementoConFoto);
  }
  Future<void> _onLoadElementos(
    LoadElementos event,
    Emitter <ElementoState> emit,
  ) async{
    emit(ElementoLoading());
    try {
      final elementos = await repository.getAll();
      emit(ElementoLoaded(elementos));
    } catch (e) {
      emit(ElementoError(e.toString()));
    }
  }
  Future<void> _onAddElemento(
    AddElemento event,
    Emitter<ElementoState> emit,
  )async{
    try {
      await repository.addElemento(event.elemento);
      emit (const ElementoSucces('elemento agregado correctamente'));
      add(LoadElementos());
    } catch (e) {
      emit(ElementoError(e.toString()));
    }
  }
Future<void>_onUpdateElemento(
  UpdateElemento event,
  Emitter<ElementoState> emit,
)async{
  try {
    await repository.updateElemento(event.elemento);
    emit(const ElementoSucces('elemento actualizado correctamente'));
    add(LoadElementos());
  } catch (e) {
    emit(ElementoError(e.toString()));
  }
}
Future<void>_onDeleteElemento(
  DeleteElemento event, 
  Emitter<ElementoState> emit,
)async{
  try {
    emit(ElementoLoading());
    //leer el publicId de la imagen/foto para eliminarla de cloudinary
    // final elemento = await repository.getById(event.id);
    await repository.delete(event.id);
    add(LoadElementos());
    emit(const ElementoSucces('elemento eliminado correctamente'));
  } catch (e) {
    emit(ElementoError(e.toString()));
  }
}
/// CRUD CON IMAGEN/FOTO //
 Future<void> _onAddElementoConFoto(
  AddElementoConFoto event,
  Emitter<ElementoState> emit,
 ) async{
  try {
    emit(ElementoLoading());
    ElementoModel elementoAdicionar = event.elemento;
    if(event.imagePath != null && event.imagePath!.isNotEmpty){
      final file= File(event.imagePath!);
      final upload = await cloudinary.uploadImageFile(
        file,
        folder:'elementos',
        );
        elementoAdicionar = elementoAdicionar.copywith(
          foto: upload.url,
          publicId: upload.publicId,
        );
    }
    await repository.addElemento(elementoAdicionar);
    add(LoadElementos());
    emit (const ElementoSucces('elemento creado correctamente'));
  } catch (e) {
    emit(ElementoError(e.toString()));
  }
 }
 //Modificar elemento con foto
 Future <void> _onUpdateElementoConFoto(
  UpdateElementoConFoto event,
  Emitter<ElementoState> emit,
 )async{
  try {
    emit(ElementoLoading());
    final oldPublicId = event.elemento.publicId;
    final oldFotoUrl = event.elemento.foto;
    String? finalFotoUrl;
    String? finalPublicId;
    if(event.removeFoto){
      //quitar la foto
      finalFotoUrl = null;
      finalPublicId = null;
    if(oldPublicId != null && oldPublicId.isNotEmpty){
      try {
        await cloudinary.deleteImage(publicId: oldPublicId);
      } catch (e) {
        emit(ElementoError(e.toString()));
      }
    }
    }
    else if(event.imagePath != null && event.imagePath!.isNotEmpty){
      // caso 2: reemplazar la imagen por una nueva
      final file = File(event.imagePath!);
      final upload = await cloudinary.uploadImageFile(file, folder:'elementos',
      );
      finalFotoUrl = upload.url;
      finalPublicId = upload.publicId;
      //eliminar foto anterior
      if(oldPublicId != null && oldPublicId.isNotEmpty){
        try {
          await cloudinary.deleteImage(publicId: oldPublicId);
        } catch (e) {
          emit(ElementoError(e.toString()));
        }
      }
    }
    else{
        //caso 3: conservar la foto/imagen anterior en caso de que no haya cambios
        finalFotoUrl = oldFotoUrl;
        finalPublicId = oldPublicId;
      }
      // actualizar el modelo
      final elementoActualizado = event.elemento.copywith(
        foto: finalFotoUrl,
        publicId: finalPublicId,
      );
      await repository.updateElemento(elementoActualizado);
      // final elementos = await repository.getAll();
      // emit(ElementoLoaded(elementos));
      add(LoadElementos());
      emit(const ElementoSucces('Elemento actualizado correctamente'));
  } catch (e, st) {
    debugPrint('[bloc] UpdateElementoConFoto error: $e \n$st');
  }
 }
}