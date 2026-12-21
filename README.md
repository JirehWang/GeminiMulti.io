# GeminiMulti.io — Portable Antigravity Global Capabilities

可攜式 Antigravity 全域能力套件，包含對齊 `Codex Global` 的技能（`skills/`）、能力模組（`capabilities/`）、專責代理設定（`agents/`）、全域地圖（`global-agent-map/`）與治理規範（`GEMINI.md`）。

## 模型對標 (Carbon / Neon / Helium)
- **Carbon**（對標 `Astra`）：總控編排、意圖分類與契約治理
- **Neon**（對標 `Sol`）：高複雜度系統設計、深層推理與獨立驗收
- **Helium**（對標 `Terra / Luna`）：日常實作、中等複雜度開發、Targeted 重試與批次任務

## 另一台電腦落地步驟
1. **Clone 本儲存庫**至目標機器（例如 `D:\Geminig Global`）：
   ```powershell
   git clone https://github.com/JirehWang/GeminiMulti.io.git "D:\Geminig Global"
   ```
2. **初始化本機資安掃描器（`security-gate`）**：下載並以 SHA-256 校驗 `osv-scanner-2.8.0.exe`（不進 Git 儲存庫）：
   ```powershell
   powershell -ExecutionPolicy Bypass -File security-gate/bootstrap.ps1
   ```
3. **開啟 Antigravity IDE**：將該目錄加入工作區，IDE 會透過 `.agents/skills.json` 與 `GEMINI.md` 自動載入所有 `skills/` 與 `capabilities/`。
4. **（選用）啟用 `agy` CLI 跨模型派發**：
   - 確認已安裝並更新 `agy`（v1.5.16+，可執行 `agy update`）並完成登入。
   - 在 `~/.gemini/antigravity-cli/settings.json` 將落地目錄加入 `trustedWorkspaces`，並設定 `"permissions": { "allow": ["read_file(*)"] }`。
5. **執行靜態控制面與資安閘門驗證**：
   ```powershell
   python skills/validation-standards/scripts/validate_global_workflow.py
   python security-gate/test_gate.py
   ```
