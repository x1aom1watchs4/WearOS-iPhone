from pathlib import Path

# Strip iOS 27-only APIs from the pinned upstream UTM revision. The iPhone 7
# target does not need external-display accessory scenes or the new toolbar
# priority layout. Keep the existing iOS-compatible UI paths.
p = Path(".build/UTM/Platform/iOS/UTMExternalSceneDelegate.swift")
s = p.read_text()
start = s.index("    @ViewBuilder\n    func externalDisplayAccessory()")
end = s.index("\n    }\n}", start) + len("\n    }")
s = s[:start] + "    @ViewBuilder\n    func externalDisplayAccessory() -> some View {\n        self\n    }" + s[end:]
p.write_text(s)

p = Path(".build/UTM/Platform/iOS/VMWindowView.swift")
s = p.read_text()
struct_start = s.index("private struct VMWindowCloseConfirmationModifier")
start = s.index("    func body(content: Content) -> some View {", struct_start)
end = s.index("\n    }\n}", start) + len("\n    }")
s = s[:start] + "    func body(content: Content) -> some View {\n        content\n    }" + s[end:]
p.write_text(s)

p = Path(".build/UTM/Platform/Shared/VMToolbarModifier.swift")
s = p.read_text()
start = s.index("    @ViewBuilder\n    func toolbar(_ content: Content) -> some View {")
end = s.index("\n    /// One group with manual spacing", start)
s = s[:start] + """    @ViewBuilder
    func toolbar(_ content: Content) -> some View {
        content.toolbar {
            #if os(visionOS)
            UTMPreferenceButtonToolbarContent()
            #endif
            groupedToolbarContent
        }
    }
    """ + s[end:]
start = s.index("    #if os(iOS)\n    /// Separate items so that a bar too short")
end = s.index("\n    #endif", start) + len("\n    #endif")
s = s[:start] + s[end:]
p.write_text(s)
print("Applied iOS SDK compatibility patches to UTM sources.")
