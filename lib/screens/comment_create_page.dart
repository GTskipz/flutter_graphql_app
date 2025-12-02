import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

class CommentCreatePage extends StatefulWidget {
  final int userId;

  const CommentCreatePage({required this.userId, super.key});

  @override
  State<CommentCreatePage> createState() => _CommentCreatePageState();
}

class _CommentCreatePageState extends State<CommentCreatePage> {
  final TextEditingController contentController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  /// ⭐ Mutación GraphQL para crear comentario
  final String createCommentMutation = r'''
    mutation CreateComment($input: CreateCommentInput!) {
      createComment(input: $input) {
        id
        content
        fechaCreacion
      }
    }
  ''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Agregar Comentario")),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Mutation(
          options: MutationOptions(document: gql(createCommentMutation)),

          builder: (runMutation, result) {
            /// ⏳ Loading
            if (result?.isLoading ?? false) {
              return const Center(child: CircularProgressIndicator());
            }

            /// ❌ Error
            if (result?.hasException ?? false) {
              return Center(
                child: Text(
                  "Error: ${result!.exception.toString()}",
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }

            return Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Nuevo Comentario",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 20),

                  /// ⭐ Campo contenido
                  TextFormField(
                    controller: contentController,
                    decoration: const InputDecoration(
                      labelText: "Contenido",
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                    validator: (value) => value == null || value.isEmpty
                        ? "Ingrese un comentario"
                        : null,
                  ),

                  const SizedBox(height: 24),

                  /// ⭐ Botón Guardar
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.save),
                      label: const Text("Guardar"),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          /// Ejecutar mutación
                          runMutation({
                            "input": {
                              "content": contentController.text,
                              "userId": int.parse(widget.userId.toString()),
                            },
                          });

                          /// Espera breve para asegurar ejecución
                          Future.delayed(const Duration(milliseconds: 300), () {
                            Navigator.pop(context, true); // Retorna al detalle
                          });
                        }
                      },
                    ),
                  ),

                  if (result?.data != null) ...[
                    const SizedBox(height: 20),
                    const Text(
                      "Comentario guardado correctamente",
                      style: TextStyle(color: Colors.green),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
