import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

ValueNotifier<GraphQLClient> getGraphQLClient() {
  final HttpLink httpLink = HttpLink(
    'http://localhost:3000/graphql',  // Flutter Web sí usa localhost
  );

  return ValueNotifier(
    GraphQLClient(
      link: httpLink,
      cache: GraphQLCache(),
    ),
  );
}
