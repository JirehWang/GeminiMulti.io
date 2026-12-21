# Antigravity Workspace Configuration & Architecture

## Workspace Overview
- **Workspace Root**: `.`
- **Customization Root**: `.agents/`
- **Skills Directory**: `skills/` (Registered via `.agents/skills.json`)
- **Capabilities Directory**: `capabilities/` (Registered via `.agents/skills.json` and `capabilities/registry.json`)
- **Agents Topology Directory**: `agents/` and `global-agent-map/`
- **Rules Directory**: `rules/` and `GEMINI.md`

---

## 1. Core Model & Execution Policy (模型對標與執行原則)
- **Antigravity 模型對標 (Model Role Mapping)**：
  - **Carbon**（對標 `Astra`）：總控編排、意圖分類、邊界設定與契約治理。
  - **Neon**（對標 `Sol`）：高複雜度系統設計、深層推理與獨立驗收（不自審）。
  - **Helium**（對標 `Terra / Luna`）：日常實作、中等複雜度開發、Targeted 重試與高效率／批次任務。
- **執行期模型原則 (Runtime Active Model & CLI Dispatch)**：
  - 一般對話預設沿用使用者在 IDE 當前選定的模型（`inherit`）。
  - 需要精準指定模型角色與推理深度（`Carbon / Neon / Helium` × `low / medium / high`）時，依 [antigravity-model-routing/SKILL.md](skills/antigravity-model-routing/SKILL.md) 透過 `agy --print --model <slug> --effort <low|medium|high>` 派發獨立子任務；若 `agy` 尚未登入授權則安全降級為原生 `invoke_subagent` 並標註建議檔位。
- **證據驅動驗收 (Evidence-based Verification)**：
  - 任務完工聲明必須伴隨具體客觀證據（單元測試通過、編譯輸出、Diff 比對、Visual QA 截圖等），杜絕無證據的自審完成。

---

## 2. 3-Tier Development & Verification Workflow (3 級任務開發與驗證流程)

| 任務等級 (Tier) | 適用場景 | 開發流程 (Dev Flow) | 驗證流程 (Verification Flow) |
| :--- | :--- | :--- | :--- |
| **1. Fast-Track (輕量級)** | 簡易問答、文字排版、格式調整、單行/小範圍確定性修改 | **直接聚焦修改/回答**<br>不撰寫多階段計畫，快速交付 | **基礎正誤檢查**<br>Sanity Check、語法/排版確認 |
| **2. Standard (標準級)** | 一般功能新增、單模組 Bug 修復、單一功能重構 | **領域專屬角色直接實作**<br>由 `code-worker`、`frontend-visual` 或 `doc-ops` 進行針對性修改 | **客觀證據驗證**<br>單元測試、編譯通過、Diff 審查 (`verification-before-completion`) |
| **3. Governed (治理級)** | 多模組跨系統、架構重構、合規分析、高風險安全變更 | **計畫驅動實作**<br>由 `supervisor-agent` + `writing-plans` 制定實作計畫與可觀測驗收標準，獲取確認後推進 | **完整獨立驗收**<br>全套測試驗證、多面向 Review、安全/合規閘門確認 |

---

## 3. Specialized Agent Roles & Topology (8 Core Agents)
- **code-worker**: Everyday coding, light edits, TDD, plan execution, worktrees, release wrap-up (`agents/code-worker.toml`).
- **architect-deep**: System architecture, API contracts, multi-agent design, planning, prompt/skill authoring (`agents/architect-deep.toml`).
- **debug-reviewer**: Systematic debugging, code review, plan-vs-actual oversight, independent verification (`agents/debug-reviewer.toml`).
- **frontend-visual**: UI/UX polish, modern web guidance, GSAP, visual QA, creative/brand assets (`agents/frontend-visual.toml`).
- **security-auditor**: Security audits, exploitability review, third-party skill/MCP trust screening (`agents/security-auditor.toml`).
- **doc-ops**: Office documents, Excel workbooks, PPT layout reasoning, PDF reading (`agents/doc-ops.toml`).
- **extractor**: Multi-tier web scraping (`web-scraper`), email/MIME extraction, PDF extraction (`agents/extractor.toml`).
- **compliance-deep**: Regulatory lookup, customer-control comparison, compliance audits (`agents/compliance-deep.toml`).

---

## 4. Core Capability Modules
1. **Architecture Review** (`capabilities/architecture-review/`): 實質程式碼變更與重大設計之 0–10 分架構影響分流、重用檢查、Goldfish 唯讀審查與凍結驗收條件。
2. **RoHS PDF Analysis** (`capabilities/rohs-pdf-analysis/`): PDF report parsing, OCR, substance limits verification, and audit workbook generation.
3. **Git & GitHub** (`capabilities/git-github/`): Git workflows, branch lifecycle, commit management, PR verification.
4. **Bible Devotional** (`capabilities/bible-devotional/`): Exegesis, theological bridge, spiritual formation, discussion questions, slide composer.
5. **Regulatory Comparison** (`capabilities/regulatory-comparison/`): Multi-jurisdiction regulatory lookup, gap analysis.
6. **Mail Requirements** (`capabilities/mail-requirements/`): `.msg` and conflict-minerals requirement parsing, supplier email template generation.

---

## 5. Operational Guidelines
- All file paths and tool invocations must resolve directly within `.` without external legacy dependencies.
- All tasks adhere strictly to the 3-Tier Workflow and Unified Active Model policy.
- **UI Mode Split (展示型 vs. 操作型 UI)**：
  - **簡報／提案展示用（Presentation / Demo UI）**：以 10 秒一眼看懂與視覺焦點為優先，畫面精簡、去除多餘狀態控制項與防呆細節，聚焦核心展示路徑。
  - **部門日常實作使用（Operational / Daily-Use UI）**：以長期操作穩定度為優先，保留偏好的視覺質感（如明亮立體卡片）同時強制落實對齊線、主次按鈕分層、語意警示色、原生 `<dialog>`（`Esc` 關閉與焦點回歸）、`tabular-nums` 及完整 **Empty / Loading / Error / 防重複送出** 狀態。
- **Security & Release Gate (資安掃描與發布閘門)**：
  - 軟體依賴變更提交後，執行 `python -I "D:/Geminig Global/security-gate/gate.py" scan`（OSV 2.8.0 + CISA KEV + FIRST EPSS），檢視漏洞與缺漏覆蓋並優先處理 KEV / EPSS。
  - 任何正式發布、部署或公開釋出前，依 [security-gate/README.md](security-gate/README.md) 與 [security-scan-contract/SKILL.md](skills/security-scan-contract/SKILL.md) 執行 `python -I "D:/Geminig Global/security-gate/gate.py" check`（ASVS 5.0.0 + CVSS 4.0 + 高風險獨立審查），任何失敗、缺證據或未驗證控制一律阻擋放行。
- Machine/company-specific operational rules (untracked by Git) live in `GEMINI.local.md` when present.
