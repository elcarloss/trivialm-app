import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trivialm_app/core/constants/app_constants.dart';
import 'package:trivialm_app/data/repositories/records_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late RecordsRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    repo = RecordsRepository(prefs);
  });

  test('registra el primer score y devuelve newRecord=true', () async {
    final ok = await repo.register(
      mode: AppConstants.modeNormal,
      score: 500,
    );
    expect(ok, isTrue);
    final list = repo.all();
    expect(list.length, 1);
    expect(list.first.bestScore, 500);
  });

  test('no actualiza si el nuevo score es menor', () async {
    await repo.register(mode: AppConstants.modeNormal, score: 500);
    final ok = await repo.register(
      mode: AppConstants.modeNormal,
      score: 100,
    );
    expect(ok, isFalse);
    final best = repo.bestForMode(AppConstants.modeNormal);
    expect(best?.bestScore, 500);
  });

  test('actualiza si el nuevo score es mayor', () async {
    await repo.register(mode: AppConstants.modeNormal, score: 500);
    final ok = await repo.register(
      mode: AppConstants.modeNormal,
      score: 800,
    );
    expect(ok, isTrue);
    final best = repo.bestForMode(AppConstants.modeNormal);
    expect(best?.bestScore, 800);
  });

  test('separa records por modo', () async {
    await repo.register(mode: AppConstants.modeNormal, score: 200);
    await repo.register(mode: AppConstants.modeTimed, score: 400);
    expect(
      repo.bestForMode(AppConstants.modeNormal)?.bestScore,
      200,
    );
    expect(
      repo.bestForMode(AppConstants.modeTimed)?.bestScore,
      400,
    );
    expect(repo.all().length, 2);
  });
}