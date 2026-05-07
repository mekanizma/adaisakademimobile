import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/job.dart';
import 'mock_data.dart';

class SavedJobIdsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void toggle(String jobId) {
    if (state.contains(jobId)) {
      state = {...state}..remove(jobId);
    } else {
      state = {...state, jobId};
    }
  }

  bool isSaved(String jobId) => state.contains(jobId);
}

final savedJobIdsProvider = NotifierProvider<SavedJobIdsNotifier, Set<String>>(
  SavedJobIdsNotifier.new,
);

final savedJobsProvider = Provider<List<Job>>((ref) {
  final ids = ref.watch(savedJobIdsProvider);
  final jobs = ref.watch(jobsProvider);
  if (ids.isEmpty || jobs.isEmpty) return const <Job>[];
  return jobs.where((j) => ids.contains(j.id)).toList();
});
