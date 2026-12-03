# 全栈开发 Agent Skills 清单

核验日期为 2026 年 12 月 3 日。共 50 项，每条链接指向已核验的上游提交和 `SKILL.md`。名称取自该文件的 `name` 字段。「首选」适合作为对应技术栈的起点，「按需」对应迁移、性能优化或其他专项任务。

## 从哪几项开始

- **跨项目日常**可选 `debugging-and-error-recovery` 和 `api-and-interface-design`，分别用于故障排查和接口设计。做 Web 项目时加 `playwright-cli` 验证关键用户流程。
- **按当前项目选技术栈**。Android 先选 `testing-setup`，Flutter 先选 `flutter-add-widget-test`，Vue 先选 `vue`，React 先选 `vercel-react-best-practices`，Spring Boot 先选 `java-springboot` 与 `java-junit`，Python API 先选 `fastapi` 与 `python-testing-patterns`。
- **从需求到验收**可用 `create-prd` 和 `test-scenarios`，再用 `figma-design-to-code` 实现现有设计稿。做海报或静态视觉素材时选 `canvas-design`。

## 在 Codex 中使用

### 项目级安装

在目标项目根目录执行。以下示例用 Vercel 的 Skills CLI 预览候选项，再按项目选一个技术栈安装。团队共用时优先使用项目级安装，保留生成的锁文件以便复用。安装前查看 Skill 目录中的脚本、工具要求和许可。部分项目另有自己的安装方式。 [CLI 命令参考](https://github.com/vercel-labs/skills/blob/main/docs/commands.md) · [Codex Skills 文档](https://developers.openai.com/codex/skills)

```bash
# 预览 React 包中的技能名称
npx skills add vercel-labs/agent-skills --list

# Vue 项目
npx skills add antfu/skills -a codex --skill vue --skill vitest

# React 项目
npx skills add vercel-labs/agent-skills -a codex --skill vercel-react-best-practices

# Spring Boot 项目
npx skills add github/awesome-copilot -a codex --skill java-springboot --skill java-junit
```

也可以把清单所链接的完整 Skill 目录复制到项目的 `.agents/skills/` 下，保留其 `references/` 和 `scripts/` 等随附文件。这样可以按清单里的提交选择版本。装好后可在 Codex 里用 `$技能名` 显式调用，也可直接描述任务，让 Codex 匹配适用技能。上面的命令是参考用法，本次只核验了上游定义，未执行安装。 [Codex Skills 文档](https://developers.openai.com/codex/skills)

### 自带工具的插件

- **Android** 可用官方 Codex 市场安装。Android SDK、设备和 Gradle 配置仍按具体项目准备。 [Android Skills](https://github.com/android/skills#install-as-an-agent-plugin)
- **Flutter** 使用 Flutter 团队的插件安装说明，涉及运行或测试时准备项目所需的 Flutter SDK。有些专项工作流会用 Dart 和 Flutter MCP。 [Flutter AI 安装文档](https://docs.flutter.dev/ai/get-started)
- **产品管理** 建议按工作流安装 PM Skills 插件，`pm-execution` 可用于 PRD 和验收场景，`pm-product-discovery` 可用于访谈和优先级排序。 [PM Skills 的 Codex 安装说明](https://github.com/phuryn/pm-skills#codex-cli-openai)
- **设计** Figma、Canva 和 Stitch 条目需要相应的工具连接和访问权限。Figma、Canva 可在 Codex 插件目录中核对可用性。 [OpenAI 插件示例](https://github.com/openai/plugins) · [Stitch 的 Codex 安装说明](https://github.com/google-labs-code/stitch-skills/blob/main/README.md)
- **验证** 浏览器端流程需要 Playwright CLI 和浏览器。Java Testcontainers 集成测试需要可用的容器运行时。 [Playwright CLI](https://github.com/microsoft/playwright-cli) · [Testcontainers 运行环境](https://java.testcontainers.org/supported_docker_environment/)


## Android 原生（Kotlin / Jetpack）

| Skill | 优先级 | 适用场景 |
| --- | --- | --- |
| `adaptive` | 首选 | Foldable、平板和多窗口的 Compose 自适应布局。 [源文件](https://github.com/android/skills/blob/7f7b21730a605d112ca9f79b6e40105ce7b670ee/jetpack-compose/adaptive/SKILL.md) |
| `navigation-3` | 按需 | 使用 Navigation 3 设计 Compose 导航和返回栈。 [源文件](https://github.com/android/skills/blob/7f7b21730a605d112ca9f79b6e40105ce7b670ee/navigation/navigation-3/SKILL.md) |
| `migrate-xml-views-to-jetpack-compose` | 按需 | 把 XML Views 逐步迁移到 Compose。 [源文件](https://github.com/android/skills/blob/7f7b21730a605d112ca9f79b6e40105ce7b670ee/jetpack-compose/migration/migrate-xml-views-to-jetpack-compose/SKILL.md) |
| `jetpack-compose-performance` | 按需 | 定位 Compose 重组、状态读取和列表渲染的性能问题。 [源文件](https://github.com/android/skills/blob/7f7b21730a605d112ca9f79b6e40105ce7b670ee/jetpack-compose/jetpack-compose-performance/SKILL.md) |
| `testing-setup` | 首选 | 搭建 JVM 单测与设备端测试，按层选择方案。 [源文件](https://github.com/android/skills/blob/7f7b21730a605d112ca9f79b6e40105ce7b670ee/testing/testing-setup/SKILL.md) |
| `agp-9-upgrade` | 按需 | 将 Android Gradle Plugin 升级到 9.x 时核对迁移项。 [源文件](https://github.com/android/skills/blob/7f7b21730a605d112ca9f79b6e40105ce7b670ee/build-system/agp/agp-9-upgrade/SKILL.md) |
| `anr-audit-and-fix` | 按需 | 审查主线程阻塞和 ANR 热点并验证修复。 [源文件](https://github.com/android/skills/blob/7f7b21730a605d112ca9f79b6e40105ce7b670ee/performance/anr-audit-and-fix/SKILL.md) |

## Flutter / Dart

| Skill | 优先级 | 适用场景 |
| --- | --- | --- |
| `flutter-apply-architecture-best-practices` | 首选 | 新项目或重构时设计 UI、逻辑和数据层。 [源文件](https://github.com/flutter/skills/blob/ff6d472ee66dbed566c4500edee460c94fde0a02/skills/flutter-apply-architecture-best-practices/SKILL.md) |
| `flutter-add-widget-test` | 首选 | 用 WidgetTester 验证渲染、交互和回归。 [源文件](https://github.com/flutter/skills/blob/ff6d472ee66dbed566c4500edee460c94fde0a02/skills/flutter-add-widget-test/SKILL.md) |
| `flutter-add-integration-test` | 按需 | 把关键用户流程转成 integration_test 测试。 [源文件](https://github.com/flutter/skills/blob/ff6d472ee66dbed566c4500edee460c94fde0a02/skills/flutter-add-integration-test/SKILL.md) |
| `flutter-fix-layout-issues` | 按需 | 排查溢出、无界约束和键盘弹出后的布局问题。 [源文件](https://github.com/flutter/skills/blob/ff6d472ee66dbed566c4500edee460c94fde0a02/skills/flutter-fix-layout-issues/SKILL.md) |
| `flutter-setup-declarative-routing` | 按需 | 使用 GoRouter 处理路径、深链接和 Web 历史。 [源文件](https://github.com/flutter/skills/blob/ff6d472ee66dbed566c4500edee460c94fde0a02/skills/flutter-setup-declarative-routing/SKILL.md) |

## Vue / Nuxt / 前端工具链

| Skill | 优先级 | 适用场景 |
| --- | --- | --- |
| `vue` | 首选 | Vue 3 响应式、组件通信和 Composition API。 [源文件](https://github.com/antfu/skills/blob/0ecc25a6dcc805074133f7315fb6965450c70990/skills/vue/SKILL.md) |
| `nuxt` | 按需 | 文件路由、服务端路由与 Nuxt 模块。 [源文件](https://github.com/antfu/skills/blob/0ecc25a6dcc805074133f7315fb6965450c70990/skills/nuxt/SKILL.md) |
| `pinia` | 按需 | Store 设计与类型安全的状态管理。 [源文件](https://github.com/antfu/skills/blob/0ecc25a6dcc805074133f7315fb6965450c70990/skills/pinia/SKILL.md) |
| `vite` | 按需 | 开发服务器、构建配置、插件和 SSR。 [源文件](https://github.com/antfu/skills/blob/0ecc25a6dcc805074133f7315fb6965450c70990/skills/vite/SKILL.md) |
| `vitest` | 首选 | 前端单测、模拟依赖和覆盖率。 [源文件](https://github.com/antfu/skills/blob/0ecc25a6dcc805074133f7315fb6965450c70990/skills/vitest/SKILL.md) |
| `vue-testing-best-practices` | 按需 | Vue 组件测试和端到端测试的专项补充。 [源文件](https://github.com/vuejs-ai/skills/blob/198f0cd8f7f9c0a3d9b566ccc16de6677519ee78/skills/vue-testing-best-practices/SKILL.md) |

## React / Next.js

| Skill | 优先级 | 适用场景 |
| --- | --- | --- |
| `vercel-react-best-practices` | 首选 | 审查 React 与 Next.js 的请求瀑布、打包体积和渲染性能。 [源文件](https://github.com/vercel-labs/agent-skills/blob/5a37a6329fbad3666c3207392a6a7c0110e92efb/skills/react-best-practices/SKILL.md) |
| `vercel-composition-patterns` | 首选 | 设计可扩展的组件 API，处理布尔属性膨胀与状态共享。 [源文件](https://github.com/vercel-labs/agent-skills/blob/5a37a6329fbad3666c3207392a6a7c0110e92efb/skills/composition-patterns/SKILL.md) |
| `next-performance` | 按需 | 按 Next.js 性能问题定位对应分析或优化流程。 [源文件](https://github.com/vercel/next.js/blob/822a20a8b16a1f36d78f89c6039a8732c063390a/skills/next-performance/SKILL.md) |
| `web-design-guidelines` | 首选 | 检查 Web 交互、可访问性和界面细节，Vue 也可用。 [源文件](https://github.com/vercel-labs/agent-skills/blob/5a37a6329fbad3666c3207392a6a7c0110e92efb/skills/web-design-guidelines/SKILL.md) |

## Java / Spring Boot

| Skill | 优先级 | 适用场景 |
| --- | --- | --- |
| `java-springboot` | 首选 | Spring Boot 的依赖注入、配置、接口和异常处理。 [源文件](https://github.com/github/awesome-copilot/blob/248b8a4c2574212218cf6b219c9d8c6eca1eefca/skills/java-springboot/SKILL.md) |
| `java-hibernate-jpa` | 按需 | 实体映射、事务、抓取策略和 N+1 查询审查。 [源文件](https://github.com/github/awesome-copilot/blob/248b8a4c2574212218cf6b219c9d8c6eca1eefca/skills/java-hibernate-jpa/SKILL.md) |
| `java-junit` | 首选 | 用 JUnit 5 编写和组织 Java 单元测试。 [源文件](https://github.com/github/awesome-copilot/blob/248b8a4c2574212218cf6b219c9d8c6eca1eefca/skills/java-junit/SKILL.md) |
| `java-testcontainers` | 按需 | 用容器运行数据库等依赖，验证集成行为。 [源文件](https://github.com/github/awesome-copilot/blob/248b8a4c2574212218cf6b219c9d8c6eca1eefca/skills/java-testcontainers/SKILL.md) |
| `spring-boot-4-migration` | 按需 | 准备 Spring Boot 4 升级和兼容性验证。 [源文件](https://github.com/github/awesome-copilot/blob/248b8a4c2574212218cf6b219c9d8c6eca1eefca/skills/spring-boot-4-migration/SKILL.md) |

## Python

| Skill | 优先级 | 适用场景 |
| --- | --- | --- |
| `fastapi` | 首选 | FastAPI 路由、依赖注入、Pydantic 模型和流式响应。 [源文件](https://github.com/fastapi/fastapi/blob/0f7b6fd38a70f53680cc4b78123873c41c6ae04a/fastapi/.agents/skills/fastapi/SKILL.md) |
| `pydantic` | 首选 | 数据校验、序列化和结构化模型设计。 [源文件](https://github.com/pydantic/skills/blob/06d0f39341721a983bd6ac931e3629d2006ed70d/skills/pydantic/SKILL.md) |
| `python-testing-patterns` | 首选 | 组织 pytest fixtures、mock 与参数化测试。 [源文件](https://github.com/wshobson/agents/blob/e66c24f24d475dff3d34cc3042038b4003ced44e/plugins/python-development/skills/python-testing-patterns/SKILL.md) |
| `uv-package-manager` | 按需 | 用 uv 管理虚拟环境、依赖、锁文件和工作区。 [源文件](https://github.com/wshobson/agents/blob/e66c24f24d475dff3d34cc3042038b4003ced44e/plugins/python-development/skills/uv-package-manager/SKILL.md) |
| `async-python-patterns` | 按需 | 处理 asyncio 并发、超时和异步资源生命周期。 [源文件](https://github.com/wshobson/agents/blob/e66c24f24d475dff3d34cc3042038b4003ced44e/plugins/python-development/skills/async-python-patterns/SKILL.md) |

## 产品管理

| Skill | 优先级 | 适用场景 |
| --- | --- | --- |
| `interview-script` | 按需 | 设计用户访谈并减少引导式提问。 [源文件](https://github.com/phuryn/pm-skills/blob/9af7bfd0bc47fdad43c2eaa7a43cd13918e7aaef/pm-product-discovery/skills/interview-script/SKILL.md) |
| `prioritize-features` | 按需 | 按收益、信心、投入等维度安排功能优先级。 [源文件](https://github.com/phuryn/pm-skills/blob/9af7bfd0bc47fdad43c2eaa7a43cd13918e7aaef/pm-product-discovery/skills/prioritize-features/SKILL.md) |
| `create-prd` | 首选 | 把产品问题、目标、范围、指标和风险写入 PRD。 [源文件](https://github.com/phuryn/pm-skills/blob/9af7bfd0bc47fdad43c2eaa7a43cd13918e7aaef/pm-execution/skills/create-prd/SKILL.md) |
| `test-scenarios` | 首选 | 从用户故事提炼正常路径、边界场景和验收测试。 [源文件](https://github.com/phuryn/pm-skills/blob/9af7bfd0bc47fdad43c2eaa7a43cd13918e7aaef/pm-execution/skills/test-scenarios/SKILL.md) |
| `ab-test-analysis` | 按需 | 分析 A/B 实验的结果和上线决策。 [源文件](https://github.com/phuryn/pm-skills/blob/9af7bfd0bc47fdad43c2eaa7a43cd13918e7aaef/pm-data-analytics/skills/ab-test-analysis/SKILL.md) |

## UI / UX、视觉设计和素材

| Skill | 优先级 | 适用场景 |
| --- | --- | --- |
| `figma-design-to-code` | 首选 | 读取 Figma 节点并把布局、组件与样式落到代码，需 Figma 连接。 [源文件](https://github.com/openai/plugins/blob/981b02c0c44058b595f3b4180002c3ae3c806d40/plugins/figma/skills/figma-design-to-code/SKILL.md) |
| `figma-generate-library` | 按需 | 创建 Figma 设计库，适合维护变量、组件和设计系统，需 Figma 连接。 [源文件](https://github.com/openai/plugins/blob/981b02c0c44058b595f3b4180002c3ae3c806d40/plugins/figma/skills/figma-generate-library/SKILL.md) |
| `stitch::generate-design` | 按需 | 从描述或参考图生成界面并探索设计变体，需 Stitch MCP。 [源文件](https://github.com/google-labs-code/stitch-skills/blob/347cd50212b2a293fadb84f106f5f5b79fabf4d8/plugins/stitch-design/skills/generate-design/SKILL.md) |
| `canvas-design` | 首选 | 设计海报、插画式版面和静态视觉作品。 [源文件](https://github.com/anthropics/skills/blob/6e83444ffacecd38b93d1be8381967de84a427f6/skills/canvas-design/SKILL.md) |
| `canva-resize-for-social-media` | 按需 | 把现有素材适配不同社媒尺寸，需 Canva 连接。 [源文件](https://github.com/openai/plugins/blob/981b02c0c44058b595f3b4180002c3ae3c806d40/plugins/canva/skills/canva-resize-for-social-media/SKILL.md) |
| `imagegen` | 按需 | 生成或编辑横幅图、插画等视觉素材，需可用的图像生成能力。 [源文件](https://github.com/openai/codex/blob/c32c14c4a745f1cfe5ff4b654ceb051f71eab5ec/codex-rs/skills/src/assets/samples/imagegen/SKILL.md) |

## 跨栈测试、数据库和交付

| Skill | 优先级 | 适用场景 |
| --- | --- | --- |
| `playwright-cli` | 首选 | 验证浏览器里的真实用户流程和回归行为，需 Playwright CLI 与浏览器。 [源文件](https://github.com/microsoft/playwright/blob/5b44797000b79952d5268e9913130b500070b1d0/packages/playwright-core/src/tools/skills/playwright-cli/SKILL.md) |
| `supabase-postgres-best-practices` | 首选 | 审查 PostgreSQL 查询、索引、连接和数据库性能。 [源文件](https://github.com/supabase/agent-skills/blob/c9be0e931b7930f7d02126d04774d904c381e7d7/skills/supabase-postgres-best-practices/SKILL.md) |
| `multi-stage-dockerfile` | 按需 | 编写多阶段 Docker 构建并分离编译与运行依赖。 [源文件](https://github.com/github/awesome-copilot/blob/248b8a4c2574212218cf6b219c9d8c6eca1eefca/skills/multi-stage-dockerfile/SKILL.md) |
| `api-and-interface-design` | 按需 | 定义 API 契约、错误语义、兼容性和输入校验。 [源文件](https://github.com/addyosmani/agent-skills/blob/e997ac5b9a74eab332d5e9793bb38a38c8cfdd74/skills/api-and-interface-design/SKILL.md) |
| `debugging-and-error-recovery` | 首选 | 从复现、定位到修复验证，适合跨技术栈排查。 [源文件](https://github.com/addyosmani/agent-skills/blob/e997ac5b9a74eab332d5e9793bb38a38c8cfdd74/skills/debugging-and-error-recovery/SKILL.md) |
| `observability-and-instrumentation` | 按需 | 设计结构化日志、指标与 OpenTelemetry 链路。 [源文件](https://github.com/addyosmani/agent-skills/blob/e997ac5b9a74eab332d5e9793bb38a38c8cfdd74/skills/observability-and-instrumentation/SKILL.md) |
| `pptx` | 按需 | 制作评审、路演和发布节奏所需的 PowerPoint。 [源文件](https://github.com/anthropics/skills/blob/6e83444ffacecd38b93d1be8381967de84a427f6/skills/pptx/SKILL.md) |

## 继续发现与筛选

[Vercel Skills CLI 的 `find-skills`](https://github.com/vercel-labs/skills/blob/main/skills/find-skills/SKILL.md) 可以作为搜索入口。选型时优先看上游是否维护、适用的框架版本是否匹配，以及说明有没有可以复现的验证步骤。社区合集里的工作流可能带有作者偏好，采用前可用一个小任务验证输出和触发效果。
