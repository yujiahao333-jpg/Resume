import SwiftUI

struct ContentView: View {
    @State private var resume: Resume = MarkdownStorage.load()

    var body: some View {
        HSplitView {
            ResumeFormView(resume: $resume)
                .frame(minWidth: 280, idealWidth: 340)
                .padding(4)
                .layoutPriority(1)

            ResumePreviewView(resume: resume)
                .frame(minWidth: 420)
                .layoutPriority(2)
                .toolbar {
                    ToolbarItem {
                        Button("导出 PDF") {
                            exportPDF()
                        }
                    }
                }
        }
        .onChange(of: resume) { newValue in
            MarkdownStorage.save(newValue)
        }
    }

    private func exportPDF() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.pdf]
        panel.nameFieldStringValue = "resume.pdf"
        panel.directoryURL = MarkdownStorage.fileURL.deletingLastPathComponent()

        if panel.runModal() == .OK, let url = panel.url {
            ResumePDFRenderer.export(resume, to: url)
        }
    }
}
