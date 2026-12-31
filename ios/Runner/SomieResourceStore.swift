import Compression
import CryptoKit
import Foundation

/// Decoded SDK resources retained in memory for the lifetime of the app.
final class SomieResourceStore {
  struct Contents {
    let somie0: String
    let somie1: String
    let somie2: String
  }

  static let shared = SomieResourceStore()
  private(set) var contents: Contents?

  private init() {}

  func prepare(bundle: Bundle = .main) throws {
    let somie0 = try decode("somie0", kind: 0, bundle: bundle)
    let somie1 = try decode("somie1", kind: 1, bundle: bundle)
    let somie2 = try decode("somie2", kind: 2, bundle: bundle)
    contents = Contents(somie0: somie0, somie1: somie1, somie2: somie2)
  }

  private func decode(_ name: String, kind: UInt8, bundle: Bundle) throws -> String {
    guard let url = bundle.url(forResource: name, withExtension: nil) else {
      throw ResourceError.missingResource(name)
    }
    let data = try Data(contentsOf: url)
    guard data.count > 69,
      data.prefix(4) == Data("SME1".utf8),
      data[4] == kind
    else {
      throw ResourceError.invalidResource(name)
    }

    let header = data.subdata(in: 0..<9)
    let key = SymmetricKey(data: data.subdata(in: 9..<41))
    let nonce = try AES.GCM.Nonce(data: data.subdata(in: 41..<53))
    let sealedBox = try AES.GCM.SealedBox(
      nonce: nonce,
      ciphertext: data.subdata(in: 69..<data.count),
      tag: data.subdata(in: 53..<69)
    )
    let compressed = try AES.GCM.open(sealedBox, using: key, authenticating: header)
    let originalLength = (0..<4).reduce(UInt32(0)) {
      $0 | (UInt32(header[5 + $1]) << ($1 * 8))
    }
    guard originalLength > 0, !compressed.isEmpty else {
      throw ResourceError.invalidResource(name)
    }

    let outputLength = Int(originalLength)
    var plaintext = Data(count: outputLength)
    let decodedLength = plaintext.withUnsafeMutableBytes { output in
      compressed.withUnsafeBytes { input in
        compression_decode_buffer(
          output.bindMemory(to: UInt8.self).baseAddress!, outputLength,
          input.bindMemory(to: UInt8.self).baseAddress!, compressed.count,
          nil, COMPRESSION_ZLIB
        )
      }
    }
    guard decodedLength == outputLength,
      let content = String(data: plaintext, encoding: .utf8)
    else {
      throw ResourceError.invalidResource(name)
    }
    return content
  }

  private enum ResourceError: LocalizedError {
    case missingResource(String)
    case invalidResource(String)

    var errorDescription: String? {
      switch self {
      case .missingResource(let name):
        return "Missing bundled resource: \(name)."
      case .invalidResource(let name):
        return "Invalid bundled resource: \(name)."
      }
    }
  }
}
