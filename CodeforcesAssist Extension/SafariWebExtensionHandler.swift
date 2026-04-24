import SafariServices
import os.log
import Codeforces

private let logger = Logger(subsystem: "com.codeforcesassist.extension", category: "handler")
private let api = CodeforcesAPI()

class SafariWebExtensionHandler: NSObject, NSExtensionRequestHandling {

    func beginRequest(with context: NSExtensionContext) {
        guard let item = context.inputItems.first as? NSExtensionItem,
              let msg = item.userInfo?[SFExtensionMessageKey] as? [String: Any],
              let type = msg["type"] as? String else {
            context.completeRequest(returningItems: [], completionHandler: nil)
            return
        }

        switch type {
        case "problemPage":
            handleProblemPage(msg: msg, context: context)
        case "getProblemInfo":
            handleGetProblemInfo(msg: msg, context: context)
        case "generateHints":
            handleGenerateHints(context: context)
        default:
            sendResponse(["error": "Unknown message type"], context: context)
        }
    }

    private func handleProblemPage(msg: [String: Any], context: NSExtensionContext) {
        guard let url = msg["url"] as? String,
              let parsed = parseProblemURL(url) else {
            sendResponse(["error": "Invalid URL"], context: context)
            return
        }
        sendResponse(["contestId": parsed.contestId, "index": parsed.index], context: context)
    }

    private func handleGetProblemInfo(msg: [String: Any], context: NSExtensionContext) {
        guard let contestId = msg["contestId"] as? Int,
              let index = msg["index"] as? String else {
            sendResponse(["error": "Missing contestId or index"], context: context)
            return
        }

        Task {
            do {
                let problemset = try await api.problemsetProblems()
                guard let problem = problemset.problems.first(where: {
                    $0.contestId == contestId && $0.index == index
                }) else {
                    self.sendResponse(["error": "Problem not found"], context: context)
                    return
                }
                ProblemAssistant.shared.setProblem(problem)
                self.sendResponse([
                    "name": problem.name,
                    "contestId": problem.contestId ?? contestId,
                    "index": problem.index,
                    "rating": problem.rating ?? 0,
                    "tags": problem.tags
                ], context: context)
            } catch {
                logger.error("API error: \(error.localizedDescription)")
                self.sendResponse(["error": error.localizedDescription], context: context)
            }
        }
    }

    private func handleGenerateHints(context: NSExtensionContext) {
        Task {
            do {
                let hints = try await ProblemAssistant.shared.generateHints()
                self.sendResponse(["title": hints.title, "hints": hints.hints], context: context)
            } catch {
                logger.error("Hints error: \(error.localizedDescription)")
                self.sendResponse(["error": error.localizedDescription], context: context)
            }
        }
    }

    private func parseProblemURL(_ url: String) -> (contestId: Int, index: String)? {
        let patterns = [
            #/contest/(\d+)/problem/(\w+)/#,
            #/problemset/problem/(\d+)/(\w+)/#,
            #/gym/(\d+)/problem/(\w+)/#,
        ]
        for pattern in patterns {
            if let match = url.firstMatch(of: pattern),
               let id = Int(match.1) {
                return (id, String(match.2))
            }
        }
        return nil
    }

    private func sendResponse(_ dict: [String: Any], context: NSExtensionContext) {
        let response = NSExtensionItem()
        response.userInfo = [SFExtensionMessageKey: dict]
        context.completeRequest(returningItems: [response], completionHandler: nil)
    }
}
