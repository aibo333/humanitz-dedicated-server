# HumanitZ Windows 本地自架專屬伺服器指南

本倉庫集中整理了 **HumanitZ Dedicated Server（Windows 版）** 的安裝腳本、啟動／備份工具、`GameServerSettings.ini` 設定範本，以及突破內建 4 人上限的完整啟動與連線教學。

> 內建 Co-op 開房實務上限為 **4 人**；透過本倉庫的自架專屬伺服器（Dedicated Server），可將人數上限調整為 **4 人以上（預設 16 人，官方最高支援 24 人）**，並自由客製化難度、物資倍率與世界規則。

---

## 目錄

- [目錄結構](#目錄結構)
- [前置需求與環境檢查](#前置需求與環境檢查)
- [完整啟動教學（Step-by-Step）](#完整啟動教學step-by-step)
  - [Step 0：取得本專案到 Windows 電腦](#step-0取得本專案到-windows-電腦)
  - [Step 1：安裝 SteamCMD 並下載伺服端檔案](#step-1安裝-steamcmd-並下載伺服端檔案)
  - [Step 2：初始化並自訂伺服器規則（突破 4 人上限）](#step-2初始化並自訂伺服器規則突破-4-人上限)
  - [Step 3：放行 Windows 防火牆與設定網路連線](#step-3放行-windows-防火牆與設定網路連線)
  - [Step 4：正式啟動伺服器](#step-4正式啟動伺服器)
  - [Step 5：房主與朋友進入遊戲連線](#step-5房主與朋友進入遊戲連線)
  - [Step 6：遊戲內管理員權限與 RCON 工具](#step-6遊戲內管理員權限與-rcon-工具)
- [進階：將舊的單人／Co-op 存檔搬進專屬伺服器](#進階將舊的單人co-op-存檔搬進專屬伺服器)
- [日常維護：安全關服、備份與更新](#日常維護安全關服備份與更新)
- [常見問題排查（FAQ）](#常見問題排查faq)

---

## 目錄結構

```text
humanitz-dedicated-server/
├── README.md                              # 本操作指南與啟動教學
├── .gitattributes                         # 確保 Windows Checkout 時批次檔維持 CRLF 換行
├── .gitignore                             # 排除遊戲大檔、存檔與含密碼的設定檔
├── .github/workflows/verify-windows.yml   # Windows 環境 CI 驗證工作流
├── config/
│   └── GameServerSettings.ini.example     # 自訂伺服器參數範本（依 v39 官方設定校準）
└── scripts/
    ├── install_or_update.bat              # 透過 SteamCMD 下載／更新伺服端 (AppID: 2728330)
    ├── start_server.bat                   # 啟動專屬伺服器（自動初始化設定檔與開啟日誌）
    ├── open_firewall.ps1                  # 一鍵新增 Windows 防火牆 UDP 放行規則
    └── backup_saves.bat                   # 備份存檔與設定檔（建議更新或改設定前執行）
```

> `steamcmd/`、`server/`、`backups/` 及實際含密碼的 `GameServerSettings.ini` 已被 `.gitignore` 忽略，不會被提交到 GitHub。

---

## 前置需求與環境檢查

| 架設方式 | 建議記憶體 (RAM) | 備註 |
| --- | --- | --- |
| 獨立一台電腦純開伺服器 | **16 GB 以上** | 建議使用有線網路 |
| 同一台電腦「開服＋自己進遊戲玩」 | **32 GB 以上** | 伺服端＋遊戲主程式同時運行較吃記憶體 |

- **作業系統**：Windows 10 / Windows 11（或 Windows Server）
- **必要系統執行庫（若為乾淨新系統或備用機請先安裝）**：
  - **Microsoft Visual C++ 2015–2022 可轉散發套件 (x64)**
  - **DirectX End-User Runtime**
  - *(若該台電腦平常就有透過 Steam 玩 3D 遊戲，通常已自動安裝好；若是剛重灌的備用主機，務必先補裝這兩項，否則 `HumanitZServer.exe` 啟動時會因缺 DLL 而失敗或無回應。)*
- **Steam 帳號**：下載專屬伺服端**不需要額外買一份遊戲**（SteamCMD 使用匿名登入即可）
- **網路連接埠**：`7777`（UDP，主遊戲埠）、`27015`（UDP，Steam 查詢埠）

---

## 完整啟動教學（Step-by-Step）

### Step 0：取得本專案到 Windows 電腦

建議把專案放在**純英文、無空白**的路徑（例如 `C:\Humanitz-Dedicated-Server`）：

```powershell
git clone https://github.com/aibo333/humanitz-dedicated-server.git C:\Humanitz-Dedicated-Server
```
*(若沒有安裝 Git，也可以直接在 GitHub 網頁點 `Code → Download ZIP` 解壓縮到 `C:\Humanitz-Dedicated-Server`。)*

---

### Step 1：安裝 SteamCMD 並下載伺服端檔案

1. 下載 Valve 官方的 **SteamCMD**：
   <https://steamcdn-a.akamaihd.net/client/installer/steamcmd.zip>
2. 在專案目錄內建立 `steamcmd\` 資料夾（例如 `C:\Humanitz-Dedicated-Server\steamcmd\`），把壓縮檔裡的 **`steamcmd.exe`** 解壓縮進去。
3. 確認路徑長這樣：
   ```text
   C:\Humanitz-Dedicated-Server\steamcmd\steamcmd.exe
   ```
4. **雙擊執行 `scripts\install_or_update.bat`**：
   - 腳本會自動以匿名身分登入 SteamCMD，並下載 **HumanitZ Dedicated Server（AppID: `2728330`）** 到 `server\` 資料夾（約 1.3～1.5 GB）。
   - **首次執行正常現象**：剛解壓縮的 `steamcmd.exe` 第一次執行時會先自動下載更新自己（可能會閃出一次錯誤訊息），腳本已內建**自動重試一次**，請耐心等待直到畫面出現：
     ```text
     Success! App '2728330' fully installed.
     [3/3] 完成！伺服端檔案已安裝／更新至 "..."
     ```
   - 看到完成訊息後，按任意鍵關閉視窗。

*(替代方式：若你已經透過 Steam 用戶端的「工具 (Tools)」安裝過 `HumanitZ Dedicated Server`，也可直接把伺服端檔案複製到 `server\` 資料夾中。)*

---

### Step 2：初始化並自訂伺服器規則（突破 4 人上限）

下載完成後，主要檔案位於：
- 伺服端主執行檔：`server\HumanitZServer.exe`
- 官方預設設定範本：`server\HumanitZServer\REF_GameServerSettings.ini`
- 實際讀取的設定檔：`server\HumanitZServer\GameServerSettings.ini`（初次安裝時尚未存在）

#### 產生與編輯 `GameServerSettings.ini`
1. 你可以直接執行一次 `scripts\start_server.bat`（腳本會自動從 `REF_GameServerSettings.ini` 複製一份建立 `GameServerSettings.ini`，並預先把 `MaxPlayers` 改為 `8`）並等它初始化後關閉；**或直接手動複製**：
   - 複製 `server\HumanitZServer\REF_GameServerSettings.ini` → 同目錄改名為 `GameServerSettings.ini`
   - 或直接複製本倉庫整理好的中文註解範本 [`config/GameServerSettings.ini.example`](config/GameServerSettings.ini.example)（已預先設好 `MaxPlayers=8`）到 `server\HumanitZServer\GameServerSettings.ini`
2. 用記事本（或 VS Code）打開 `server\HumanitZServer\GameServerSettings.ini`，依需求修改常用設定：

| 參數 | 建議值（親友團參考） | 說明 |
| --- | --- | --- |
| `ServerName` | `"My HumanitZ Server"` | 列表顯示名稱（**避免包含 `Official` 字樣**） |
| `Password` | `"你的房間密碼"` | 強烈建議設定密碼，防止陌生人連入 |
| `AdminPass` | `"管理員密碼"` | 進遊戲後輸入 `/adminaccess 密碼` 取得管理權限 |
| `MaxPlayers` | `8`（預設 `16`，最高 `24`） | **突破 4 人上限的關鍵參數**（注意拼字為複數 `MaxPlayers`） |
| `SearchID` | `"HumanitZ_Dedicated"` | 保持預設即可；若修改，玩家搜尋時需填寫相同 `SearchID` |
| `PVP` | `false` | `false` = 純合作 PvE；`true` = 開啟 PvP 與玩家容器／車輛互動 |
| `PermaDeath` | `false` | `true` = 死亡後角色永久刪除須重建 |
| `OnDeath` | `2` | `0`=不掉物、`1`=掉背包與手持武器、`2`=加掉口袋、`3`=全身裝備掉光 |
| `FreezeTime` | `true` | 伺服器無人在線時時間暫停（非常適合親友團各自上下線） |
| `DayDur` / `NightDur` | `40` / `20` | 白天與夜晚長度（單位：真實分鐘） |

3. **修改完務必存檔並關閉文字編輯器**。
   > ⚠️ **重要原則**：日後每次要修改 `GameServerSettings.ini` 前，都必須**先完全關閉伺服器**，再改檔存檔、最後重新開服；若在開服狀態下修改，設定不會生效或可能在關服時被覆蓋。

---

### Step 3：放行 Windows 防火牆與設定網路連線

要讓自己以外的朋友連進來，必須完成「防火牆放行」與「外網可達設定」：

#### 1. 放行 Windows 防火牆（必做）
1. 按下 `Win` 鍵搜尋 `PowerShell`，對著 **Windows PowerShell** 點右鍵 → **以系統管理員身分執行**。
2. 切換到專案目錄並執行放行腳本：
   ```powershell
   cd C:\Humanitz-Dedicated-Server
   powershell -ExecutionPolicy Bypass -File .\scripts\open_firewall.ps1
   ```
3. 成功後會顯示已建立 `HumanitZ-Dedicated-Server-UDP` 規則，放行 UDP `7777` 與 `27015`。

#### 2. 讓遠端朋友連進來的網路設定（依家中網路環境二選一）

- **方案 A：路由器開埠 / Port Forwarding（最推薦，有實體公網 IP 時使用）**
  1. 在 Windows 開啟 CMD，執行 `ipconfig` 記下這台電腦的 **IPv4 位址**（例如 `192.168.1.100`）。
  2. 登入家裡路由器管理後台（通常為 `192.168.1.1` 或 `192.168.0.1`）：
     - 建議先將該台電腦的 MAC 位址設為**固定區網 IP（DHCP Reservation）**，避免重開機後內網 IP 跑掉。
     - 到 **Port Forwarding（通訊埠轉發 / 虛擬伺服器）** 新增兩條規則指向該內網 IP：
       - 外部埠 `7777` → 內部埠 `7777`（協定選 **UDP**）
       - 外部埠 `27015` → 內部埠 `27015`（協定選 **UDP**）
  3. 到瀏覽器查詢「What is my IP」記下你家的**公網 IP**，等開服後給朋友直連備用。

- **方案 B：使用虛擬區網（沒有實體公網 IP / CGNAT / 租屋處無法改路由器時使用）**
  1. 如果設定好 Port Forwarding 朋友仍然完全連不到，常見原因是電信商配發虛擬 IP（CGNAT）或上層還有社區／房東路由器。
  2. 這時只需請房主與所有朋友都安裝免費工具（如 **Tailscale**、**ZeroTier** 或 **Radmin VPN**）並連進同一個虛擬網路。
  3. 朋友連線時直接輸入你在該虛擬區網中的 IP（例如 `100.x.x.x:7777`），不需調整任何路由器設定。

---

### Step 4：正式啟動伺服器

1. 雙擊執行 **`scripts\start_server.bat`**。
2. 畫面會顯示啟動資訊並呼叫 `HumanitZServer.exe -log -port=7777 -queryport=27015`，同時開啟專屬伺服器的運行日誌視窗。
3. 耐心等待地圖與世界載入完成（初次開服依電腦規格約需數十秒～1 分多鐘），當日誌出現準備完成／`Session created` 等監聽訊息後，伺服器即正式對外開放。
4. **請保持該黑框／日誌視窗開啟**（關掉視窗等於關閉伺服器）。

---

### Step 5：房主與朋友進入遊戲連線

| 玩家身分 | 建議連線方式 | 輸入位址／操作 |
| --- | --- | --- |
| **房主自己（同一台電腦開服＋遊玩）** | **Direct Connect（IP 直連）** | 主選單 `Play → Multiplayer` → 右下角 `Direct Connect` 輸入 **`127.0.0.1:7777`** ＋ 密碼（可避開路由器 Loopback 問題） |
| **同家裡／區網內的朋友** | **Direct Connect（IP 直連）** | 輸入 **`房主內網IP:7777`**（例如 `192.168.1.100:7777`）＋ 密碼 |
| **遠端朋友（方法 A：列表搜尋）** | **Find Server** | `Multiplayer → Find Server` → 右側 Filters 搜尋你的 `ServerName`（若有改 `SearchID` 須一併填寫）→ 點 **Join**（建議順手點愛心加進 Favorites） |
| **遠端朋友（方法 B：IP 直連）** | **Direct Connect（IP 直連）** | 右下角 `Direct Connect` 輸入 **`房主公網IP:7777`**（或虛擬區網 IP:7777）＋ 密碼 |

---

### Step 6：遊戲內管理員權限與 RCON 工具

- **遊戲內啟用管理員**：進入伺服器後按 `Enter` 開啟聊天室，輸入：
  ```text
  /adminaccess 你的AdminPass密碼
  ```
  即可使用管理員指令（例如踢人、調整天氣／時間、公告等）。
- **RCON 遠端管理（選用）**：伺服端資料夾內附帶官方工具 `server\RCON_Utility\HMZ RCON.exe`。若想在遊戲外管理伺服器，可在 `GameServerSettings.ini` 設定：
  ```ini
  RCONEnabled=true
  RConPort=8888
  RCONPass="強密碼"
  ```
  *(注意：RCON 使用 **TCP** 埠 `8888`；若只在本機使用不需對外開埠，以免增加安全風險。)*

---

## 進階：將舊的單人／Co-op 存檔搬進專屬伺服器

如果你和朋友之前已經在 4 人 Co-op 房玩了一段進度，想把世界搬進這個專屬伺服器繼續玩：

1. 先完全關閉遊戲與專屬伺服器。
2. 到原本房主電腦的本機存檔資料夾尋找對應世界存檔（通常位於 `%LOCALAPPDATA%\HumanitZ\Saved\SaveGames\`，不同版本可能位於 `SaveList\` 下）。
3. 複製該世界存檔到專屬伺服器對應的 `Saved\SaveGames\` 目錄（建議先執行一次 `scripts\backup_saves.bat` 備份）。
4. 確認 `GameServerSettings.ini` 中的 `SaveName="..."` 與該存檔名稱一致後，重新啟動 `scripts\start_server.bat`。

---

## 日常維護：安全關服、備份與更新

1. **安全關服**：建議所有玩家先登出遊戲，等待一次自動存檔（預設 `SaveIntervalSec=300` 秒）後，再於伺服器主控台按 `Ctrl + C` 或關閉視窗。
2. **備份存檔與設定**：雙擊執行 **`scripts\backup_saves.bat`**，會在 `backups\YYYY-MM-DD_HHMMSS\` 建立完整備份（涵蓋 `Saved\` 與 `GameServerSettings.ini`）。
3. **更新伺服器版本**：每次 Steam 上的 HumanitZ 遊戲主程式更新時，伺服端必須同步更新才能連線。順序為：**關閉伺服器 → 執行 `scripts\backup_saves.bat` → 執行 `scripts\install_or_update.bat` → 重新啟動 `scripts\start_server.bat`**。

---

## 常見問題排查（FAQ）

1. **雙擊 `HumanitZServer.exe` 或 `start_server.bat` 秒閃退／跳出缺少 DLL 錯誤**
   - 請補齊 **Microsoft Visual C++ 2015–2022 Redistributable (x64)** 與 **DirectX End-User Runtime**。
2. **朋友在伺服器列表搜尋不到房間，或連線逾時（Timeout）**
   - 確認伺服器視窗仍開著且已初始化完成。
   - 確認 `ServerName` 沒有包含 `Official` 字樣，且若修改過 `SearchID`，朋友端搜尋時也要填相同 `SearchID`。
   - 確認 Windows 防火牆已執行 `open_firewall.ps1`，路由器 Port Forwarding 的協定為 **UDP**（`7777` 與 `27015`）。
   - 若仍連不到，請用 Tailscale / ZeroTier 測試 `虛擬IP:7777` 直連，可立刻確認是否為家裡 CGNAT／雙層路由器阻擋。
3. **進不去房間／提示版本不符（Version Mismatch）**
   - 請先關服並執行 `scripts\install_or_update.bat`，並確認所有玩家的 Steam 遊戲主程式皆已更新至最新版本。
4. **修改 `GameServerSettings.ini` 後參數沒生效**
   - 確認編輯的是 `server\HumanitZServer\GameServerSettings.ini`（而不是範本檔 `REF_GameServerSettings.ini`），且修改時伺服器必須是完全關閉狀態。
