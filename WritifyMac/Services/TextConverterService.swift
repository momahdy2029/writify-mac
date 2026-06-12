import Foundation

final class TextConverterService {
    static let shared = TextConverterService()

    private var englishToArabic: [Character: String] = [:]
    private var arabicToEnglish: [String: Character] = [:]

    private static let ligatureMappings: [Character: Character] = [
        "\u{FEFB}": "b", "\u{FEFC}": "b",
        "\u{FEF7}": "G", "\u{FEF8}": "G",
        "\u{FEF9}": "T", "\u{FEFA}": "T",
        "\u{FEF5}": "B", "\u{FEF6}": "B",
    ]

    private static let twoCharLamAlefMappings: [String: Character] = [
        "\u{0644}\u{0627}": "b",
        "\u{0644}\u{0623}": "G",
        "\u{0644}\u{0625}": "T",
        "\u{0644}\u{0622}": "B",
    ]

    var isLoaded = false

    private init() {
        loadMappings()
    }

    private func loadMappings() {
        if let url = Bundle.main.url(forResource: "ar-en", withExtension: "json", subdirectory: "Resources"),
           let data = try? Data(contentsOf: url),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {

            if let enToAr = json["englishToArabic"] as? [String: String] {
                for (key, value) in enToAr {
                    if key.count == 1, let char = key.first {
                        englishToArabic[char] = value
                    }
                }
            }

            if let arToEn = json["arabicToEnglish"] as? [String: String] {
                for (key, value) in arToEn {
                    if value.count >= 1, let char = value.first {
                        let normalized = key.precomposedStringWithCanonicalMapping
                        arabicToEnglish[normalized] = char
                    }
                }
            }

            isLoaded = true
        } else {
            loadDefaultMappings()
        }
    }

    private func loadDefaultMappings() {
        let defaultEnToAr: [Character: String] = [
            "q": "\u{0636}", "w": "\u{0635}", "e": "\u{062b}", "r": "\u{0642}", "t": "\u{0641}",
            "y": "\u{063a}", "u": "\u{0639}", "i": "\u{0647}", "o": "\u{062e}", "p": "\u{062d}",
            "[": "\u{062c}", "]": "\u{062f}",
            "a": "\u{0634}", "s": "\u{0633}", "d": "\u{064a}", "f": "\u{0628}", "g": "\u{0644}",
            "h": "\u{0627}", "j": "\u{062a}", "k": "\u{0646}", "l": "\u{0645}",
            ";": "\u{0643}", "'": "\u{0637}",
            "z": "\u{0626}", "x": "\u{0621}", "c": "\u{0624}", "v": "\u{0631}", "b": "\u{0644}\u{0627}",
            "n": "\u{0649}", "m": "\u{0629}",
            ",": "\u{0648}", ".": "\u{0632}", "/": "\u{0638}", "`": "\u{0630}",
            "Q": "\u{064e}", "W": "\u{064b}", "E": "\u{064f}", "R": "\u{064c}",
            "T": "\u{0644}\u{0625}", "Y": "\u{0625}", "U": "\u{2018}", "I": "\u{00f7}",
            "O": "\u{00d7}", "P": "\u{061b}",
            "{": "<", "}": ">",
            "A": "\u{0650}", "S": "\u{064d}", "D": "]", "F": "[",
            "G": "\u{0644}\u{0623}", "H": "\u{0623}", "J": "\u{0640}", "K": "\u{060c}",
            "L": "/",
            ":": ":", "\"": "\"",
            "Z": "~", "X": "\u{0652}", "C": "}", "V": "{",
            "B": "\u{0644}\u{0622}", "N": "\u{0622}", "M": "\u{2019}",
            "<": ",", ">": ".", "?": "\u{061f}", "~": "\u{0651}",
        ]

        englishToArabic = defaultEnToAr

        for (key, value) in defaultEnToAr {
            arabicToEnglish[value] = key
        }

        isLoaded = true
    }

    func isArabic(_ text: String) -> Bool {
        guard !text.isEmpty else { return false }

        var arabicCount = 0
        var englishCount = 0

        for c in text {
            if isArabicChar(c) {
                arabicCount += 1
            } else if c.isASCII && (c >= "a" && c <= "z" || c >= "A" && c <= "Z") {
                englishCount += 1
            }
        }

        return arabicCount > 0 && arabicCount >= englishCount
    }

    private func isArabicChar(_ c: Character) -> Bool {
        let v = c.utf16.first!
        return (v >= 0x0600 && v <= 0x06FF) ||
               (v >= 0x0750 && v <= 0x077F) ||
               (v >= 0x0870 && v <= 0x089F) ||
               (v >= 0x08A0 && v <= 0x08FF) ||
               (v >= 0xFB50 && v <= 0xFDFF) ||
               (v >= 0xFE70 && v <= 0xFEFF)
    }

    func englishToArabicConvert(_ text: String) -> String {
        var result = ""
        for c in text {
            if let arabic = englishToArabic[c] {
                result.append(arabic)
            } else {
                result.append(c)
            }
        }
        return result
    }

    func arabicToEnglishConvert(_ text: String) -> String {
        let normalized = text.precomposedStringWithCanonicalMapping
        var result = ""
        var i = normalized.startIndex

        while i < normalized.endIndex {
            let c = normalized[i]

            if let mapped = Self.ligatureMappings[c] {
                result.append(mapped)
                i = normalized.index(after: i)
                continue
            }

            let nextIdx = normalized.index(after: i)
            if nextIdx < normalized.endIndex {
                let twoChars = String(normalized[i]) + String(normalized[nextIdx])
                if let mapped = arabicToEnglish[twoChars] {
                    result.append(mapped)
                    i = normalized.index(nextIdx, offsetBy: 1)
                    continue
                }
                if let mapped = Self.twoCharLamAlefMappings[twoChars] {
                    result.append(mapped)
                    i = normalized.index(nextIdx, offsetBy: 1)
                    continue
                }
            }

            let charStr = String(c)
            if let mapped = arabicToEnglish[charStr] {
                result.append(mapped)
            } else {
                result.append(c)
            }
            i = normalized.index(after: i)
        }

        return result
    }

    func convert(_ text: String) -> String {
        guard !text.isEmpty else { return text }
        return isArabic(text) ? arabicToEnglishConvert(text) : englishToArabicConvert(text)
    }

    func convertWithLanguageInfo(_ text: String) -> (String, String) {
        guard !text.isEmpty else { return (text, "") }
        if isArabic(text) {
            return (arabicToEnglishConvert(text), "en")
        } else {
            return (englishToArabicConvert(text), "ar")
        }
    }
}
