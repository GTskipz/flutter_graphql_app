import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

class UserCreatePage extends StatefulWidget {
  const UserCreatePage({super.key});

  @override
  State<UserCreatePage> createState() => _UserCreatePageState();
}

class _UserCreatePageState extends State<UserCreatePage> {
  // Controladores de los campos
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController apellidoController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  // Clave del formulario
  final _formKey = GlobalKey<FormState>();

  // --- MUTACIÓN REAL DEL BACKEND ---
  final String createUserMutation = r'''
    mutation CreateUser(
      $nombre: String!,
      $apellido: String!,
      $username: String!,
      $email: String!
    ) {
      createUser(input: {
        nombre: $nombre,
        apellido: $apellido,
        username: $username,
        email: $email
      }) {
        id
        nombre
        apellido
        username
        email
        fechaCreacion
      }
    }
  ''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Agregar Usuario")),

      body: Padding(
        padding: const EdgeInsets.all(16.0),

        child: Mutation(
          options: MutationOptions(
            document: gql(createUserMutation),
            onCompleted: (data) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Usuario creado correctamente")),
              );

              // Regresar a la lista
              Navigator.pop(context, true); // ← indica que debe refrescar
            },
          ),

          builder: (runMutation, result) {
            return Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Nuevo Usuario",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 20),

                  // Campo Nombre
                  TextFormField(
                    controller: nombreController,
                    decoration: const InputDecoration(
                      labelText: "Nombre",
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? "Ingrese el nombre" : null,
                  ),

                  const SizedBox(height: 16),

                  // Campo Apellido
                  TextFormField(
                    controller: apellidoController,
                    decoration: const InputDecoration(
                      labelText: "Apellido",
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? "Ingrese el apellido" : null,
                  ),

                  const SizedBox(height: 16),

                  // Campo Username
                  TextFormField(
                    controller: usernameController,
                    decoration: const InputDecoration(
                      labelText: "Username",
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? "Ingrese el username" : null,
                  ),

                  const SizedBox(height: 16),

                  // Campo Email
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: "Email",
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return "Ingrese el email";
                      if (!v.contains("@")) return "Email inválido";
                      return null;
                    },
                  ),

                  const SizedBox(height: 24),

                  // Botón Guardar
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          runMutation({
                            "nombre": nombreController.text,
                            "apellido": apellidoController.text,
                            "username": usernameController.text,
                            "email": emailController.text,
                          });
                        }
                      },
                      child: const Text("Guardar"),
                    ),
                  ),

                  // Mostrar errores de GraphQL si ocurren
                  if (result?.hasException == true)
                    Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: Text(
                        result!.exception.toString(),
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
