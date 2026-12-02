import CoreGraphics
import Foundation
import Vision

enum Analysis {
    static func recognizeLines(_ image: CGImage) -> [String] {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = false
        try? VNImageRequestHandler(cgImage: image, options: [:]).perform([request])
        let observations = (request.results ?? []).sorted { $0.boundingBox.midY > $1.boundingBox.midY }
        return observations
            .compactMap { $0.topCandidates(1).first?.string.trimmingCharacters(in: .whitespaces) }
            .filter { $0.count > 2 }
    }

    /// What the screen says, as plain text: the last lines it shows, plus a short verdict.
    static func summarize(_ lines: [String], mode: TriggerMode, phrase: String = "") -> String {
        let text = lines.joined(separator: " ").lowercased()
        let failWords = ["error", "failed", "failure", "exception", "fatal", "traceback", "could not", "cannot"]
        let okWords = ["success", "succeeded", "completed", "complete", "done", "passed", "finished", "all tests"]

        var verdict = ""
        if failWords.contains(where: { text.contains($0) }) {
            verdict = "Possible error."
        } else if okWords.contains(where: { text.contains($0) }) {
            verdict = "Looks successful."
        }

        var tail = lines.suffix(2).joined(separator: " / ")
        if tail.count > 140 { tail = String(tail.prefix(140)) + "..." }

        if mode == .text, !phrase.isEmpty, tail.isEmpty { tail = "Found \"\(phrase)\"." }
        if tail.isEmpty {
            switch mode {
            case .stops: tail = "The region stopped changing."
            case .starts: tail = "Something started changing."
            case .every: tail = "The screen changed."
            case .text: tail = "Found the text."
            }
        }
        return [tail, verdict].filter { !$0.isEmpty }.joined(separator: " ")
    }
}
