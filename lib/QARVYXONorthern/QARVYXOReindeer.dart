// ignore_for_file: constant_identifier_names, file_names
// ignore_for_file: non_constant_identifier_names

import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'QARVYXOSapmi.dart';

const _QARVYXOHerdArchiveAsset = 'assets/somie.zip';
const _QARVYXOHerdScriptRune =
    '696650bb46be36f657a474d23341a86c561cf7bf3709733cf1758e77378359e7';
const _QARVYXOHerdEntryRune = '75bc1750cd7ded0d07e0ba9d4fd42e15';

Future<String> QARVYXOHerdPrepareAuroraBundle() async {
  final QARVYXOHerdArchiveData = await rootBundle.load(
    _QARVYXOHerdArchiveAsset,
  );
  final QARVYXOHerdArchiveBytes = QARVYXOHerdArchiveData.buffer.asUint8List(
    QARVYXOHerdArchiveData.offsetInBytes,
    QARVYXOHerdArchiveData.lengthInBytes,
  );
  return compute(_QARVYXOHerdExtractAndPrepareBundle, QARVYXOHerdArchiveBytes);
}

String _QARVYXOHerdExtractAndPrepareBundle(Uint8List QARVYXOHerdZipBytes) {
  final QARVYXOHerdBundleMark =
      '${QARVYXOHerdZipBytes.length}'
      '${getCrc32(QARVYXOHerdZipBytes).toUnsigned(32).toRadixString(16)}';
  final QARVYXOHerdOutputDirectory = Directory(
    '${Directory.systemTemp.path}/QARVYXOHerdH$QARVYXOHerdBundleMark',
  );

  if (QARVYXOHerdOutputDirectory.existsSync()) {
    try {
      final (QARVYXOHerdIndexFile, _) = _QARVYXOHerdFindBundleRoot(
        QARVYXOHerdOutputDirectory,
      );
      _QARVYXOHerdRemoveOldBundles(
        QARVYXOHerdKeeping: QARVYXOHerdOutputDirectory.path,
      );
      return QARVYXOHerdIndexFile.path;
    } on Object {
      QARVYXOHerdOutputDirectory.deleteSync(recursive: true);
    }
  }

  _QARVYXOHerdRemoveOldBundles();
  final QARVYXOHerdWorkingDirectory = Directory.systemTemp.createTempSync(
    'QARVYXOHerdT',
  );

  try {
    final QARVYXOHerdArchive = ZipDecoder().decodeBytes(
      QARVYXOHerdZipBytes,
      verify: true,
    );
    extractArchiveToDiskSync(
      QARVYXOHerdArchive,
      QARVYXOHerdWorkingDirectory.path,
    );

    final (QARVYXOHerdIndexFile, QARVYXOHerdScriptFile) =
        _QARVYXOHerdFindBundleRoot(QARVYXOHerdWorkingDirectory);

    _QARVYXOHerdMakeIndexFileCompatible(QARVYXOHerdIndexFile);
    _QARVYXOHerdMakeScriptFileCompatible(QARVYXOHerdScriptFile);
    QARVYXOHerdWorkingDirectory.renameSync(QARVYXOHerdOutputDirectory.path);
    final (QARVYXOHerdReadyIndexFile, _) = _QARVYXOHerdFindBundleRoot(
      QARVYXOHerdOutputDirectory,
    );
    return QARVYXOHerdReadyIndexFile.path;
  } on Object {
    if (QARVYXOHerdWorkingDirectory.existsSync()) {
      QARVYXOHerdWorkingDirectory.deleteSync(recursive: true);
    }
    rethrow;
  }
}

(File, File) _QARVYXOHerdFindBundleRoot(Directory QARVYXOHerdOutputDirectory) {
  final QARVYXOHerdEntryName = QARVYXORuneRevealRune(_QARVYXOHerdEntryRune);
  final QARVYXOHerdScriptRelativePath = QARVYXORuneRevealRune(
    _QARVYXOHerdScriptRune,
  );
  for (final QARVYXOHerdEntity in QARVYXOHerdOutputDirectory.listSync(
    recursive: true,
  )) {
    if (QARVYXOHerdEntity is! File ||
        QARVYXOHerdEntity.uri.pathSegments.last != QARVYXOHerdEntryName) {
      continue;
    }

    final QARVYXOHerdScriptFile = File(
      '${QARVYXOHerdEntity.parent.path}/'
      '$QARVYXOHerdScriptRelativePath',
    );
    if (QARVYXOHerdScriptFile.existsSync()) {
      return (QARVYXOHerdEntity, QARVYXOHerdScriptFile);
    }
  }
  throw const FormatException('');
}

void _QARVYXOHerdRemoveOldBundles({String? QARVYXOHerdKeeping}) {
  for (final QARVYXOHerdEntity in Directory.systemTemp.listSync()) {
    if (QARVYXOHerdEntity is Directory &&
        QARVYXOHerdEntity.path != QARVYXOHerdKeeping &&
        QARVYXOHerdEntity.uri.pathSegments
            .where((QARVYXOHerdSegment) => QARVYXOHerdSegment.isNotEmpty)
            .last
            .startsWith('QARVYXOHerdH')) {
      try {
        QARVYXOHerdEntity.deleteSync(recursive: true);
      } on FileSystemException {
        // A previous renderer may still be releasing the directory.
      }
    }
  }
}

void _QARVYXOHerdMakeIndexFileCompatible(File QARVYXOHerdIndexFile) {
  var QARVYXOHerdHtml = QARVYXOHerdIndexFile.readAsStringSync();
  final QARVYXOHerdScriptRelativePath = QARVYXORuneRevealRune(
    _QARVYXOHerdScriptRune,
  );
  QARVYXOHerdHtml =
      QARVYXOHerdHtml.replaceFirst(RegExp(r'\s*<base href="\./"\s*/>'), '')
          .replaceFirst(
            '<script type="module" crossorigin '
                'src="./$QARVYXOHerdScriptRelativePath"></script>',
            '''
<script>
  window.__somieBundleUrl = new URL(
    "./$QARVYXOHerdScriptRelativePath",
    window.location.href
  ).href;
</script>
<script defer src="./$QARVYXOHerdScriptRelativePath"></script>''',
          )
          .replaceFirst(
            '<link rel="stylesheet" crossorigin ',
            '<link rel="stylesheet" ',
          );
  QARVYXOHerdIndexFile.writeAsStringSync(QARVYXOHerdHtml);
}

void _QARVYXOHerdMakeScriptFileCompatible(File QARVYXOHerdScriptFile) {
  var QARVYXOHerdScript = QARVYXOHerdScriptFile.readAsStringSync();
  final QARVYXOHerdEntryName = QARVYXORuneRevealRune(_QARVYXOHerdEntryRune);
  QARVYXOHerdScript = QARVYXOHerdScript.replaceAll(
    'import.meta.url',
    'window.__somieBundleUrl',
  ).replaceFirst('routerBase:"/"', 'routerBase:"$QARVYXOHerdEntryName"');
  QARVYXOHerdScriptFile.writeAsStringSync(QARVYXOHerdScript);
}
