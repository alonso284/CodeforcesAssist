# CodeforcesAssist

A Safari Web Extension that provides AI-generated editorial-style hints for Codeforces problems, powered by Apple's FoundationModels framework.

## Features

- **Automatic detection** — activates on Codeforces problem pages (contest, problemset, gym)
- **Hints tab** — injected directly into Codeforces' navigation menu, no popups
- **Progressive spoilers** — 3 hints revealed incrementally, from observation to full strategy
- **Native integration** — uses on-device Apple Intelligence via `@Generable` structured output
- **Caching** — hints are generated once per problem and cached in memory
- **Preloading** — hint generation starts as soon as the page loads

## Architecture

```
content.js  →  background.js  →  SafariWebExtensionHandler.swift
   (DOM)         (relay)              (native bridge)
                                          ↓
                                  CodeforcesAPI (SDK)
                                  ProblemAssistant (FoundationModels)
```

1. `content.js` injects the Hints tab into Codeforces' menu and manages tab switching
2. `background.js` relays messages between the content script and native handler
3. `SafariWebExtensionHandler` parses URLs, fetches problem metadata via the Codeforces API, and delegates hint generation
4. `ProblemAssistant` manages the FoundationModels session and caches results

## Requirements

- macOS 26+
- Apple Silicon (for on-device FoundationModels)
- Safari with the extension enabled

## Dependencies

- [CodeforcesSwiftSDK](https://github.com/alonso284/CodeforcesSwiftSDK) — Swift client for the Codeforces API
- FoundationModels (Apple framework)

## TODO

- [ ] Pipe tutorial blog content to the model for better, problem-specific hints
- [ ] Create solution tab with C++ code generation
- [ ] Create Q&A tab for interactive problem discussion
- [ ] Create tests
