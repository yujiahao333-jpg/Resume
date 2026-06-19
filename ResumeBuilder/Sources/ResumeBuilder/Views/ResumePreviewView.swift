import SwiftUI

struct ResumePreviewView: View {
    let resume: Resume

    private let textColor = Color(red: 64/255, green: 64/255, blue: 64/255)
    private let pageWidth: CGFloat = 595.28
    private let pageHeight: CGFloat = 841.89
    private let photoWidth: CGFloat = 96
    private let photoHeight: CGFloat = 134

    init(resume: Resume) {
        self.resume = resume
    }

    var body: some View {
        ScrollView {
            resumePage
                .frame(width: pageWidth, height: pageHeight)
                .background(Color.white)
                .shadow(radius: 4)
                .padding(24)
        }
    }

    private var resumePage: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Title
            Text(resume.title)
                .font(.system(size: 20, weight: .bold, design: .default))
                .foregroundColor(textColor)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 48)
                .padding(.bottom, 28)

            // Header row: first two sections + photo
            headerRow
                .padding(.bottom, 20)

            // Remaining sections: single column
            let remainingStartIndex = resume.sections.count >= 2 ? 2 : 1
            if remainingStartIndex < resume.sections.count {
                ForEach(Array(resume.sections[remainingStartIndex...].enumerated()), id: \.element.id) { _, section in
                    sectionView(section)
                        .padding(.bottom, 20)
                }
            }

            Spacer()
        }
        .padding(.horizontal, 48)
    }

    private var hasPhoto: Bool {
        guard let path = resume.photoPath, !path.isEmpty else { return false }
        return MarkdownStorage.loadPhoto(named: path) != nil
    }

    private var headerRow: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 16) {
                if resume.sections.count >= 1 {
                    firstSectionView(resume.sections[0])
                }
                if resume.sections.count >= 2 {
                    sectionView(resume.sections[1])
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if hasPhoto {
                photoArea
                    .padding(.top, 4)
            }
        }
    }

    private func firstSectionView(_ section: ResumeSection) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(section.title)
                .font(.system(size: 13, weight: .bold, design: .default))
                .foregroundColor(textColor)
                .padding(.bottom, 2)

            let columns = twoColumns(from: section.items)
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(columns.left) { item in
                        itemView(item)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 4) {
                    ForEach(columns.right) { item in
                        itemView(item)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func sectionView(_ section: ResumeSection) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(section.title)
                .font(.system(size: 13, weight: .bold, design: .default))
                .foregroundColor(textColor)
                .padding(.bottom, 2)

            ForEach(section.items) { item in
                itemView(item)
            }
        }
    }

    private func itemView(_ item: ResumeItem) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.title)
                .font(.system(size: 11, weight: .regular, design: .default))
                .foregroundColor(textColor)
                .fixedSize(horizontal: false, vertical: true)

            if !item.details.isEmpty {
                Text(item.details)
                    .font(.system(size: 11, weight: .regular, design: .default))
                    .foregroundColor(textColor)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, 12)
            }
        }
    }

    private var photoArea: some View {
        Group {
            if let nsImage = MarkdownStorage.loadPhoto(named: resume.photoPath ?? "") {
                Image(nsImage: nsImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: photoWidth, height: photoHeight)
                    .clipped()
                    .border(Color.gray.opacity(0.3), width: 0.5)
            }
        }
        .frame(width: photoWidth, height: photoHeight)
    }

    private func twoColumns(from items: [ResumeItem]) -> (left: [ResumeItem], right: [ResumeItem]) {
        let mid = (items.count + 1) / 2
        let left = items.prefix(mid).map { $0 }
        let right = items.suffix(from: mid).map { $0 }
        return (left, right)
    }
}
