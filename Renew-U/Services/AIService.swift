import Foundation

// MARK: - Gemini API response shapes

private struct GeminiGenerateResponse: Codable {
    let candidates: [GeminiCandidate]?
    let error: GeminiErrorPayload?
}

private struct GeminiErrorPayload: Codable {
    let code: Int?
    let message: String?
}

private struct GeminiCandidate: Codable {
    let content: GeminiContent?
}

private struct GeminiContent: Codable {
    let parts: [GeminiPart]?
}

private struct GeminiPart: Codable {
    let text: String?
}

private struct GeminiVersePayload: Codable {
    let verses: [GeminiVerseItem]
}

private struct GeminiVerseItem: Codable {
    let reference: String
    let text: String
}

final class AIService {
    static let shared = AIService()
    private init() {}

    /// Gemini 1.5 Pro — large context window for full NIV text.
    private let modelName = "gemini-1.5-pro"

    enum AIError: Error, LocalizedError {
        case missingApiKey
        case network(Error)
        case badStatus(Int, String)
        case decoding
        case noMessage
        case noBibleText

        var errorDescription: String? {
            switch self {
            case .missingApiKey: return "Missing Gemini API key. Add it in Secrets.swift."
            case .network(let err): return err.localizedDescription
            case .badStatus(let code, let body): return "HTTP \(code): \(body)"
            case .decoding: return "Failed to decode Gemini response"
            case .noMessage: return "No text returned from Gemini"
            case .noBibleText: return "Bible text could not be loaded for AI context"
            }
        }
    }

    // MARK: - Journal: verse-focused guidance + Holy Spirit discernment

    func generateGuidance(from text: String, completion: @escaping (Result<String, Error>) -> Void) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            completion(.failure(AIError.noMessage))
            return
        }

        guard let bible = BibleService.shared.fullBibleText(), !bible.isEmpty else {
            completion(.failure(AIError.noBibleText))
            return
        }

        guard let apiKey = Secrets.geminiKey, !apiKey.isEmpty else {
            completion(.success(Self.fallbackGuidance(for: trimmed)))
            return
        }

        let userPrompt = """
        JOURNAL ENTRY (analyze emotion/need only; do not echo it at length):
        \(trimmed)

        --- BEGIN FULL NIV BIBLE TEXT (quote verbatim only from here) ---
        \(bible)
        --- END FULL NIV BIBLE TEXT ---

        Follow the OUTPUT FORMAT exactly.
        """

        let systemInstruction = """
        You are a Scripture-first assistant. Be brief and Bible-centered; avoid counseling-style conversation.

        OUTPUT FORMAT (use these headings):
        NEED: [one short line — what you discern from the entry]

        VERSES:
        • [Reference] — "[exact verbatim quote from the NIV block above, short line or two]"
        (Repeat 3–5 verses.)

        DISCERNMENT:
        Ask the Holy Spirit to help you discern how these verses apply to your situation.

        Rules: Every quoted verse must appear verbatim in the NIV block. Do not invent verses or wording. No extra commentary beyond DISCERNMENT.
        """

        geminiGenerate(systemInstruction: systemInstruction, userText: userPrompt, apiKey: apiKey) { result in
            switch result {
            case .success(let message):
                completion(.success(message))
            case .failure:
                completion(.success(Self.fallbackGuidance(for: trimmed)))
            }
        }
    }

    // MARK: - Home: references + verbatim text from NIV context

    func findRelevantVerses(for query: String, completion: @escaping (Result<[BibleVerse], Error>) -> Void) {
        let bibleVerses = BibleService.shared.getComfortVerses(for: query)
        if !bibleVerses.isEmpty {
            completion(.success(bibleVerses))
            return
        }

        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            completion(.success([]))
            return
        }

        guard let bible = BibleService.shared.fullBibleText(), !bible.isEmpty else {
            completion(.success(Self.fallbackVerses(for: trimmed)))
            return
        }

        guard let apiKey = Secrets.geminiKey, !apiKey.isEmpty else {
            completion(.success(Self.fallbackVerses(for: trimmed)))
            return
        }

        let userPrompt = """
        USER NEED OR FEELING:
        \(trimmed)

        --- BEGIN FULL NIV BIBLE TEXT (only quote verbatim from here) ---
        \(bible)
        --- END FULL NIV BIBLE TEXT ---

        Return ONLY valid JSON (no markdown fences). Shape:
        {"verses":[{"reference":"Book 1:1","text":"verbatim quote from the NIV block above"}]}
        Include 3 to 5 verses. Each "text" must be copied exactly from the NIV block. No explanations outside JSON.
        """

        let systemInstruction = """
        You select the most relevant NIV verses for the user's need. Output JSON only. No prose.
        """

        geminiGenerate(systemInstruction: systemInstruction, userText: userPrompt, apiKey: apiKey) { result in
            switch result {
            case .success(let raw):
                if let parsed = Self.parseVerseJSON(raw) {
                    let mapped = parsed.map { item in
                        let book = item.reference.split(separator: " ").first.map(String.init) ?? ""
                        return BibleVerse(text: item.text, reference: item.reference, book: book)
                    }
                    if !mapped.isEmpty {
                        completion(.success(mapped))
                        return
                    }
                }
                completion(.success(Self.fallbackVerses(for: trimmed)))
            case .failure:
                completion(.success(Self.fallbackVerses(for: trimmed)))
            }
        }
    }

    // MARK: - Gemini HTTP

    private func geminiGenerate(
        systemInstruction: String,
        userText: String,
        apiKey: String,
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        guard var components = URLComponents(string: "https://generativelanguage.googleapis.com/v1beta/models/\(modelName):generateContent") else {
            completion(.failure(AIError.decoding))
            return
        }
        components.queryItems = [URLQueryItem(name: "key", value: apiKey)]
        guard let url = components.url else {
            completion(.failure(AIError.decoding))
            return
        }

        let body: [String: Any] = [
            "systemInstruction": [
                "parts": [["text": systemInstruction]]
            ],
            "contents": [
                [
                    "role": "user",
                    "parts": [["text": userText]]
                ]
            ],
            "generationConfig": [
                "temperature": 0.35,
                "maxOutputTokens": 8192
            ]
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 300

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])
        } catch {
            completion(.failure(error))
            return
        }

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(AIError.network(error)))
                return
            }
            guard let http = response as? HTTPURLResponse, let data = data else {
                completion(.failure(AIError.noMessage))
                return
            }
            let bodyString = String(data: data, encoding: .utf8) ?? ""
            if !(200...299).contains(http.statusCode) {
                completion(.failure(AIError.badStatus(http.statusCode, bodyString)))
                return
            }

            if let decoded = try? JSONDecoder().decode(GeminiGenerateResponse.self, from: data) {
                if let errMsg = decoded.error?.message {
                    completion(.failure(AIError.badStatus(decoded.error?.code ?? http.statusCode, errMsg)))
                    return
                }
                if let text = decoded.candidates?.first?.content?.parts?.compactMap({ $0.text }).joined() {
                    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmed.isEmpty {
                        completion(.success(trimmed))
                        return
                    }
                }
            }

            completion(.failure(AIError.decoding))
        }
        task.resume()
    }

    // MARK: - Parsing

    private static func parseVerseJSON(_ raw: String) -> [GeminiVerseItem]? {
        let cleaned = stripMarkdownFences(raw)
        guard let jsonStart = cleaned.firstIndex(of: "{"),
              let jsonEnd = cleaned.lastIndex(of: "}") else { return nil }
        let jsonSlice = cleaned[jsonStart...jsonEnd]
        guard let jsonData = String(jsonSlice).data(using: .utf8) else { return nil }
        return (try? JSONDecoder().decode(GeminiVersePayload.self, from: jsonData))?.verses
    }

    private static func stripMarkdownFences(_ s: String) -> String {
        var t = s
        if let r = t.range(of: "```json") {
            t.removeSubrange(r)
        }
        if let r = t.range(of: "```") {
            t.removeSubrange(r)
        }
        return t.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Local fallbacks (BibleService)

    private static func fallbackVerses(for query: String) -> [BibleVerse] {
        let fromSearch = BibleService.shared.searchVerses(query: query, limit: 8)
        if !fromSearch.isEmpty { return Array(fromSearch.prefix(5)) }
        return BibleService.shared.getComfortVerses(for: query)
    }

    private static func fallbackGuidance(for journalText: String) -> String {
        let sample = journalText.split(separator: " ").prefix(12).joined(separator: " ")
        let q = sample.isEmpty ? "peace comfort hope" : String(sample)
        let verses = BibleService.shared.searchVerses(query: q, limit: 5)
        let list: [BibleVerse] = verses.isEmpty ? BibleService.shared.getComfortVerses(for: journalText) : verses

        var lines: [String] = []
        lines.append("NEED: Comfort and truth from Scripture (offline / local verses).")
        lines.append("")
        lines.append("VERSES:")
        for v in list.prefix(5) {
            let ref = v.reference.isEmpty ? v.book : v.reference
            lines.append("• \(ref) — \"\(v.text.prefix(280))\(v.text.count > 280 ? "…" : "")\"")
        }
        lines.append("")
        lines.append("DISCERNMENT:")
        lines.append("Ask the Holy Spirit to help you discern how these verses speak to your heart today.")
        return lines.joined(separator: "\n")
    }
}
