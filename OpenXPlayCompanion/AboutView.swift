import SwiftUI

struct AboutView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("这个 App 是什么") {
                    Text("Xplay 是一个独立的、非官方的辅助 App：帮你填写中继地址、检查局域网连通性，并在 App 内打开中继的 6975 网页管理页。指南内容离线内置，随时可查。")
                }

                Section("它不是什么") {
                    Label("不是 CarPlay 接收端：它不接收、不解码 CarPlay 画面。", systemImage: "xmark.circle")
                    Label("没有 MFi / CarPlay 授权或 entitlement，也不需要。", systemImage: "xmark.circle")
                    Label("不修改车机：不刷机、不装东西到车机上。", systemImage: "xmark.circle")
                    Text("真正的连接与输出由 OpenXPlay 中继和车机自带的浏览器 / MyLink 完成。")
                        .font(.footnote).foregroundStyle(.secondary)
                }

                Section("上游项目") {
                    ForEach(UpstreamRepo.all) { repo in
                        Link(destination: repo.url) { LinkRow(title: repo.name, subtitle: repo.detail) }
                    }
                    Link(destination: URL(string: "https://openxplay.org/quick-start")!) {
                        LinkRow(title: "快速开始", subtitle: "openxplay.org/quick-start")
                    }
                }

                Section("版本与许可") {
                    LabeledContent("版本", value: LogStore.appVersion)
                    LabeledContent("许可证", value: "MIT")
                    Text("本 App 以 MIT 许可证开源，版权归 Xplay contributors 所有。")
                        .font(.footnote).foregroundStyle(.secondary)
                }

                Section("连接方式名称") {
                    Text("MyLink、MyLife 是 OpenXPlay 项目自有的连接方式名称（2026-12 起启用）：它们借车机自带的 CarLink / CarLife 类互联功能工作，兼容性有限，体验不及原生支持。CarLink、CarLife 等名称属于其各自权利方。")
                        .font(.footnote).foregroundStyle(.secondary)
                }

                Section("商标声明") {
                    Text("CarPlay is a trademark of Apple Inc. This independent project is not affiliated with, endorsed or certified by Apple Inc. or by the OpenXPlay project.")
                        .font(.footnote).foregroundStyle(.secondary)
                    Text("CarPlay 是 Apple Inc. 的商标。本项目是独立项目，与 Apple 及 OpenXPlay 项目均无隶属、背书或认证关系。")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("关于")
        }
    }
}

#Preview { AboutView() }
