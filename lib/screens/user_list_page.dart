import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

import 'user_detail_page.dart';
import 'user_create_page.dart';

// Consulta GraphQL para obtener todos los usuarios
const String getUsersQuery = r'''
  query {
    users {
      id
      nombre
      apellido
      email
    }
  }
''';

// 💥 Mutación para eliminar usuario
const String deleteUserMutation = r'''
  mutation DeleteUser($id: ID!) {
    removeUser(id: $id)
  }
''';

class UserListPage extends StatelessWidget {
  const UserListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Query(
      options: QueryOptions(document: gql(getUsersQuery)),
      builder: (result, {fetchMore, refetch}) {
        if (result.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (result.hasException) {
          return Scaffold(
            appBar: AppBar(title: const Text("Usuarios")),
            body: Center(child: Text("Error: ${result.exception}")),
          );
        }

        final users = result.data?['users'] ?? [];

        return Scaffold(
          appBar: AppBar(title: const Text("Usuarios")),

          body: users.isEmpty
              ? const Center(child: Text("No hay usuarios registrados."))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: users.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final user = users[index];

                    return Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => UserDetailPage(
                                userId: int.parse(user['id'].toString()),
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              // FOTO / AVATAR
                              CircleAvatar(
                                radius: 26,
                                backgroundColor: Colors.indigo.shade100,
                                child: Text(
                                  user['nombre'][0].toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 24,
                                    color: Colors.indigo.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 16),

                              // INFORMACIÓN DEL USUARIO
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "${user['nombre']} ${user['apellido']}",
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      user['email'],
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // BOTONES (Editar, Borrar)
                              Row(
                                children: [
                                  // Ver detalles
                                  IconButton(
                                    icon: const Icon(Icons.chevron_right),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => UserDetailPage(
                                            userId: user['id'],
                                          ),
                                        ),
                                      );
                                    },
                                  ),

                                  // Eliminar usuario
                                  Mutation(
                                    options: MutationOptions(
                                      document: gql(deleteUserMutation),
                                      onCompleted: (_) => refetch?.call(),
                                    ),
                                    builder: (runMutation, deleteResult) {
                                      return IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                        ),
                                        onPressed: () async {
                                          final confirm = await showDialog(
                                            context: context,
                                            builder: (_) => AlertDialog(
                                              title: const Text(
                                                "Eliminar usuario",
                                              ),
                                              content: Text(
                                                "¿Desea eliminar a ${user['nombre']} ${user['apellido']}?",
                                              ),
                                              actions: [
                                                TextButton(
                                                  child: const Text("Cancelar"),
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                        context,
                                                        false,
                                                      ),
                                                ),
                                                FilledButton(
                                                  child: const Text("Eliminar"),
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                        context,
                                                        true,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          );

                                          if (confirm == true) {
                                            runMutation({"id": user['id']});
                                          }
                                        },
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),

          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              final created = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UserCreatePage()),
              );

              if (created == true) refetch?.call();
            },
            child: const Icon(Icons.person_add),
          ),
        );
      },
    );
  }
}
