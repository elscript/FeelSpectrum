import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/api/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/session/bloc/session_bloc.dart';
import 'app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const FeelSpectrumApp());
}

class FeelSpectrumApp extends StatelessWidget {
  const FeelSpectrumApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiClient = ApiClient();

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: apiClient),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AuthBloc(apiClient)..add(AuthCheckRequested())),
          BlocProvider(create: (_) => SessionBloc(apiClient)),
        ],
        child: MaterialApp(
          title: 'FeelSpectrum',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          home: const AppRouter(),
        ),
      ),
    );
  }
}
