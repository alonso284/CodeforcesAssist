import Foundation
import FoundationModels
import Codeforces
import os.log

@Generable
struct ProblemHints {
    @Guide(description: "A concise 3-5 word title naming the key technique or approach, e.g. 'Greedy with sorting' or 'DP on subsets'")
    var title: String
    @Guide(description: "Exactly 3 progressive hints: first nudges toward the right observation, second narrows the approach, third gives a near-complete strategy. Each hint should be 1-2 sentences.")
    var hints: [String]
}

class ProblemAssistant {
    static let shared = ProblemAssistant()

    private let logger = Logger(subsystem: "com.codeforcesassist.extension", category: "assistant")
    private var session = LanguageModelSession()
    private var currentProblem: CFProblem?
    private var cachedHints: ProblemHints?

    private init() {}

    func setProblem(_ problem: CFProblem) {
        currentProblem = problem
        cachedHints = nil
        session = LanguageModelSession()
    }

    func generateHints() async throws -> ProblemHints {
        if let cached = cachedHints { return cached }

        guard let problem = currentProblem else {
            throw NSError(domain: "ProblemAssistant", code: 1, userInfo: [
                NSLocalizedDescriptionKey: "No problem loaded. Please wait for the page to fully load and try again."
            ])
        }

        let prompt = """
        You are an expert competitive programmer creating editorial-style hints for a \
        Codeforces problem, similar to the progressive hints found in official Codeforces editorials.

        Problem: "\(problem.name)"
        Contest: \(problem.contestId ?? 0), Index: \(problem.index)
        Difficulty rating: \(problem.rating ?? 0)
        Tags: \(problem.tags.joined(separator: ", "))

        Guidelines:
        - Hint 1 should point toward the key observation or invariant, like "Think about what \
        happens when..." or "Consider the structure of...". Don't name the algorithm yet.
        - Hint 2 should narrow the approach: suggest the data structure, technique, or \
        mathematical property to exploit. For example "Try sorting by..." or "Model this as a graph where...".
        - Hint 3 should give a near-complete strategy without writing code. Describe the \
        algorithm step by step at a high level.
        - Reference specific problem constraints (like N ≤ 10^5) to justify complexity choices.
        - Be precise and technical, as if writing for a competitive programmer.
        """

        let response = try await session.respond(to: prompt, generating: ProblemHints.self)
        cachedHints = response.content
        return response.content
    }
}
