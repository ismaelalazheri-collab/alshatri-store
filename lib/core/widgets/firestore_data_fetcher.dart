import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ui_firestore/firebase_ui_firestore.dart';
import 'package:flutter/material.dart';
import 'package:building_materials/core/extensions/iterable_extension.dart';

class FirestoreDataFetcher<T> extends StatelessWidget {
  final Query<T> query;
  final int pageSize;
  final Widget Function(BuildContext context, String error) errorWidget;
  final Widget loadingWidget;
  final Widget emptyWidget;

  final Widget Function(BuildContext context, FirestoreQueryBuilderSnapshot<T> snapshot)
      successWidget;

  const FirestoreDataFetcher({
    super.key,
    required this.query,
    required this.pageSize,
    required this.errorWidget,
    required this.emptyWidget,
    required this.loadingWidget,
    required this.successWidget,
  });

  @override
  Widget build(BuildContext context) {
    return FirestoreQueryBuilder<T>(
      pageSize: pageSize,
      query: query,
      builder: (context, snapshot, _) {
        if (snapshot.isFetching) {
          return loadingWidget;
        }

        if (snapshot.hasError) {
          return errorWidget(context, snapshot.error.toString());
        }

        if (snapshot.docs.isEmptyOrNull) {
          return emptyWidget; // Return emptyWidget when no data is found
        }

        return successWidget(context, snapshot);
      },
    );
  }
}
