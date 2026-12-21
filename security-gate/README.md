# 全域開發與發布檢查

## 新機初始化（下載並校驗 OSV-Scanner）

在另一台電腦 clone 後，執行以下指令即可自動從 Google 官方 GitHub Releases 下載 `osv-scanner-2.8.0.exe` 並校驗 SHA-256：

```powershell
powershell -ExecutionPolicy Bypass -File security-gate/bootstrap.ps1
```

## 套件與威脅情報

提交依賴變更後，從專案執行 `python -I "D:/Geminig Global/security-gate/gate.py" scan`。可在 init 前使用。scan 只評估依賴與已登記的公開漏洞，發布仍須執行 check。check 和既有 pre-push 發布條件會自動執行相同檢查。一般開發分支不會逐次連網。

- OSV-Scanner 2.8.0 Windows amd64 以 SHA-256 校驗。從目標 Git 提交讀取明列的鎖檔和 requirements，不執行套件安裝。支援清單見 intelligence.py 的 LOCKS。以每個檔案獨立掃描，停用額外的遞迴依賴解析。請提供包含間接依賴的完整鎖檔。requirements 的引用檔需先展開。核對 scans 的檔案、版本與 packages 數量。未識別格式、子模組、映像檔、未鎖定或省略的依賴要另行查證。沒有掃描檔案也不代表沒有漏洞。缺少對應鎖檔或複雜 requirements 的警告須以 dependencyReview 填入補充驗證紀錄。
- 公開網路查詢可能傳送套件名稱、版本和生態系至 OSV，FIRST 收到 CVE 編號，CISA 提供完整 KEV 目錄。機密專案先確認資料傳送規則。僅查本機快取時使用 scan --offline。check 和發布 hook 會在缺少有效快取時連網。
- 每個新公告都要審查。findings 使用公告 ID 或 CVE 作為 id。自訂 ID 可用 cves 字串陣列列出別名。仍命中時保留 open，記錄真實 CVSS 向量與證據。若 KEV 命中，mitigation 必須記錄已驗證的緩解措施或不受影響的判定依據。單有核准不能解除 KEV 阻擋。修正套件後重新提交與複驗。
- priority 先列 KEV，再依 EPSS 機率遞減排列。EPSS 的 date 是資料日，v5 依 FIRST 公告標示為預期模型，API 未逐筆回報模型。null 表示未知。EPSS 缺值或失敗不調低嚴重度，也不單獨阻擋。OSV 或必要的 KEV 無法取得時阻擋。無 CVE 的自製程式仍須人工審查。
- cache-v1 存放套件公告、KEV 及 EPSS，依 UTC 日期在當日首次需要時更新。鎖檔內容或查詢批次改變會重新取得。逾日資料不再採用。快取與報告皆依賴本機檔案權限。資料來源為 [OSV](https://google.github.io/osv-scanner/usage/)、[CISA KEV](https://www.cisa.gov/known-exploited-vulnerabilities-catalog) 和 [FIRST](https://www.first.org/epss/data)。

全域目錄下可執行 `python -I security-gate/live_test.py` 使用公開測試資料驗證服務與快取。範例中的分數和審查欄位僅用於測試流程。

## 發布證據

開發時先標明範圍、資料流、信任邊界與風險。對變更做程式審查、機密與依賴檢查、適用的負向測試。修復後依原始 ID 複驗。發布時對完整提交與實際部署環境確認證據，包含未變更部分仍適用的證據。確認工作樹與發布內容相符。未驗證的範圍維持 unknown。

在專案根目錄、完成提交後執行以下指令。init 只建立一次，後續更新同一份檔案。

```powershell
python -I "D:/Geminig Global/security-gate/gate.py" init
python -I "D:/Geminig Global/security-gate/gate.py" check
```

在兩個指令之間填寫 init 印出的本機 JSON，存於 Git 共用目錄 security-reviews/<commit>.json。禁止將原始機密放入報告。CI 可使用受信任的獨立安裝與受保護審查產物，執行 check <report.json>。退出碼 0 放行、1 政策阻擋、其他錯誤也停止發布。

- scope 填專案類別、目標環境、測試範圍與排除理由。author 填作者。涉及授權、金流、敏感資料、資安與重大影響保留 highRisk=true，review 填不同人的 reviewer 與 evidence。只有完成全部適用檢查且工具正常時才填 coverage=complete 和 checksPassed=true。
- areas 每項填 status 為 pass、fail、na 或 unknown。evidence 填測試或審查紀錄位置、結果、適用的 ASVS 5.0.0 條號或不適用理由。全項有證據且符合才 pass。Web/API 依 reference 章節選取適用要求，Supabase 另查 RLS 與角色隔離。離線工具檢查檔案、輸入、子程序及權限，無網路時可說明排除。這是章節對照，沒有宣稱 ASVS 認證。
- access 20、data 15、input 15、dependencies 15、network 10、config 10、logging 5、verification 10。分數為通過權重除以適用權重乘 100。驗證必須通過。A+ ≥95、A ≥90、B ≥80、C ≥70、D <70。B 須有 conditional 核准，C/D 阻擋。
- findings 每筆填 id、vector（完整 CVSS:4.0 基礎向量）、status（open 或 fixed）、evidence（位置、可信度、影響、修復與追蹤紀錄）。fixed 必填 retest。未確認項目保留不完整覆蓋。High ≥7 須有獨立審查及該筆 exception，Critical ≥9 一律阻擋未修復項目。Medium 和 Low 追蹤處理。
- conditional 和 exception 均為含 owner、reason、expires（YYYY-MM-DD，當天有效）的物件。記錄真實核准人及核准紀錄，人工確認身分、時效與環境。工具驗證資料結構及分數，無法驗證陳述真偽或自動發現漏洞。

本機 Git pre-push 依遠端目標檢查 release/* 分支和以 v1.2、1.2、release- 或 release/ 等格式開頭的標籤。一般分支與刪除略過評分。覆寫 hooksPath、跳過 hook、遠端網頁操作或其他機器均可能繞過本機檢查。部署端須另設必跑的 CI。保留既有版本報告，備份為 pre-push.original。

使用離線 cvss 3.6 wheel（內含授權，SHA-256 固定於 gate.py）。在全域目錄執行 python security-gate/test_gate.py --installed 以暫存 Git 儲存庫驗證已安裝的 hook。
