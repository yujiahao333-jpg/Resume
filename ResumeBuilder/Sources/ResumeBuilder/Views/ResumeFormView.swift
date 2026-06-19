import SwiftUI

// MARK: - Native TextField Wrapper

struct NativeTextField: NSViewRepresentable {
    @Binding var text: String
    var placeholder: String = ""
    var font: NSFont = NSFont.systemFont(ofSize: 13)

    func makeNSView(context: Context) -> NSTextField {
        let textField = NSTextField()
        textField.placeholderString = placeholder
        textField.font = font
        textField.delegate = context.coordinator
        textField.isEditable = true
        textField.isSelectable = true
        textField.isBezeled = true
        textField.bezelStyle = .roundedBezel
        return textField
    }

    func updateNSView(_ nsView: NSTextField, context: Context) {
        if nsView.stringValue != text {
            nsView.stringValue = text
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, NSTextFieldDelegate {
        var parent: NativeTextField

        init(_ parent: NativeTextField) {
            self.parent = parent
        }

        func controlTextDidChange(_ obj: Notification) {
            guard let textField = obj.object as? NSTextField else { return }
            parent.text = textField.stringValue
        }
    }
}

// MARK: - Native TextView Wrapper (multiline, Enter for newline)

struct NativeTextView: NSViewRepresentable {
    @Binding var text: String
    var placeholder: String = ""
    var font: NSFont = NSFont.systemFont(ofSize: 11)

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSTextView.scrollableTextView()

        guard let textView = scrollView.documentView as? NSTextView else {
            return scrollView
        }

        textView.font = font
        textView.isEditable = true
        textView.isSelectable = true
        textView.drawsBackground = true
        textView.backgroundColor = .textBackgroundColor
        textView.delegate = context.coordinator

        textView.textContainerInset = NSSize(width: 4, height: 4)
        textView.textContainer?.widthTracksTextView = true

        scrollView.hasVerticalScroller = true
        scrollView.autohidesScrollers = true
        scrollView.borderType = .bezelBorder

        return scrollView
    }

    func updateNSView(_ nsView: NSScrollView, context: Context) {
        guard let textView = nsView.documentView as? NSTextView else { return }
        if textView.string != text {
            textView.string = text
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, NSTextViewDelegate {
        var parent: NativeTextView

        init(_ parent: NativeTextView) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            parent.text = textView.string
        }
    }
}

// MARK: - Form View

struct ResumeFormView: View {
    @Binding var resume: Resume

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                settingsCard

                ForEach(Array(resume.sections.enumerated()), id: \.element.id) { sectionIndex, _ in
                    sectionCard(sectionIndex: sectionIndex)
                }

                Button {
                    resume.sections.append(ResumeSection(title: "新模块"))
                } label: {
                    Label("添加新区块", systemImage: "plus.circle")
                }
                .padding(.vertical, 4)
            }
            .padding()
        }
    }

    private var settingsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("简历设置")
                .font(.headline)

            NativeTextField(text: $resume.title, placeholder: "简历标题")
                .frame(height: 24)

            HStack {
                NativeTextField(text: photoPathBinding, placeholder: "工作照路径")
                    .frame(height: 24)
                Button("选择照片") {
                    choosePhoto()
                }
                if resume.photoPath != nil {
                    Button("清除") {
                        resume.photoPath = nil
                    }
                    .foregroundColor(.red)
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }

    private func sectionCard(sectionIndex: Int) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                NativeTextField(
                    text: $resume.sections[sectionIndex].title,
                    placeholder: "区块标题",
                    font: NSFont.systemFont(ofSize: 14, weight: .bold)
                )
                .frame(height: 24)

                Spacer()

                Button {
                    resume.sections.remove(at: sectionIndex)
                } label: {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
                .buttonStyle(.borderless)
            }

            Divider()

            ForEach(Array(resume.sections[sectionIndex].items.enumerated()), id: \.element.id) { itemIndex, _ in
                VStack(alignment: .leading, spacing: 6) {
                    NativeTextField(
                        text: $resume.sections[sectionIndex].items[itemIndex].title,
                        placeholder: "条目标题"
                    )
                    .frame(height: 24)

                    NativeTextView(
                        text: $resume.sections[sectionIndex].items[itemIndex].details,
                        placeholder: "详细描述（可选，支持换行）"
                    )
                    .frame(minHeight: 60, maxHeight: 120)

                    HStack {
                        Spacer()
                        Button {
                            resume.sections[sectionIndex].items.remove(at: itemIndex)
                        } label: {
                            Text("删除条目")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                        .buttonStyle(.borderless)
                    }
                }
                .padding(.vertical, 4)
            }

            Button {
                resume.sections[sectionIndex].items.append(ResumeItem())
            } label: {
                Label("添加条目", systemImage: "plus")
                    .font(.caption)
            }
            .buttonStyle(.borderless)
        }
        .padding()
        .background(Color.gray.opacity(0.08))
        .cornerRadius(8)
    }

    private var photoPathBinding: Binding<String> {
        Binding(
            get: { resume.photoPath ?? "" },
            set: { resume.photoPath = $0.isEmpty ? nil : $0 }
        )
    }

    private func choosePhoto() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.image]
        panel.directoryURL = MarkdownStorage.photoDirectory

        if panel.runModal() == .OK, let url = panel.url {
            if let filename = MarkdownStorage.copyPhoto(from: url) {
                resume.photoPath = filename
            }
        }
    }
}
