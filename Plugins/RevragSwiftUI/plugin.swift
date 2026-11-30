import Foundation
import PackagePlugin

@main
struct RevragSwiftUI: BuildToolPlugin {
    func createBuildCommands(context: PluginContext, target: Target) throws -> [Command] {
        guard let module = target as? SourceModuleTarget else { return [] }
        let config = context.package.directory.appending("RevragSources-\(target.name).txt")
        guard FileManager.default.fileExists(atPath: config.string) else {
            Diagnostics.error("Missing source list at \(config). Create RevragSources-\(target.name).txt beside Package.swift.")
            return []
        }
        let entries = try String(contentsOfFile: config.string, encoding: .utf8)
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        let originals = Set(module.sourceFiles(withSuffix: "swift").map { $0.path.lastComponent })
        let tool = try context.tool(named: "revrag-live-tree-instrument")
        let root = URL(fileURLWithPath: target.directory.string).resolvingSymlinksInPath()
        var names = originals
        var inputs: [Path] = []
        let outputDirectory = context.pluginWorkDirectory
        for entry in entries {
            let file = root.appendingPathComponent(entry).resolvingSymlinksInPath().standardizedFileURL
            guard !entry.hasPrefix("/"), file.path.hasPrefix(root.path + "/"), file.pathExtension == "swift",
                  FileManager.default.fileExists(atPath: file.path) else {
                Diagnostics.error("Invalid Swift source '\(entry)' in \(config). Use a file inside \(target.directory).")
                return []
            }
            guard names.insert(file.lastPathComponent).inserted,
                  names.insert(file.lastPathComponent + ".revrag.swift").inserted else {
                Diagnostics.error("Duplicate Swift input \(file.lastPathComponent). Exclude each selected original from target \(target.name) and list it only once.")
                return []
            }
            inputs.append(Path(file.path))
        }
        return inputs.map { input in
            let output = outputDirectory.appending(input.lastComponent + ".revrag.swift")
            return .buildCommand(
                displayName: "Instrument \(target.name)/\(input.lastComponent)",
                executable: tool.path, arguments: ["--package-source", input.string, output.string],
                inputFiles: [config, input, tool.path], outputFiles: [output])
        }
    }
}
