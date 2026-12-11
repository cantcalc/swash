// Signs Swash update archives with Ed25519.
//
//   swift scripts/update-key.swift generate
//       Creates the private key (once) and prints the public key that the
//       browser embeds. Keep the private key secret and backed up: without it,
//       installed copies of Swash cannot accept new releases.
//   swift scripts/update-key.swift public
//       Prints the public key for the existing private key.
//   swift scripts/update-key.swift sign <archive.zip>
//       Prints the base64 signature of the archive's SHA-256 digest.
//
// The key lives in $SWASH_UPDATE_KEY, or ~/.config/swash/update-signing-key.

import CryptoKit
import Foundation

func fail(_ message: String) -> Never {
  FileHandle.standardError.write((message + "\n").data(using: .utf8)!)
  exit(1)
}

let keyPath = ProcessInfo.processInfo.environment["SWASH_UPDATE_KEY"]
  ?? NSHomeDirectory() + "/.config/swash/update-signing-key"

func loadKey() -> Curve25519.Signing.PrivateKey {
  guard let text = try? String(contentsOfFile: keyPath, encoding: .utf8),
        let raw = Data(base64Encoded: text.trimmingCharacters(in: .whitespacesAndNewlines)),
        let key = try? Curve25519.Signing.PrivateKey(rawRepresentation: raw)
  else { fail("No update signing key at \(keyPath). Run: swift scripts/update-key.swift generate") }
  return key
}

let args = CommandLine.arguments.dropFirst()
switch args.first {
case "generate":
  if FileManager.default.fileExists(atPath: keyPath) {
    fail("A key already exists at \(keyPath); refusing to replace it.")
  }
  let key = Curve25519.Signing.PrivateKey()
  let dir = (keyPath as NSString).deletingLastPathComponent
  try FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true,
                                          attributes: [.posixPermissions: 0o700])
  FileManager.default.createFile(atPath: keyPath,
                                 contents: key.rawRepresentation.base64EncodedData(),
                                 attributes: [.posixPermissions: 0o600])
  print(key.publicKey.rawRepresentation.base64EncodedString())
case "public":
  print(loadKey().publicKey.rawRepresentation.base64EncodedString())
case "sign":
  guard args.count == 2 else { fail("usage: update-key.swift sign <archive.zip>") }
  let url = URL(fileURLWithPath: args[args.startIndex + 1])
  guard let handle = try? FileHandle(forReadingFrom: url) else { fail("Cannot read \(url.path)") }
  var hasher = SHA256()
  while let chunk = try handle.read(upToCount: 1 << 20), !chunk.isEmpty {
    hasher.update(data: chunk)
  }
  let digest = Data(hasher.finalize())
  print(try loadKey().signature(for: digest).base64EncodedString())
default:
  fail("usage: update-key.swift generate | public | sign <archive.zip>")
}
