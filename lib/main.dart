import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'graphql_config.dart';
import 'screens/user_list_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final ValueNotifier<GraphQLClient> client = getGraphQLClient();

  @override
  Widget build(BuildContext context) {
    return GraphQLProvider(
      client: client,
      child: MaterialApp(
        title: 'Flutter GraphQL Demo',
        debugShowCheckedModeBanner: false,

        // ⭐⭐⭐ Tema Material 3 moderno ⭐⭐⭐
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue, // 💙 Color principal moderno
            brightness: Brightness.light, // ☀️ Tema claro
          ),

          // Mejoras visuales opcionales
          scaffoldBackgroundColor: Colors.grey.shade50,
          cardTheme: CardThemeData(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
        ),

        home: const UserListPage(),
      ),
    );
  }
}
