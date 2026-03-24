import 'package:equatable/equatable.dart';

class InstructorModel extends Equatable {
  final String id;
  final String nombrecompleto;
  final String area;
  final String celular;
  final String cedula;

   const InstructorModel({
    required this.id,
    required this.nombrecompleto,
    required this.area,
    required this.celular,
    required this.cedula,
  });
  factory InstructorModel.fromMap(Map<String, dynamic>map, String id){
    return InstructorModel(
      id: id,
      nombrecompleto: map['nombrecompleto'] ?? '',
      area: map['Area'] ?? '',
      celular: map['Celular'] ?? '',
      cedula: map['Cedula']  ?? '',
      );
  }
  Map<String, dynamic> toMap(){
    return {
      'nombrecompleto':nombrecompleto,
      'Area': area,
      'Celular': celular,
      'Cedula': cedula,
    };
  }
  @override
  List<Object?> get props => [id, nombrecompleto, area, celular,cedula];

}