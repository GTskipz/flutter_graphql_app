import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

import 'comment_create_page.dart';

class UserDetailPage extends StatelessWidget {
  final int userId;

  UserDetailPage({required this.userId, super.key});

  /// QUERY PARA OBTENER USUARIO + COMENTARIOS
  final String getUserQuery = r'''
    query GetUser($id: ID!) {
      user(id: $id) {
        id
        nombre
        apellido
        username
        email
      }

      commentsByUser(userId: $id) {
        id
        content
        fechaCreacion
      }
    }
  ''';

  /// MUTACIÓN PARA ELIMINAR COMENTARIO
  final String deleteCommentMutation = r'''
    mutation DeleteComment($id: ID!) {
      removeComment(id: $id)
    }
  ''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Detalle del Usuario")),

      body: Query(
        options: QueryOptions(
          document: gql(getUserQuery),
          variables: {"id": userId.toString()},
          fetchPolicy: FetchPolicy.networkOnly,
        ),

        builder: (result, {refetch, fetchMore}) {
          if (result.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (result.hasException) {
            return Center(
              child: Text(
                "Error: ${result.exception.toString()}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          final user = result.data?['user'];
          final comments = result.data?['commentsByUser'] ?? [];

          if (user == null) {
            return const Center(child: Text("Usuario no encontrado."));
          }

          return Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// ⭐ Datos del usuario
                  Text(
                    "${user['nombre']} ${user['apellido']}",
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text("Usuario: ${user['username']}"),
                  Text("Email: ${user['email']}"),

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 10),

                  /// ⭐ Encabezado de comentarios + botón refresh
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Comentarios",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      IconButton(
                        onPressed: () => refetch!(),
                        icon: const Icon(Icons.refresh),
                        tooltip: "Recargar",
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  /// ⭐ Lista de comentarios
                  Expanded(
                    child: comments.isEmpty
                        ? const Center(
                            child: Text(
                              "Este usuario no tiene comentarios.",
                              style: TextStyle(fontSize: 16),
                            ),
                          )
                        : ListView.separated(
                            itemCount: comments.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final c = comments[index];

                              return Mutation(
                                options: MutationOptions(
                                  document: gql(deleteCommentMutation),
                                ),
                                builder: (runMutation, deleteResult) {
                                  return Card(
                                    elevation: 2,
                                    child: ListTile(
                                      title: Text(
                                        c['content'],
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                      subtitle:
                                          Text("Fecha: ${c['fechaCreacion']}"),

                                      /// ⭐ Botón eliminar
                                      trailing: IconButton(
                                        icon: const Icon(Icons.delete,
                                            color: Colors.red),
                                        tooltip: "Eliminar comentario",
                                        onPressed: () async {
                                          final confirm =
                                              await showDialog<bool>(
                                            context: context,
                                            builder: (ctx) => AlertDialog(
                                              title: const Text(
                                                  "Eliminar comentario"),
                                              content: const Text(
                                                  "¿Desea eliminar este comentario?"),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                          ctx, false),
                                                  child:
                                                      const Text("Cancelar"),
                                                ),
                                                FilledButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                          ctx, true),
                                                  child:
                                                      const Text("Eliminar"),
                                                ),
                                              ],
                                            ),
                                          );

                                          if (confirm == true) {
                                            runMutation({
                                              "id": c['id'].toString(),
                                            });

                                            await Future.delayed(
                                                const Duration(
                                                    milliseconds: 300));

                                            if (refetch != null) refetch!();
                                          }
                                        },
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),

            /// ⭐ FAB: Agregar comentario
            floatingActionButton: FloatingActionButton.extended(
              icon: const Icon(Icons.add_comment),
              label: const Text("Agregar"),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CommentCreatePage(userId: userId),
                  ),
                );

                if (refetch != null) {
                  refetch!();
                }
              },
            ),
          );
        },
      ),
    );
  }
}
