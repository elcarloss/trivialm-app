import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:trivialm_app/core/constants/app_constants.dart';
import 'package:trivialm_app/data/datasources/quiz_local_datasource.dart';

/// AssetBundle de pruebas que lee los JSONs directamente del sistema de
/// archivos del test runner, sin pasar por el empaquetado de Flutter.
class _FsAssetBundle extends CachingAssetBundle {
  _FsAssetBundle(this._root);

  final String _root;

  @override
  Future<ByteData> load(String key) async {
    final path = key.startsWith('assets/') ? key : '$_root/$key';
    final bytes = await File(path).readAsBytes();
    return ByteData.view(Uint8List.fromList(bytes).buffer);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final path = key.startsWith('assets/') ? key : '$_root/$key';
    return File(path).readAsString();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('carga 7 lotes con preguntas desde los assets en disco', () async {
    final ds = QuizLocalDatasource(
      bundle: _FsAssetBundle('assets/quizlm'),
    );
    final batches = await ds.loadAllBatches();

    expect(batches.length, AppConstants.localQuestionAssets.length);
    expect(batches.length, 7);
    var totalQuestions = 0;
    for (final batch in batches) {
      expect(batch, isNotEmpty);
      for (final q in batch) {
        expect(q.text, isNotEmpty);
        expect(q.options.length, 4);
        expect(q.correctIndex, inInclusiveRange(0, 3));
      }
      totalQuestions += batch.length;
    }
    expect(totalQuestions, 70);
  });
}