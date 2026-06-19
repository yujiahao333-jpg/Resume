import SwiftUI

struct ResumePDFRenderer {
    @MainActor
    static func export(_ resume: Resume, to url: URL) {
        let pageRect = CGRect(x: 0, y: 0, width: 595.28, height: 841.89)
        let pdfData = NSMutableData()
        guard let consumer = CGDataConsumer(data: pdfData as CFMutableData) else { return }

        var mediaBox = pageRect
        guard let context = CGContext(consumer: consumer, mediaBox: &mediaBox, nil) else { return }

        // Wrap CGContext in NSGraphicsContext so AppKit text drawing works
        let nsContext = NSGraphicsContext(cgContext: context, flipped: false)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = nsContext

        context.beginPage(mediaBox: &mediaBox)

        // Background
        context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
        context.fill(pageRect)

        let textColor = NSColor(red: 64/255, green: 64/255, blue: 64/255, alpha: 1)
        let titleFont = NSFont.systemFont(ofSize: 20, weight: .bold)
        let sectionFont = NSFont.systemFont(ofSize: 13, weight: .bold)
        let bodyFont = NSFont.systemFont(ofSize: 11, weight: .regular)

        let marginX: CGFloat = 48
        let contentWidth = pageRect.width - marginX * 2
        let photoWidth: CGFloat = 96
        let photoHeight: CGFloat = 134
        let photoX = pageRect.width - marginX - photoWidth

        // PDF coordinate system: origin at bottom-left, Y increases upward.
        // We draw from top to bottom by computing Y from top.
        var cursorY = pageRect.height - 48

        // Title
        let titleAttr = NSAttributedString(
            string: resume.title,
            attributes: [.font: titleFont, .foregroundColor: textColor]
        )
        let titleSize = titleAttr.size()
        let titleX = (pageRect.width - titleSize.width) / 2
        titleAttr.draw(at: CGPoint(x: titleX, y: cursorY - titleSize.height))
        cursorY -= titleSize.height + 28

        // Header row
        let headerTopY = cursorY
        let hasPhoto: Bool = {
            guard let path = resume.photoPath, !path.isEmpty else { return false }
            return loadPhoto(path: path) != nil
        }()

        // Photo on the right
        if hasPhoto,
           let photoImage = loadPhoto(path: resume.photoPath!),
           let cgImage = cgImageFromNSImage(photoImage) {
            let photoRect = CGRect(x: photoX, y: headerTopY - photoHeight, width: photoWidth, height: photoHeight)
            context.draw(cgImage, in: photoRect)
        }

        // First two sections on the left
        let headerContentWidth = hasPhoto ? contentWidth - photoWidth - 16 : contentWidth
        var sectionBottomY = headerTopY
        if resume.sections.count >= 1 {
            sectionBottomY = drawSection(resume.sections[0], atTop: CGPoint(x: marginX, y: headerTopY), contentWidth: headerContentWidth, sectionFont: sectionFont, bodyFont: bodyFont, textColor: textColor, twoColumn: true)
            sectionBottomY -= 16

            if resume.sections.count >= 2 {
                sectionBottomY = drawSection(resume.sections[1], atTop: CGPoint(x: marginX, y: sectionBottomY), contentWidth: headerContentWidth, sectionFont: sectionFont, bodyFont: bodyFont, textColor: textColor, twoColumn: false)
            }
        }

        cursorY = hasPhoto ? min(sectionBottomY, headerTopY - photoHeight - 8) : sectionBottomY
        cursorY -= 20

        // Remaining sections
        let remainingStartIndex = resume.sections.count >= 2 ? 2 : 1
        if remainingStartIndex < resume.sections.count {
            for index in remainingStartIndex..<resume.sections.count {
                let section = resume.sections[index]
                let sectionHeight = estimateSectionHeight(section, contentWidth: contentWidth, twoColumn: false, sectionFont: sectionFont, bodyFont: bodyFont)
                if cursorY - sectionHeight < 48 {
                    context.endPage()
                    context.beginPage(mediaBox: &mediaBox)
                    cursorY = pageRect.height - 48
                }
                cursorY = drawSection(section, atTop: CGPoint(x: marginX, y: cursorY), contentWidth: contentWidth, sectionFont: sectionFont, bodyFont: bodyFont, textColor: textColor, twoColumn: false)
                cursorY -= 20
            }
        }

        context.endPage()
        context.closePDF()

        NSGraphicsContext.restoreGraphicsState()

        pdfData.write(to: url, atomically: true)
    }

    // Draws a section with top-left origin, returns the Y coordinate of the bottom of the section
    private static func drawSection(_ section: ResumeSection, atTop origin: CGPoint, contentWidth: CGFloat, sectionFont: NSFont, bodyFont: NSFont, textColor: NSColor, twoColumn: Bool) -> CGFloat {
        var cursorY = origin.y

        let titleAttr = NSAttributedString(
            string: section.title,
            attributes: [.font: sectionFont, .foregroundColor: textColor]
        )
        let titleSize = titleAttr.size()
        titleAttr.draw(at: CGPoint(x: origin.x, y: cursorY - titleSize.height))
        cursorY -= titleSize.height + 4

        if twoColumn {
            let mid = (section.items.count + 1) / 2
            let leftItems = section.items.prefix(mid).map { $0 }
            let rightItems = section.items.suffix(from: mid).map { $0 }
            let columnWidth = (contentWidth - 16) / 2

            let leftY = drawItems(leftItems, atTop: CGPoint(x: origin.x, y: cursorY), contentWidth: columnWidth, bodyFont: bodyFont, textColor: textColor)
            let rightY = drawItems(rightItems, atTop: CGPoint(x: origin.x + columnWidth + 16, y: cursorY), contentWidth: columnWidth, bodyFont: bodyFont, textColor: textColor)

            cursorY = min(leftY, rightY)
        } else {
            cursorY = drawItems(section.items, atTop: CGPoint(x: origin.x, y: cursorY), contentWidth: contentWidth, bodyFont: bodyFont, textColor: textColor)
        }

        return cursorY
    }

    private static func drawItems(_ items: [ResumeItem], atTop origin: CGPoint, contentWidth: CGFloat, bodyFont: NSFont, textColor: NSColor) -> CGFloat {
        var cursorY = origin.y

        for item in items {
            let titleAttr = NSAttributedString(
                string: item.title,
                attributes: [.font: bodyFont, .foregroundColor: textColor]
            )
            let titleSize = titleAttr.boundingRect(with: CGSize(width: contentWidth, height: .greatestFiniteMagnitude), options: [.usesLineFragmentOrigin]).size
            titleAttr.draw(in: CGRect(x: origin.x, y: cursorY - titleSize.height, width: contentWidth, height: titleSize.height))
            cursorY -= titleSize.height + 2

            if !item.details.isEmpty {
                let detailAttr = NSAttributedString(
                    string: item.details,
                    attributes: [.font: bodyFont, .foregroundColor: textColor]
                )
                let detailSize = detailAttr.boundingRect(with: CGSize(width: contentWidth - 12, height: .greatestFiniteMagnitude), options: [.usesLineFragmentOrigin]).size
                detailAttr.draw(in: CGRect(x: origin.x + 12, y: cursorY - detailSize.height, width: contentWidth - 12, height: detailSize.height))
                cursorY -= detailSize.height + 4
            }
        }

        return cursorY
    }

    private static func estimateSectionHeight(_ section: ResumeSection, contentWidth: CGFloat, twoColumn: Bool, sectionFont: NSFont, bodyFont: NSFont) -> CGFloat {
        var height: CGFloat = sectionFont.capHeight + 6

        if twoColumn {
            let mid = (section.items.count + 1) / 2
            let leftItems = section.items.prefix(mid).map { $0 }
            let rightItems = section.items.suffix(from: mid).map { $0 }
            let columnWidth = (contentWidth - 16) / 2
            let leftHeight = estimateItemsHeight(leftItems, contentWidth: columnWidth, bodyFont: bodyFont)
            let rightHeight = estimateItemsHeight(rightItems, contentWidth: columnWidth, bodyFont: bodyFont)
            height += max(leftHeight, rightHeight)
        } else {
            height += estimateItemsHeight(section.items, contentWidth: contentWidth, bodyFont: bodyFont)
        }

        return height
    }

    private static func estimateItemsHeight(_ items: [ResumeItem], contentWidth: CGFloat, bodyFont: NSFont) -> CGFloat {
        var height: CGFloat = 0
        for item in items {
            let titleAttr = NSAttributedString(string: item.title, attributes: [.font: bodyFont])
            let titleSize = titleAttr.boundingRect(with: CGSize(width: contentWidth, height: .greatestFiniteMagnitude), options: [.usesLineFragmentOrigin]).size
            height += titleSize.height + 2

            if !item.details.isEmpty {
                let detailAttr = NSAttributedString(string: item.details, attributes: [.font: bodyFont])
                let detailSize = detailAttr.boundingRect(with: CGSize(width: contentWidth - 12, height: .greatestFiniteMagnitude), options: [.usesLineFragmentOrigin]).size
                height += detailSize.height + 4
            }
        }
        return height
    }

    private static func loadPhoto(path: String) -> NSImage? {
        MarkdownStorage.loadPhoto(named: path)
    }

    private static func cgImageFromNSImage(_ image: NSImage) -> CGImage? {
        var imageRect = CGRect(origin: .zero, size: image.size)
        if let cgImage = image.cgImage(forProposedRect: &imageRect, context: nil, hints: nil) {
            return cgImage
        }
        guard let tiffData = image.tiffRepresentation,
              let bitmapRep = NSBitmapImageRep(data: tiffData) else {
            return nil
        }
        return bitmapRep.cgImage
    }
}
