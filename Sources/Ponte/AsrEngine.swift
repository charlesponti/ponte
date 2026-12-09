import Foundation
import Transcribe

/// Single entry point used by the app and the CLI.
///
/// Parakeet is the only engine today, and it now lives in the shared Transcribe
/// package (the same engine Thames uses for its European pack). This adapter only
/// maps the shared `Transcription` onto Ponte's note-shaped `Transcriber.Result`
/// and keeps the blocking call shape the app's background queues expect.
/// whisper.cpp used to sit beside Parakeet as an alternative engine and was removed
/// (see docs/measurements.md); there is no second engine to pick between any more.
enum AsrEngine {
    /// Route the shared engine's logging through Ponte's `vlog`. Called once from
    /// `main.swift` at launch so engine logs land in Ponte's log file from the
    /// first preload/download, not just the first transcription.
    static func installLogging() {
        TranscriptionEngine.shared.log = { vlog($0) }
    }

    static func transcribe(wav: URL, progress: (@Sendable (String) -> Void)? = nil) throws -> Transcriber.Result {
        try transcribe(wav: wav,
                       parakeetModel: Settings.parakeetModel,
                       language: Settings.language,
                       progress: progress)
    }

    /// Explicit form used by the CLI so flags don't have to mutate app settings.
    static func transcribe(wav: URL,
                           parakeetModel: TranscriptionModel,
                           language: String,
                           progress: (@Sendable (String) -> Void)? = nil) throws -> Transcriber.Result {
        let result = try TranscriptionEngine.shared.transcribeSync(
            wav: wav,
            model: parakeetModel,
            language: TranscriptionEngine.languageHint(language),
            progress: progress
        )
        return Transcriber.Result(
            text: result.text,
            seconds: result.seconds,
            engine: result.engine,
            confidence: result.confidence
        )
    }
}
