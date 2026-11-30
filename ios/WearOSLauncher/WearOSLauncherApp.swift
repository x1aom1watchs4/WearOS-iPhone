import SwiftUI
import UniformTypeIdentifiers

@main
struct WearOSLauncherApp: App {
    var body: some Scene {
        WindowGroup { RuntimeStatusView() }
    }
}

struct ImportedGuestImage: Identifiable {
    let id = UUID()
    let name: String
    let category: String
    let size: Int64
    let relativePath: String
}

struct RuntimeStatusView: View {
    @State private var showingImporter = false
    @State private var importedImages: [ImportedGuestImage] = []
    @State private var importMessage = "No guest packages imported"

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
                        Text("Guest system images")
                            .font(.headline)
                        Text("Import the Android and Wear OS ZIP archives created by the Windows downloader. The app copies each archive into its private storage. Importing is not the same as booting the guest OS.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Button {
                            showingImporter = true
                        } label: {
                            Label("Import Android / Wear OS packages", systemImage: "doc.badge.plus")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)

                        if importedImages.isEmpty {
                            Text(importMessage)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(importedImages) { item in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.category.uppercased())
                                        .font(.caption.weight(.bold))
                                        .foregroundColor(.secondary)
                                    Text(item.name)
                                        .font(.subheadline.weight(.semibold))
                                        .lineLimit(2)
                                    Text(ByteCountFormatter.string(fromByteCount: item.size, countStyle: .file))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text(item.relativePath)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                    Text("Copied to app storage • guest not running")
                                        .font(.caption)
                                        .foregroundColor(.orange)
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.secondary.opacity(0.10))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                            Button(role: .destructive) {
                                removeImportedPackages()
                            } label: {
                                Label("Remove imported packages", systemImage: "trash")
                            }
                            .font(.caption)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Runtime status").font(.headline)
                        statusRow("iOS app shell", value: "Implemented", good: true)
                        statusRow("Guest archive storage", value: "Implemented", good: true)
                        statusRow("CPU / machine emulator", value: "Not integrated", good: false)
                        statusRow("Android boot", value: "Not available", good: false)
                        statusRow("Wear OS services", value: "Not available", good: false)
                    }

                    Text("This build stores imported guest packages but does not unpack or execute them. A compatible ARM64 emulator, virtual hardware, boot chain, and guest integration are still required. No Wear OS boot is claimed.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .onAppear(perform: loadImportedPackages)
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.zip, .item],
                allowsMultipleSelection: true,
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
            guard !urls.isEmpty else { return }
            do {
                let fileManager = FileManager.default
                let documents = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
                let guestDirectory = documents.appendingPathComponent("GuestImages", isDirectory: true)
                try fileManager.createDirectory(at: guestDirectory, withIntermediateDirectories: true)

                var importedCount = 0
                for sourceURL in urls {
                    let hasAccess = sourceURL.startAccessingSecurityScopedResource()
                    defer {
                        if hasAccess {
                            sourceURL.stopAccessingSecurityScopedResource()
                        }
                    }

                    var destinationURL = guestDirectory.appendingPathComponent(sourceURL.lastPathComponent)
                    if fileManager.fileExists(atPath: destinationURL.path) {
                        let uniqueName = UUID().uuidString + "-" + sourceURL.lastPathComponent
                        destinationURL = guestDirectory.appendingPathComponent(uniqueName)
                    }

                    try fileManager.copyItem(at: sourceURL, to: destinationURL)
                    let values = try destinationURL.resourceValues(forKeys: [.fileSizeKey])
                    let size = Int64(values.fileSize ?? 0)
                    let relativePath = "Documents/GuestImages/" + destinationURL.lastPathComponent
                    let category = imageCategory(for: destinationURL.lastPathComponent)
                    importedImages.append(
                        ImportedGuestImage(
                            name: destinationURL.lastPathComponent,
                            category: category,
                            size: size,
                            relativePath: relativePath
                        )
                    )
                    importedCount += 1
                }
                importMessage = "Imported \(importedCount) package(s) into app storage"
            } catch {
                importMessage = "Import failed: \(error.localizedDescription)"
            }
        case .failure(let error):
            importMessage = "File selection failed: \(error.localizedDescription)"
        }
    }

    private func imageCategory(for fileName: String) -> String {
        fileName.lowercased().contains("wear") ? "Wear OS system image" : "Android system image"
    }

    private func loadImportedPackages() {
        let fileManager = FileManager.default
        let documents = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let guestDirectory = documents.appendingPathComponent("GuestImages", isDirectory: true)

        do {
            try fileManager.createDirectory(at: guestDirectory, withIntermediateDirectories: true)
            let files = try fileManager.contentsOfDirectory(
                at: guestDirectory,
                includingPropertiesForKeys: [.fileSizeKey],
                options: [.skipsHiddenFiles]
            )
            importedImages = try files.sorted { $0.lastPathComponent < $1.lastPathComponent }.map { fileURL in
                let values = try fileURL.resourceValues(forKeys: [.fileSizeKey])
                let relativePath = "Documents/GuestImages/" + fileURL.lastPathComponent
                return ImportedGuestImage(
                    name: fileURL.lastPathComponent,
                    category: imageCategory(for: fileURL.lastPathComponent),
                    size: Int64(values.fileSize ?? 0),
                    relativePath: relativePath
                )
            }
        } catch {
            importMessage = "Could not read stored packages: \(error.localizedDescription)"
        }
    }

    private func removeImportedPackages() {
        let fileManager = FileManager.default
        let documents = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let guestDirectory = documents.appendingPathComponent("GuestImages", isDirectory: true)
        do {
            try fileManager.removeItem(at: guestDirectory)
            importedImages.removeAll()
            importMessage = "Imported packages removed"
        } catch {
            importMessage = "Could not remove packages: \(error.localizedDescription)"
        }
    }
}
