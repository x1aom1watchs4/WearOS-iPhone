import SwiftUI
import UniformTypeIdentifiers

@main
struct WearOSLauncherApp: App {
    var body: some Scene {
        WindowGroup { RuntimeStatusView() }
    }
}

struct RuntimeStatusView: View {
    @State private var showingImporter = false
    @State private var selectedFileName: String?
    @State private var selectedFileSize: Int64?
    @State private var importMessage = "No Android image selected"

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Wear OS Runtime")
                            .font(.largeTitle.bold())
                        Text("iPhone 7 • iOS 15.8.8")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }

                    statusCard

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Android image input")
                            .font(.headline)
                        Text("Choose a local Android image or archive. The app will inspect its file metadata; it will not boot it until an emulator engine is integrated.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Button {
                            showingImporter = true
                        } label: {
                            Label("Select image file", systemImage: "doc.badge.plus")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)

                        if let name = selectedFileName {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(name).font(.subheadline.weight(.semibold))
                                    .lineLimit(2)
                                if let size = selectedFileSize {
                                    Text(ByteCountFormatter.string(fromByteCount: size, countStyle: .file))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Text("Imported metadata only • guest not running")
                                    .font(.caption)
                                    .foregroundColor(.orange)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.secondary.opacity(0.10))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        } else {
                            Text(importMessage)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Runtime status").font(.headline)
                        statusRow("iOS app shell", value: "Implemented", good: true)
                        statusRow("Android image selection", value: "Implemented", good: true)
                        statusRow("CPU / machine emulator", value: "Not integrated", good: false)
                        statusRow("Android boot", value: "Not available", good: false)
                        statusRow("Wear OS services", value: "Not available", good: false)
                    }

                    Text("This build does not simulate a watch, fake a boot animation, or claim that Wear OS is running. The next required component is a real ARM64 Android machine emulator compatible with iOS 15 and the iPhone 7.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.item],
                allowsMultipleSelection: false,
                onCompletion: handleImport
            )
        }
    }

    private var statusCard: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.orange)
                .font(.title2)
            VStack(alignment: .leading, spacing: 4) {
                Text("Emulation engine missing")
                    .font(.headline)
                Text("No Android or Wear OS guest is running in this version.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func statusRow(_ title: String, value: String, good: Bool) -> some View {
        HStack {
            Text(title).font(.subheadline)
            Spacer()
            Text(value)
                .font(.caption.weight(.medium))
                .foregroundColor(good ? .green : .secondary)
        }
        .padding(.vertical, 3)
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            let access = url.startAccessingSecurityScopedResource()
            defer { if access { url.stopAccessingSecurityScopedResource() } }
            do {
                let values = try url.resourceValues(forKeys: [.fileSizeKey, .nameKey])
                selectedFileName = values.name ?? url.lastPathComponent
                selectedFileSize = Int64(values.fileSize ?? 0)
                importMessage = "File metadata read successfully"
            } catch {
                importMessage = "Could not read file metadata: \(error.localizedDescription)"
            }
        case .failure(let error):
            importMessage = "File selection failed: \(error.localizedDescription)"
        }
    }
}
