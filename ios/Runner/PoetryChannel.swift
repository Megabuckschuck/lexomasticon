import Flutter
import Foundation
import UIKit

#if canImport(FoundationModels)
  import FoundationModels
#endif

/// Poetry Corner's bridge to the on-device Apple model (Foundation Models).
/// The app still runs on iOS 17: everything here is behind
/// `canImport` + `#available(iOS 26.0, *)` and the framework is weak-linked.
///
/// Methods on `lexomasticon/poetry`:
/// - `availability` → available | deviceNotEligible |
///   appleIntelligenceNotEnabled | modelNotReady | unsupported
/// - `details` → one line for support: Apple's raw status, iPadOS version,
///   and whether the iPad's language is one the model supports
/// - `respond` {instructions, prompt} → text, or a FlutterError with code
///   guardrail | tooLong | failed
enum PoetryChannel {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "lexomasticon/poetry", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "availability":
        result(availability())
      case "details":
        result(details())
      case "respond":
        guard let args = call.arguments as? [String: Any],
          let instructions = args["instructions"] as? String,
          let prompt = args["prompt"] as? String
        else {
          result(FlutterError(code: "failed", message: "bad arguments", details: nil))
          return
        }
        respond(instructions: instructions, prompt: prompt, result: result)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  static func availability() -> String {
    #if canImport(FoundationModels)
      if #available(iOS 26.0, *) {
        switch SystemLanguageModel.default.availability {
        case .available:
          return "available"
        case .unavailable(.deviceNotEligible):
          return "deviceNotEligible"
        case .unavailable(.appleIntelligenceNotEnabled):
          return "appleIntelligenceNotEnabled"
        case .unavailable(.modelNotReady):
          return "modelNotReady"
        case .unavailable:
          return "unsupported"
        }
      }
    #endif
    return "unsupported"
  }

  static func details() -> String {
    let os = "iPadOS \(UIDevice.current.systemVersion)"
    let locale = Locale.current.identifier
    #if canImport(FoundationModels)
      if #available(iOS 26.0, *) {
        let model = SystemLanguageModel.default
        let raw = String(describing: model.availability)
          .replacingOccurrences(of: "FoundationModels.SystemLanguageModel.Availability.", with: "")
          .replacingOccurrences(of: "UnavailableReason.", with: "")
        let language = model.supportsLocale(Locale.current) ? "supported" : "not supported"
        return "Apple status: \(raw) · \(os) · \(locale) \(language)"
      }
    #endif
    return "Apple status: no Foundation Models · \(os) · \(locale)"
  }

  #if canImport(FoundationModels)
    /// iPadOS 27 reports `LanguageModelError`; iPadOS 26 the older
    /// `LanguageModelSession.GenerationError`. Both map to the same codes so
    /// the app's "too long" retry works on either.
    @available(iOS 26.0, *)
    static func errorCode(_ error: Error) -> String {
      if #available(iOS 27.0, *), let e = error as? LanguageModelError {
        switch e {
        case .contextSizeExceeded: return "tooLong"
        case .guardrailViolation: return "guardrail"
        default: return "failed"
        }
      }
      if let e = error as? LanguageModelSession.GenerationError {
        switch e {
        case .exceededContextWindowSize: return "tooLong"
        case .guardrailViolation: return "guardrail"
        default: return "failed"
        }
      }
      return "failed"
    }
  #endif

  static func respond(instructions: String, prompt: String, result: @escaping FlutterResult) {
    #if canImport(FoundationModels)
      if #available(iOS 26.0, *) {
        Task {
          // A fresh session per request: nothing carries over between poems.
          let session = LanguageModelSession(instructions: instructions)
          do {
            let response = try await session.respond(to: prompt)
            let text = response.content
            await MainActor.run { result(text) }
          } catch {
            let code = errorCode(error)
            await MainActor.run {
              result(FlutterError(code: code, message: "\(error)", details: nil))
            }
          }
        }
        return
      }
    #endif
    result(FlutterError(code: "failed", message: "unsupported", details: nil))
  }
}
