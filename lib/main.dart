import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:proyecto_guia4/core/cloudinary_service.dart';
import 'package:proyecto_guia4/data/repositories/ambiente_repository.dart';
import 'package:proyecto_guia4/data/repositories/cuentadante_repository.dart';
import 'package:proyecto_guia4/data/repositories/elemento_repository.dart';
import 'package:proyecto_guia4/data/repositories/instructor_repository.dart';
import 'package:proyecto_guia4/logic/bloc/ambiente_bloc.dart/ambiente_bloc.dart';
import 'package:proyecto_guia4/logic/bloc/ambiente_bloc.dart/ambiente_event.dart';
import 'package:proyecto_guia4/logic/bloc/cuentadante_bloc.dart/cuentadante_bloc.dart';
import 'package:proyecto_guia4/logic/bloc/elemento_bloc/elemento_bloc.dart';
import 'package:proyecto_guia4/logic/bloc/elemento_bloc/elemento_event.dart';
import 'package:proyecto_guia4/logic/bloc/instructor_bloc.dart/instructor_bloc.dart';
import 'package:proyecto_guia4/logic/bloc/instructor_bloc.dart/instructor_event.dart';
import 'package:proyecto_guia4/presentation/screen/home_screen_drawer.dart';

// import 'package:proyecto_guia_4/logic/bloc/cuentadante_bloc/cuentadante_event.dart';
// import 'package:proyecto_guia_4/presentation/screen/ambiente_screen.dart';
// import 'package:proyecto_guia_4/presentation/screen/cuentadante_screen.dart';
// import 'package:proyecto_guia_4/presentation/screen/elemento_screen.dart';
import 'firebase_options.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(MainApp());
}

class MainApp extends StatelessWidget {
  MainApp({super.key});
  final AmbienteRepository ambienteRepository = AmbienteRepository();
  final InstructorRepository instructorRepository = InstructorRepository();
  final ElementoRepository elementoRepository = ElementoRepository();
  final CuentadanteRepository cuentadanteRepository = CuentadanteRepository(
    FirebaseFirestore.instance,
  );

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => AmbienteRepository()),
        RepositoryProvider(create: (_) => InstructorRepository()),
        RepositoryProvider(create: (_) => ElementoRepository()),
        RepositoryProvider(
          create: (_) => CuentadanteRepository(FirebaseFirestore.instance),
        ),
        RepositoryProvider(
          create: (_) => CloudinaryService(
            cloudName: 'dyewq4iet',
            uploadPreset: 'sena_ambiente',
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                AmbienteBloc(context.read<AmbienteRepository>())
                  ..add(LoadAmbientes()),
          ),
          BlocProvider(
            create: (context) =>
                InstructorBloc(context.read<InstructorRepository>())
                  ..add(LoadInstructores()),
          ),
          BlocProvider(
            create: (context) => ElementoBloc(
              context.read<ElementoRepository>(),
              context.read<CloudinaryService>(),
            )..add(LoadElementos()),
          ),
          BlocProvider(
            create: (context) =>
                CuentadanteBloc(context.read<CuentadanteRepository>()),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Gestión de Ambientes del SENA',
          theme: ThemeData(primarySwatch: Colors.pink),
          home: const HomeScreenDrawer(),
        ),
      ),
    );
  }
}