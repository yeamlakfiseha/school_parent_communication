import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parentlink/core/network/api_exception.dart';

import '../domain/school_repository.dart';
import 'school_data_provider.dart';

/// Returns a loading or retryable error view until the initial records arrive.
Widget? schoolDataUnavailable(
  WidgetRef ref,
  AsyncValue<SchoolData> schoolData,
) {
  if (schoolData.hasValue) return null;
  if (schoolData.hasError) {
    final error = schoolData.error;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            error is ApiException
                ? error.message
                : 'School data could not be loaded.',
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => ref.invalidate(schoolDataProvider),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
  return const Center(child: CircularProgressIndicator());
}
