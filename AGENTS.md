# AGENTS.md

## 项目定位

这是 Dongxue Qu（曲东雪）的个人学术网站，使用 Hugo 和 HugoBlox Academic 构建。网站内容包括个人简介、论文、研究项目、报告、新闻、教学课程和课程资料。

根目录的这份说明适用于整个仓库。修改更深层目录时，先检查该目录下是否存在更具体的 `AGENTS.md`。

## 技术栈与版本

- HugoBlox Academic，通过 Hugo Modules 引入。
- Hugo 版本以 `0.136.5` 为准，版本同时记录在 `hugoblox.yaml`、`netlify.toml` 和 `.github/workflows/publish.yaml`。
- CI 使用 Extended Hugo。
- Hugo 模块由 `go.mod` 和 `config/_default/module.yaml` 管理。
- Node.js 只用于构建后的 Pagefind 搜索索引，不要把 `node_modules` 或构建产物提交进仓库。
- 仓库没有单独的包管理脚本或单元测试套件。

本地修改前应优先确认 `hugo version`。本地 Hugo 版本与仓库锁定版本不一致时，优先使用 CI 的 `0.136.5 extended` 环境，避免因为版本差异引入模板或渲染变化。

## 目录职责

- `config/_default/`：站点配置。`hugo.yaml` 管理基础设置，`languages.yaml` 管理语言，`menus.yaml` 管理导航，`params.yaml` 管理主题参数，`module.yaml` 管理 Hugo Modules 和挂载。
- `content/_index.md`：首页 landing page，通过 HugoBlox sections 组合个人简介、研究介绍、论文、报告和新闻。
- `content/authors/admin/_index.md`：主作者资料，包括姓名、职位、机构、社交链接、研究兴趣、教育经历、工作经历、技能、语言和奖项。
- `content/publication/`：论文条目。通常每个条目使用一个目录，目录内放 `index.md` 和可选的 `featured.*` 图片。
- `content/project/`：研究项目条目。项目页面通常使用目录 bundle，外链通过 `external_link` 指定。
- `content/event/`：报告和活动。`content/event/example/` 是现有报告汇总页面示例。
- `content/post/`：新闻或个人动态，每篇文章通常使用目录 bundle，并可附 `featured.*` 图片。
- `content/teaching/`：课程主页，例如 `QFT`、`QFT2` 和 `QM`。课程主页可直接链接同目录下的 PDF、图片等资料。
- `content/course-materials/`：按课程组织的课程资料索引，目前有 `QM/lecture-notes`、`QM/assignments`、`QM/assignment-solutions` 和 `QM/related-codes`。
- `assets/media/`：由 Hugo/HugoBlox 处理的媒体资源，例如首页背景图和自定义图标。front matter 中的 `image.filename` 可以引用这里的文件。
- `static/`：按原路径直接发布的资源，包括 `css/custom.css`、`js/`、`images/`、`uploads/` 和直接链接的 PDF。
- `layouts/`：对 HugoBlox 默认模板的局部覆盖。当前包括 `baseof.html` 和 hook partials。
- `.github/workflows/publish.yaml`：GitHub Pages 正式构建和部署流程。
- `.github/workflows/import-publications.yml`：检测根目录 `publications.bib` 后自动导入论文并创建 PR。当前仓库没有这个 BibTeX 文件时，该流程不会导入内容。
- `netlify.toml`：保留的 Netlify 构建配置。当前主要发布路径是 GitHub Pages，但若启用 Netlify，要同步检查两套构建命令。

## 内容编辑约定

### 页面类型和 front matter

- 每个 Markdown 页面都要保留 YAML front matter，使用 `---` 包围。
- 首页、`experience.md` 和 `projects.md` 是 `type: landing` 页面，主要通过 `sections` 配置 HugoBlox blocks。
- 课程资料索引使用 `type: docs`，并设置 `math: true` 以启用数学公式渲染。
- 内容集合的 `_index.md` 控制列表页。不要随意删除其中的 `view`、`cascade`、`_build` 或 `cms_exclude`，这些字段会影响列表、面包屑和渲染行为。
- 修改作者资料时，保持 `content/authors/admin/` 这个用户名目录不变，因为首页和经历页通过 `username: admin` 引用它。
- 日期使用现有的 ISO 格式，例如 `2026-09-23`。新内容应填写准确日期，以便首页的 collection 按日期排序。
- 文章、论文、项目和课程页的 `title`、`summary`、`tags`、`image` 等字段要保持与同类页面一致。不要为了统一格式重写无关页面。

### 文件和链接

- 课程 PDF 放在对应课程资料目录，索引 Markdown 使用相对链接，例如 `assignment-01.pdf`。
- 课程主页的资料链接也使用相对路径，例如 `lecture-notes/`、`assignments/` 和 `assignment-solutions/`。
- 文件名和目录名区分大小写。已有路径包含空格、撇号和大小写混用时，不要仅为格式美化而重命名，否则可能破坏 URL 和 Markdown 链接。
- 新增图片时，先判断用途。主题或 front matter 处理的图片放在 `assets/media/`，需要原样通过 URL 访问的文件放在 `static/`。
- 新增课程资料时，同时更新相应的 `index.md` 链接清单。新增文章、项目或论文时，确认首页或对应 collection 的筛选条件能够展示它。
- 不要把 PDF、图片或其他二进制文件转成 Markdown。保留原始文件并在页面中提供清晰链接。

### TeX 文件

- `.tex` 只做必要修改，保留现有排版和宏包风格。
- 不要在公式外面添加 `\\boxed{}`、`\\fbox{}` 或其他边框，除非明确要求。
- TeX prose 中不要使用分号作为标点。LaTeX 或 TikZ 语法本身必需的分号可以保留。
- 图引用统一写作 `FIG.~\\ref{fig:example}`，不要写 `Fig.`。
- 每个 prose 段落保持在单行源码中。段落之间保留空行，命令、环境、公式、列表和表格继续按结构换行。
- 不要为了满足行宽而给无关段落重新断行，也不要使用 `\\` 或 `\\newline` 进行普通 prose 换行。

## 模板和前端定制

- `layouts/_default/baseof.html` 是站点基础壳层，负责加载主题 head、导航、主体、页脚，以及 body-end 的粒子背景脚本。修改前先确认是否能通过配置或 hook partial 完成。
- `layouts/partials/hooks/head-end/` 中的 partial 用于 head 尾部扩展。当前自定义了 `custom-style.html` 和 GitHub button 脚本。
- `layouts/partials/hooks/body-end/particles.html` 加载 `static/js/particles.js` 和 `static/js/app.js`。若修改粒子背景，需要同时检查 `static/css/custom.css` 中的层级、指针事件和链接可点击性。
- `static/css/custom.css` 对粒子 canvas 使用固定定位和 z-index，并显式恢复链接、按钮和作者卡片的交互。不要删除这些规则，除非已经在浏览器中验证交互不会被 canvas 遮挡。
- `config/_default/params.yaml` 当前强制深色主题并关闭主题切换。修改主题时保持单一的 `appearance` 配置块，避免重复键覆盖设置。
- 优先扩展现有 HugoBlox 配置、sections 和 hook。只有在主题配置无法满足需求时，才新增或修改 layout 覆盖。

## 本地开发和验证

推荐按以下顺序工作：

1. 修改内容、配置或资源，并检查相对链接和 front matter。
2. 使用仓库锁定的 Extended Hugo 构建：

   ```bash
   hugo --gc --minify --baseURL http://localhost:1313/
   ```

3. 需要交互检查时运行：

   ```bash
   hugo server -D
   ```

4. 如果生成成功，检查 `public/` 中的页面、资源和关键链接。`public/` 是构建产物，不要提交它。
5. 若修改 JavaScript、模板或 CSS，至少在浏览器中检查首页、一个内容详情页、导航链接和课程 PDF 链接。
6. 提交前运行：

   ```bash
   git diff --check
   git status --short
   ```

当前环境曾出现 Hugo 因找不到 `go` 可执行文件而无法加载 Hugo Modules 的情况。遇到同样错误时，先补齐 Go 和 Hugo Modules 环境，或直接使用与 CI 一致的构建环境，不要据此修改 `go.mod` 或删除模块配置。

## 仓库边界与维护提示

- QM 课程资料的源文件位于 `content/course-materials/QM/`，各资料索引通过 front matter 的 `url` 映射到 `/teaching/qm/...`，因此 `content/teaching/QM/index.md` 中的相对链接依赖这些显式 URL。修改 QM 路由时要同时检查 source path、`url` 和生成后的公开路径。
- 仓库曾包含多个 macOS `.DS_Store` 文件，现已清理并由根目录 `.gitignore` 忽略。不要重新提交这类文件。

## 部署和 GitHub Actions

- 推送到 `main` 或手动运行 `.github/workflows/publish.yaml` 会触发 GitHub Pages 发布。该流程使用 Hugo `0.136.5 extended`，调用 `hugo --minify --baseURL ...`，然后生成 Pagefind 索引并部署 `public/`。
- 正式部署会用 GitHub Pages action 提供的 base URL 覆盖 `config/_default/hugo.yaml` 中的站点地址。本地预览可以继续使用 localhost base URL，不要为了本地构建把生产地址改成临时地址。
- `netlify.toml` 使用 `hugo --gc --minify` 和 `npx pagefind`。如果将来切换或启用 Netlify，确认 Hugo 版本、base URL、Pagefind 参数和 GitHub Pages 流程保持一致。
- `updater-wip.yml` 只在仓库所有者为 `HugoBlox` 时运行，当前个人仓库不会依赖它自动更新。
- 正式部署由 `main` 触发。涉及配置、模板、菜单和资源路径的改动，合并前必须完成一次完整构建验证。

## 工作原则

- 先阅读相关文件和调用链，再动手修改。只改能直接支持当前请求的文件和行。
- 保持 HugoBlox 现有结构和命名风格，不为单次需求新增抽象、配置项或依赖。
- 不要猜测外部服务或部署行为。以仓库配置和 CI 日志为准，无法验证时明确说明。
- 不要提交密钥、个人访问令牌、临时构建目录、`public/` 或新的 `.DS_Store` 文件。
- 对不可逆操作、批量重命名和部署相关改动先明确影响范围。发现无关问题时记录并说明，不要顺手重构。
- 每个多步骤修改都要有验证结果。若本地无法构建，报告具体缺失条件和已完成的替代检查。
