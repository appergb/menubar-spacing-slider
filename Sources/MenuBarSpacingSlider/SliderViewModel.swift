import Cocoa
import Combine

/// Coordinates menu bar spacing state, debounced defaults persistence, and preview subprocess lifecycle.
final class SliderViewModel: ObservableObject {
    @Published var spacing: Double
    @Published var selectionPadding: Double
    @Published var syncSelectionPadding: Bool = true
    @Published var showTopBarPreview: Bool = true
    @Published var isCustomApplied: Bool
    @Published var statusMessage: String = ""

    private var previewProcess: Process?
    private var debounceWorkItem: DispatchWorkItem?

    init() {
        let saved = DefaultsManager.readSavedSettings()
        self.spacing = Double(saved.spacing ?? DefaultsManager.defaultSpacing)
        self.selectionPadding = Double(saved.selectionPadding ?? DefaultsManager.defaultSelectionPadding)
        self.isCustomApplied = (saved.spacing != nil || saved.selectionPadding != nil)

        if let s = saved.spacing, let p = saved.selectionPadding {
            self.statusMessage = "已读取当前系统设置：Spacing = \(s) px，SelectionPadding = \(p) px"
        } else {
            self.statusMessage = "当前为 macOS 默认间距（16 px）。拖动滑块即可调整并永久写入。"
        }
        restartPreviewIfNeeded()
    }

    func recommendedSelectionPadding(for spacingInt: Int) -> Int {
        if spacingInt >= 16 { return 10 }
        if spacingInt <= 0 { return 0 }
        if spacingInt <= 3 { return spacingInt }
        return min(10, max(2, spacingInt - 2))
    }

    func setSpacingFromUI(_ newValue: Double) {
        let clamped = max(0, min(16, newValue.rounded()))
        guard clamped != spacing || !isCustomApplied else { return }
        spacing = clamped
        if syncSelectionPadding {
            selectionPadding = Double(recommendedSelectionPadding(for: Int(clamped)))
        }
        scheduleApplyAndPreview()
    }

    func setSelectionPaddingFromUI(_ newValue: Double) {
        let clamped = max(0, min(10, newValue.rounded()))
        guard clamped != selectionPadding || !isCustomApplied else { return }
        selectionPadding = clamped
        scheduleApplyAndPreview()
    }

    func setSyncSelectionPaddingFromUI(_ synced: Bool) {
        syncSelectionPadding = synced
        if synced {
            selectionPadding = Double(recommendedSelectionPadding(for: Int(spacing.rounded())))
            if isCustomApplied {
                scheduleApplyAndPreview()
            }
        }
    }

    func setShowTopBarPreviewFromUI(_ show: Bool) {
        showTopBarPreview = show
        restartPreviewIfNeeded()
    }

    func applyPreset(spacing newSpacing: Int) {
        spacing = Double(newSpacing)
        if syncSelectionPadding {
            selectionPadding = Double(recommendedSelectionPadding(for: newSpacing))
        }
        applyNow()
    }

    func resetDefault() {
        debounceWorkItem?.cancel()
        spacing = Double(DefaultsManager.defaultSpacing)
        selectionPadding = Double(DefaultsManager.defaultSelectionPadding)
        DefaultsManager.resetToDefault()
        isCustomApplied = false
        statusMessage = "已恢复 macOS 系统默认间距（已删除自定义配置）。"
        restartPreviewIfNeeded()
    }

    func scheduleApplyAndPreview() {
        debounceWorkItem?.cancel()
        let item = DispatchWorkItem { [weak self] in
            self?.applyNow()
        }
        debounceWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12, execute: item)
    }

    func applyNow() {
        let s = Int(spacing.rounded())
        let p = Int(selectionPadding.rounded())
        DefaultsManager.writeSpacing(spacing: s, selectionPadding: p)
        isCustomApplied = true
        statusMessage = "已永久写入系统偏好：Spacing = \(s) px，SelectionPadding = \(p) px（重启后仍保持）"
        restartPreviewIfNeeded()
    }

    func saveIfNeededAndQuit() {
        debounceWorkItem?.cancel()
        if isCustomApplied {
            let s = Int(spacing.rounded())
            let p = Int(selectionPadding.rounded())
            DefaultsManager.writeSpacing(spacing: s, selectionPadding: p)
        }
        stopPreview()
        NSApp.terminate(nil)
    }

    func restartPreviewIfNeeded() {
        stopPreview()
        guard showTopBarPreview else { return }
        let exePath = Bundle.main.executablePath ?? CommandLine.arguments[0]
        let s = Int(spacing.rounded())
        let p = Int(selectionPadding.rounded())
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: exePath)
        proc.arguments = ["--preview", "\(s)", "\(p)", "\(getpid())"]
        do {
            try proc.run()
            previewProcess = proc
        } catch {
            statusMessage = "预览进程启动失败: \(error.localizedDescription)"
        }
    }

    func stopPreview() {
        if let proc = previewProcess, proc.isRunning {
            proc.terminate()
        }
        previewProcess = nil
    }
}
