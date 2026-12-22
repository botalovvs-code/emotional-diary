import '../../../../helpers/in_memory_mood_repository.dart';
import '../../../../helpers/mood_repository_contract.dart';

void main() {
  runMoodRepositoryContractTests(
    name: 'InMemoryMoodRepository (unit-test fake)',
    createHarness: () async {
      final repository = InMemoryMoodRepository();
      return MoodRepositoryHarness(
        repository: repository,
        dispose: () async {},
      );
    },
  );
}
