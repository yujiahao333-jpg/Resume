import Foundation
import AppKit

enum MarkdownStorage {
    static let fileURL = URL(fileURLWithPath: NSHomeDirectory())
        .appendingPathComponent("Documents")
        .appendingPathComponent("personal")
        .appendingPathComponent("resume.md")

    static var photoDirectory: URL {
        fileURL.deletingLastPathComponent()
    }

    static func loadPhoto(named name: String) -> NSImage? {
        let url: URL
        if name.hasPrefix("/") || name.hasPrefix("~") {
            url = URL(fileURLWithPath: (name as NSString).expandingTildeInPath)
        } else {
            url = photoDirectory.appendingPathComponent(name)
        }
        return NSImage(contentsOf: url)
    }

    static func copyPhoto(from sourceURL: URL) -> String? {
        try? FileManager.default.createDirectory(at: photoDirectory, withIntermediateDirectories: true)
        let filename = sourceURL.lastPathComponent
        let destURL = photoDirectory.appendingPathComponent(filename)
        if sourceURL.path == destURL.path {
            return filename
        }
        try? FileManager.default.removeItem(at: destURL)
        do {
            try FileManager.default.copyItem(at: sourceURL, to: destURL)
            return filename
        } catch {
            return nil
        }
    }

    static func load() -> Resume {
        guard FileManager.default.fileExists(atPath: fileURL.path),
              let content = try? String(contentsOf: fileURL, encoding: .utf8) else {
            return .default
        }
        return parse(content)
    }

    static func save(_ resume: Resume) {
        try? FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(),
                                                 withIntermediateDirectories: true)
        let content = serialize(resume)
        try? content.write(to: fileURL, atomically: true, encoding: .utf8)
    }

    // MARK: - Serialization

    static func serialize(_ resume: Resume) -> String {
        var lines: [String] = []

        // Frontmatter
        lines.append("---")
        if let photoPath = resume.photoPath, !photoPath.isEmpty {
            lines.append("photo: \(photoPath)")
        }
        lines.append("---")
        lines.append("")

        // Title
        lines.append("# \(resume.title)")
        lines.append("")

        for section in resume.sections {
            lines.append("## \(section.title)")
            lines.append("")
            for item in section.items {
                lines.append("- \(item.title)")
                if !item.details.isEmpty {
                    for detailLine in item.details.split(separator: "\n", omittingEmptySubsequences: false) {
                        lines.append("  \(detailLine)")
                    }
                }
            }
            lines.append("")
        }

        return lines.joined(separator: "\n")
    }

    // MARK: - Parsing

    static func parse(_ content: String) -> Resume {
        let lines = content.split(separator: "\n", omittingEmptySubsequences: false)
        var photoPath: String?
        var title = "个人简历"
        var sections: [ResumeSection] = []
        var currentSection: ResumeSection?
        var currentItem: ResumeItem?
        var inFrontmatter = false
        var frontmatterClosed = false

        for rawLine in lines {
            let line = String(rawLine)
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            // Frontmatter
            if trimmed == "---" {
                if !frontmatterClosed {
                    inFrontmatter = !inFrontmatter
                    if !inFrontmatter {
                        frontmatterClosed = true
                    }
                    continue
                }
            }

            if inFrontmatter {
                if trimmed.hasPrefix("photo:") {
                    let value = trimmed.dropFirst(6).trimmingCharacters(in: .whitespaces)
                    photoPath = value.isEmpty ? nil : value
                }
                continue
            }

            // Title
            if trimmed.hasPrefix("# ") {
                title = String(trimmed.dropFirst(2)).trimmingCharacters(in: .whitespaces)
                continue
            }

            // Section
            if trimmed.hasPrefix("## ") {
                if let item = currentItem {
                    currentSection?.items.append(item)
                    currentItem = nil
                }
                if let section = currentSection {
                    sections.append(section)
                }
                currentSection = ResumeSection(title: String(trimmed.dropFirst(3)).trimmingCharacters(in: .whitespaces))
                continue
            }

            // Item
            if trimmed.hasPrefix("- ") {
                if let item = currentItem {
                    currentSection?.items.append(item)
                }
                currentItem = ResumeItem(title: String(trimmed.dropFirst(2)).trimmingCharacters(in: .whitespaces))
                continue
            }

            // Detail line (indented)
            if var item = currentItem, (line.hasPrefix("  ") || line.hasPrefix("\t")) {
                let stripped = line.trimmingCharacters(in: .whitespaces)
                if item.details.isEmpty {
                    item.details = stripped
                } else {
                    item.details += "\n" + stripped
                }
                currentItem = item
            }
        }

        if let item = currentItem {
            currentSection?.items.append(item)
        }
        if let section = currentSection {
            sections.append(section)
        }

        return Resume(title: title, photoPath: photoPath, sections: sections)
    }
}
