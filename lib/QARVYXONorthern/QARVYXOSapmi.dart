// ignore_for_file: constant_identifier_names, file_names
// ignore_for_file: non_constant_identifier_names

import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

const _QARVYXORuneKey = '9cvgr018ylny4fga';
const _QARVYXORuneWind = 'iy7bi9u0x99ovrji';

String QARVYXORuneRevealRune(String QARVYXORuneCipherText) {
  final QARVYXORuneBytes = Uint8List.fromList(
    List<int>.generate(
      QARVYXORuneCipherText.length ~/ 2,
      (QARVYXORuneIndex) => int.parse(
        QARVYXORuneCipherText.substring(
          QARVYXORuneIndex * 2,
          QARVYXORuneIndex * 2 + 2,
        ),
        radix: 16,
      ),
    ),
  );
  final QARVYXORuneCipher =
      PaddedBlockCipherImpl(PKCS7Padding(), CBCBlockCipher(AESEngine()))..init(
        false,
        PaddedBlockCipherParameters<ParametersWithIV<KeyParameter>, Null>(
          ParametersWithIV<KeyParameter>(
            KeyParameter(Uint8List.fromList(utf8.encode(_QARVYXORuneKey))),
            Uint8List.fromList(utf8.encode(_QARVYXORuneWind)),
          ),
          null,
        ),
      );
  return utf8.decode(QARVYXORuneCipher.process(QARVYXORuneBytes));
}
