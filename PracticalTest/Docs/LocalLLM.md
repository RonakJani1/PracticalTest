
# Local LLM (llama.cpp) Integration

## Overview
This module runs a GGUF model fully offline using llama.cpp.

## Components
- `llama.xcframework`
  - Prebuilt llama.cpp library for Apple platforms.
- `LlamaBridge.h/.mm`
  - Objective-C++ wrapper used by Swift.
- `LocalLlamaService.swift`
  - Loads model once and calls `LlamaBridge.generate(...)`.

## How it works
1. `LocalLlamaService.ensureLoaded()` finds the GGUF file from the app bundle.
2. Calls `LlamaBridge.loadModelAtPath(modelPath)`
3. For each request, calls `LlamaBridge.generate(prompt, maxTokens)`

## Where files live
- `Resources/Models/*.gguf`
- `ThirdParty/llama/llama.xcframework` (or repo root if kept there)
- `LLM/Bridge/LlamaBridge.h/.mm`
- `LLM/Service/LocalLlamaService.swift`

## Notes
- If outputs repeat, it may be using greedy sampling or a fixed seed.
- Add sampler controls (top_k, top_p, temp) for varied responses.
