# CLAUDE.md — WritifyMac

## Project Overview

Writify for macOS is a native SwiftUI productivity app. It provides:
- Keyboard layout conversion (Arabic ↔ English)
- Speech-to-text with dual-language support (native SFSpeechRecognizer)
- AI-powered text processing (grammar, translation, writing improvement via Groq API)
- Global hotkeys
- Menu bar integration

## Build and Run

```bash
open WritifyMac.xcodeproj
# Or via xcodebuild:
xcodebuild -scheme WritifyMac -configuration Debug build
```

## Architecture

### Pattern: MVVM + Services
- **ViewModels**: `MainViewModel` — drives all views, talks to services
- **Models**: `Settings` (AppSettings, HotkeyConfig, SpeechLanguage)
- **Views**: SwiftUI views split by feature (Home, Converter, Speech, Settings, Sidebar)
- **Services**: Singleton pattern (`*.shared`) for all business logic

### Service Layer
- `TextConverterService` — Arabic↔English keyboard layout conversion
- `GroqService` — AI text processing via Groq API (llama-3.3-70b-versatile)
- `SpeechService` — Native SFSpeechRecognizer with dual-language support
- `HotkeyService` — Global hotkeys via NSEvent monitoring
- `SettingsService` — JSON-persisted settings at ~/Library/Application Support/Writify/
- `TextSimulatorService` — CGEvent-based text typing and clipboard paste

## Mandatory Rules

### MAX 350 Lines Per File (HARD RULE)
- **No file may exceed 350 lines of code.**
- If a file would exceed 350 lines, **split it into modules**:
  - Views: extract sub-views into separate files (e.g., `SpeechView+Controls.swift`)
  - Services: extract protocols/extensions into separate files
  - ViewModels: extract action groups into separate files
- Always check line count after editing a file.

### Code Style
- No comments unless explicitly requested
- Swift naming: PascalCase types, camelCase properties/methods
- Use `@MainActor` on ViewModels and services that publish to UI
- Use `async/await` for all asynchronous work

## Key Technical Details

### macOS Permissions Required
- Accessibility (for global hotkeys and text simulation via CGEvent)
- Microphone (for speech recognition)
- Speech Recognition (SFSpeechRecognizer authorization)

### Speech Recognition
- Uses Apple's native `SFSpeechRecognizer` (no browser hack like Windows version)
- Dual-language mode runs two recognizers in parallel
- No ONNX/wake word needed — native framework handles it cleanly

### Global Hotkeys
- `NSEvent.addGlobalMonitorForEvents(matching: .keyDown)` for system-wide hotkeys
- Requires Accessibility permission in System Settings → Privacy & Security
- Default hotkeys: ⌃⌥L (convert), ⌃⌥G (grammar), ⌃⌥T (translate), ⌃⌥I (improve), ⌃⌥S (speech), ⌃⌥D (direct type)
