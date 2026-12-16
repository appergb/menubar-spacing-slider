import SwiftUI

/// Interactive control window for adjusting macOS menu bar icon spacing and previewing results.
struct MenuBarSpacingView: View {
    @ObservedObject var vm: SliderViewModel

    private let previewIcons = ["wifi", "battery.75percent", "star.fill", "bell.fill"]

    private var spacingBinding: Binding<Double> {
        Binding(
            get: { vm.spacing },
            set: { vm.setSpacingFromUI($0) }
        )
    }

    private var paddingBinding: Binding<Double> {
        Binding(
            get: { vm.selectionPadding },
            set: { vm.setSelectionPaddingFromUI($0) }
        )
    }

    private var syncBinding: Binding<Bool> {
        Binding(
            get: { vm.syncSelectionPadding },
            set: { vm.setSyncSelectionPaddingFromUI($0) }
        )
    }

    private var previewBinding: Binding<Bool> {
        Binding(
            get: { vm.showTopBarPreview },
            set: { vm.setShowTopBarPreviewFromUI($0) }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "menubar.rectangle")
                    .font(.title2)
                    .foregroundStyle(.tint)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Mac 顶部菜单栏图标间距调节")
                        .font(.headline)
                    Text("永久写入当前主机全局偏好 · 关机重启后自动保持，无需后台常驻")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            Divider()

            // Live Visual Comparison inside Window
            VStack(alignment: .leading, spacing: 8) {
                Text("窗口内像素对比（第三方 AppKit 图标）")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("系统默认 (16 px)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        HStack(spacing: 0) {
                            ForEach(previewIcons, id: \.self) { sym in
                                Image(systemName: sym)
                                    .font(.system(size: 13))
                                    .padding(.horizontal, 8)
                                    .frame(height: 24)
                            }
                        }
                        .padding(.horizontal, 6)
                        .background(Color.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 6))
                    }

                    Spacer()

                    VStack(alignment: .leading, spacing: 4) {
                        Text("当前调节 (\(Int(vm.spacing.rounded())) px)")
                            .font(.caption2)
                            .foregroundStyle(.tint)
                        HStack(spacing: 0) {
                            ForEach(previewIcons, id: \.self) { sym in
                                Image(systemName: sym)
                                    .font(.system(size: 13))
                                    .padding(.horizontal, CGFloat(vm.spacing.rounded()) / 2.0)
                                    .frame(height: 24)
                            }
                        }
                        .padding(.horizontal, 6)
                        .background(Color.accentColor.opacity(0.14), in: RoundedRectangle(cornerRadius: 6))
                    }
                }
            }

            // Main Slider
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("图标间距 (NSStatusItemSpacing)")
                        .font(.subheadline.weight(.medium))
                    Spacer()
                    Text("\(Int(vm.spacing.rounded())) px")
                        .font(.system(.body, design: .monospaced).weight(.semibold))
                        .foregroundStyle(.tint)
                }
                Slider(value: spacingBinding, in: 0...16, step: 1)
                HStack {
                    Text("最紧凑 (0)")
                    Spacer()
                    Text("推荐 (4~6)")
                    Spacer()
                    Text("默认 (16)")
                }
                .font(.caption2)
                .foregroundStyle(.secondary)
            }

            // Presets
            HStack(spacing: 8) {
                Button("极紧凑 (0)") { vm.applyPreset(spacing: 0) }
                Button("紧凑 (2)") { vm.applyPreset(spacing: 2) }
                Button("推荐 (4)") { vm.applyPreset(spacing: 4) }
                Button("适中 (8)") { vm.applyPreset(spacing: 8) }
                Spacer()
                Button("恢复默认 (16)") { vm.resetDefault() }
            }
            .buttonStyle(.bordered)
            .controlSize(.small)

            // Selection padding & top bar preview toggles
            VStack(alignment: .leading, spacing: 6) {
                Toggle("在顶部菜单栏显示 2 个临时预览图标（★ ❖）", isOn: previewBinding)
                    .font(.caption)

                Toggle("自动匹配选中高亮边距 (当前: \(Int(vm.selectionPadding.rounded())) px)", isOn: syncBinding)
                    .font(.caption)

                if !vm.syncSelectionPadding {
                    HStack {
                        Text("高亮边距:")
                            .font(.caption)
                        Slider(value: paddingBinding, in: 0...10, step: 1)
                        Text("\(Int(vm.selectionPadding.rounded())) px")
                            .font(.system(.caption, design: .monospaced))
                            .frame(width: 40, alignment: .trailing)
                    }
                }
            }

            // Compatibility explanation
            VStack(alignment: .leading, spacing: 4) {
                Label("兼容性与生效说明", systemImage: "info.circle")
                    .font(.caption.weight(.semibold))
                Text("• 仅写入系统全局偏好，无任何后台守护进程；设置完成后可直接退出甚至卸载本应用。\n• 第三方菜单栏应用（基于 AppKit NSStatusItem）在重开对应应用或重新登录 / 重启 Mac 后按新间距生效。\n• Apple 自带系统图标（Wi-Fi、电池、控制中心、时钟等）在 macOS 27+ 新版菜单栏架构下不读取该参数，间距保持系统固定值。")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(10)
            .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))

            HStack {
                Text(vm.statusMessage)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                Spacer()
                Button("保存并退出") {
                    vm.saveIfNeededAndQuit()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(18)
        .frame(width: 470)
    }
}
