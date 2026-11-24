---
name: antigravity-model-routing
description: Simplified task tier routing. Applies the currently selected model uniformly across all tasks without manual model upgrading or downgrading.
---

# Simplified Task Routing & Active Model Policy

All tasks uniformly use the **currently selected model** in the active session (no model switching, upgrading, or downgrading required).

Workflows are differentiated solely by **Task Tier** (Development & Verification Process):

---

## 1. Task Tiers Overview

| 任務等級 (Tier) | 適用場景 | 開發流程 (Dev Flow) | 驗證流程 (Verification Flow) |
| :--- | :--- | :--- | :--- |
| **Fast-Track (輕量級)** | 簡易問答、文字排版、格式調整、單行/小範圍確定性修改 | 直接聚焦修改或回答，不需撰寫多階段計畫 | 基礎正誤檢查 (Sanity Check / 格式確認) |
| **Standard (標準級)** | 一般功能新增、單模組 Bug 修復、單一功能重構 | 領域角色實作 (`code-worker` / `frontend-visual` / `doc-ops`) + 針對性修改 | 測試與產出比對 (單元測試 / 編譯通過 / Diff 審查 / `verification-before-completion`) |
| **Governed (治理級)** | 多模組跨系統、架構重構、合規/法規分析、高風險安全變更 | 制定實作計畫 (Implementation Plan / 驗收標準) -> 逐步實作與里程碑推進 | 完整獨立驗證 (全套測試驗證 / 多面向 Review / 客觀證據確認) |

---

## 2. 核心原則 (Core Policy)

1. **單一模型貫穿 (Unified Model)**：
   * 所有任務、子流程與檢查一律直接套用使用者在 IDE 當前選定的模型。
   * 不做任何動態模型切換、升級或降級提示。

2. **流程精準適配 (Tier-driven Workflow)**：
   * 根據任務複雜度自動匹配對應的開發與驗證深度。
   * 小任務快速交付，大任務落實計畫與客觀證據驗收。

---

## 3. Codex ↔ Antigravity 模型角色對標與 `low / medium / high` 細部分配

在與 `D:\Codex Global` 能力對齊或派發子任務時，依以下對標表決定目標模型與推理深度（`--effort`）：

| Codex 模型角色 | Antigravity 對應模型 | `low` 適用任務 | `medium`（預設）適用任務 | `high` 適用任務 |
| :--- | :--- | :--- | :--- | :--- |
| **Astra** | **Carbon** | 簡單意圖分類、狀態回報、輕量問答 | 一般任務路由、契約與邊界制定 | 複雜跨模組治理、多方契約評估 |
| **Sol** | **Neon** | 純格式／完整性檢查（不得用於實質驗收） | 高複雜度技術分析與設計起草、窄範圍低風險驗收 | **預設獨立驗收**、深度系統架構設計、疑難除錯與安全／合規審查 |
| **Terra / Luna** | **Hydrogen** | 機械式修改、明確格式輸出、批次抽取（含 RoHS） | 一般功能實作、單模組修 Bug、前置資料準備 | 跨檔案實作、修複雜測試、失敗後的針對性重試 |

---

## 4. `agy` CLI 精準派發規範 (CLI Sub-Task Dispatch)

當任務需要精準切換模型（Carbon / Neon / Hydrogen）與推理深度（`low / medium / high / xhigh`）時，透過本機 `agy` CLI（已驗證 v1.5.16）以獨立非互動式子行程派發：

```python
subprocess.run(
    ["agy", "--model", "<resolved-model-slug>", "--output-format", "text", f"--print={prompt}"],
    stdin=subprocess.DEVNULL, capture_output=True, text=True
)
```

1. **已驗證的 CLI Model Slugs**（由 `cmd /c "agy models < NUL"` 取得）：
   * **Carbon**：`gemini-4-carbon-low`、`gemini-4-carbon-medium`、`gemini-4-carbon-high`
   * **Neon**：`gemini-4-neon-low`、`gemini-4-neon-medium`、`gemini-4-neon-high`、`gemini-4-neon-xhigh`
   * **Hydrogen**：`gemini-4-hydrogen-low`、`gemini-4-hydrogen-medium`、`gemini-4-hydrogen-high`、`gemini-4-hydrogen-xhigh`
2. **Windows 無介面執行規範**：在 Windows 終端機非互動式呼叫 `agy` 時，務必加上 `< NUL` 關閉標準輸入以避免等待輸入而卡住；若需讓子任務直接讀取工作區檔案，需在 `~/.gemini\antigravity-cli\settings.json` 設定 `trustedWorkspaces` / `permissions.allow`（或依任務授權使用 `--dangerously-skip-permissions`）。
3. **安全降級原則**：若 `agy` CLI 執行失敗或權限受阻，自動降級為原生 `invoke_subagent`（`inherit`）執行，並在回覆中明確標註原訂的目標模型與建議 `effort` 檔位。
