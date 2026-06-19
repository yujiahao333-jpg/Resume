# ResumeBuilder 项目上下文

## 项目目标

macOS 端简历生成工具，SwiftUI + Swift，Swift Package 管理。

## 项目结构

```
ResumeBuilder/
├── Package.swift
├── build-app.sh
├── Sources/ResumeBuilder/         # 单一 target，全部源代码 ~60KB
│   ├── ResumeBuilderApp.swift     # 入口 + AppDelegate
│   ├── Models/Resume.swift        # 数据模型
│   ├── Utils/MarkdownStorage.swift # Markdown 读写 + 照片管理
│   ├── Views/
│   │   ├── ContentView.swift      # 主界面（左右分栏）
│   │   ├── ResumeFormView.swift   # 编辑表单
│   │   └── ResumePreviewView.swift # A4 预览
│   └── PDF/ResumePDFRenderer.swift # PDF 导出
```

## .build 目录说明

`.build/` 是 Swift 编译缓存（~500MB），已在 `.gitignore` 排除。复制项目到其他位置时无需复制它——只需复制源代码（60KB），在新位置执行 `swift build` 即可重建。

## 启动方式

```bash
cd /Users/yujiahao/Documents/personal/ResumeBuilder
./build-app.sh
```

脚本会自动编译 Release 版本，安装到 `~/Applications/简历生成器.app`，并通过 Launchpad 可直接找到。之后更新代码后重新运行脚本即可刷新已安装的应用。

## 关键文件路径

- 数据文件：`~/Documents/personal/resume.md`
- 照片目录：`~/Documents/personal/`（选择照片时自动复制到此）
- App bundle：`.build/ResumeBuilder.app`
