# HumanitZ Windows 本地自架專屬伺服器指南

本倉庫集中整理了 **HumanitZ Dedicated Server（Windows 版）** 的安裝腳本、啟動／備份工具、`GameServerSettings.ini` 設定範本，以及突破內建 4 人上限的完整連線教學。

> 內建 Co-op 開房上限通常為 **4 人**；透過本指南的自架專屬伺服器（Dedicated Server），可將人數上限調整為 **4 人以上（預設 16 人，官方最高支援 24 人）**，並自由設定難度、物資與世界規則。

---

## 目錄結構

```text
humanitz-dedicated-server/
├── README.md                              # 本操作指南
├── .gitignore                             # 排除遊戲大檔、存檔與含密碼的設定檔
├── config/
│   └── GameServerSettings.ini.example     # 自訂伺服器參數範本（含中文說明）
└── scripts/
    ├── install_or_update.bat              # 透過 SteamCMD 下載／更新伺服端 (AppID: 2728330)
    ├── start_server.bat                   # 啟動專屬伺服器（自動偵測執行檔與開啟日誌）
    ├── open_firewall.ps1                  # 一鍵新增 Windows 防火牆 UDP 放行規則
    └── backup_saves.bat                   # 備份存檔與設定檔（建議更新或改設定前執行）
```

> `steamcmd/`、`server/`、`backups/` 及實際含密碼的 `GameServerSettings.ini` 已被 `.gitignore` 忽略，不會被提交到 GitHub。

---

## 一、硬體與前置需求

| 架設方式 | 建議記憶體 (RAM) | 備註 |
| --- | --- | --- |
| 獨立一台電腦純開伺服器 | **16 GB 以上** | 建議使用有線網路 |
| 同一台電腦「開服＋自己進遊戲玩」 | **32 GB 以上** | 伺服端＋遊戲主程式同時運行較吃記憶體 |

- **作業系統**：Windows 10 / Windows 11（或 Windows Server）
- **必要系統執行庫（若為乾淨新系統或備用機請先安裝）**：
  - Microsoft Visual C++ 可轉散發套件 (x64)
  - DirectX End-User Runtime（若目標機未安裝過 Steam 遊戲，缺少 DirectX / VC++ 元件會導致 `HumanitZServer.exe` 無法啟動）
- **Steam 帳號**：下載專屬伺服端**不需要額外買一份遊戲**（SteamCMD 使用匿名登入即可）
- **網路連接埠**：`7777`（UDP，主遊戲埠）、`27015`（UDP，Steam 查詢埠）

---

## 二、快速架設步驟

### 步驟 1：下載並安裝伺服端檔案

1. 將本 Repo Clone 或下載到你想放伺服器的路徑（建議路徑不要有中文或空白，例如 `C:\Humanitz-Dedicated-Server`）。
2. 下載 Valve 官方的 **SteamCMD**：<https://steamcdn-a.akamaihd.net/client/installer/steamcmd.zip>
3. 在專案根目錄建立 `steamcmd\` 資料夾，將 `steamcmd.exe` 解壓縮進去。
4. 雙擊執行 `scripts\install_or_update.bat`，腳本會自動匿名登入 SteamCMD 並下載 HumanitZ 專屬伺服端（App ID `2728330`）至 `server\` 資料夾。

*(替代方式：也可以直接在 Steam 收藏庫篩選「工具 (Tools)」→ 安裝 `HumanitZ Dedicated Server`，再把內容放到 `server\` 內。)*

---

### 步驟 2：第一次啟動（產生設定檔）

1. 雙擊執行 `scripts\start_server.bat`。
2. 腳本若偵測到 `server\HumanitZServer\GameServerSettings.ini` 尚未存在，會自動從官方附帶的 `REF_GameServerSettings.ini` 複製一份出來；待伺服器初始化完成後**關閉視窗**停止伺服器。
   > ⚠️ **重要提醒**：日後每次要修改 `GameServerSettings.ini` 前，都必須**先完全關閉伺服器**，否則修改可能會被伺服器關機寫回覆蓋或無法生效。

---

### 步驟 3：自訂人數上限與遊戲參數（`GameServerSettings.ini`）

1. 到 `server\HumanitZServer\` 底下查看設定檔路徑（官方最新版本自帶 `server\HumanitZServer\REF_GameServerSettings.ini` 範本；執行檔為 `server\HumanitZServer.exe`，並附帶 RCON 工具 `server\RCON_Utility\HMZ RCON.exe`）。
2. 將設定檔複製／編輯為 `server\HumanitZServer\GameServerSettings.ini`（若舊版環境則是 `server\TSSGame\Saved\Config\WindowsServer\GameServerSettings.ini`），並參考本倉庫的 [`config/GameServerSettings.ini.example`](config/GameServerSettings.ini.example) 修改以下關鍵欄位：
   - `ServerName="你的房間名稱"`（官方提醒：名稱請避免包含 `Official` 字樣）
   - `Password="房間密碼"`（建議設定，避免陌生人連入）
   - `AdminPass="管理員密碼"`（進入遊戲後可在聊天室輸入 `/adminaccess 管理員密碼` 取得管理權限）
   - `MaxPlayers=8`（**注意拼字為 `MaxPlayers` 複數**，設為你想要的人數，預設 16、最高 24）
   - 其他如 `PVP`、`PermaDeath`、`OnDeath`（`0`～`3`）、`StartingSeason`、`DayDur`、`NightDur` 等參數可依團隊喜好調整。
3. 存檔後重新執行 `scripts\start_server.bat`。

---

### 步驟 4：網路設定（讓 4 位以上朋友連進來）

#### 1. Windows 防火牆放行
以**系統管理員身分**開啟 PowerShell，切換到專案目錄後執行：
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\open_firewall.ps1
```
（會自動建立 `7777` 與 `27015` 的 UDP 輸入允許規則。）

#### 2. 路由器開埠（Port Forwarding）
登入家裡路由器管理後台，將以下 **UDP** 連接埠轉發至架設伺服器電腦的區網 IP（可於 CMD 執行 `ipconfig` 查詢 `192.168.x.x`）：
- **外部 / 內部連接埠 `7777`（協定：UDP）**
- **外部 / 內部連接埠 `27015`（協定：UDP）**

> 💡 **如果家裡是電信商虛擬 IP（CGNAT）或無法設定路由器開埠怎麼辦？**  
> 可以讓房主與所有朋友一起安裝免費虛擬區網工具（如 **Tailscale**、**ZeroTier** 或 **Radmin VPN**），全部加入同一個虛擬區網後，朋友就能直接輸入你在該虛擬區網中的 IP 連線（格式：`虛擬區網IP:7777`），不需動到路由器。

---

### 步驟 5：進入遊戲連線

- **如果你是「同一台電腦」開服＋自己玩**：
  1. 啟動 HumanitZ → **Play** → **Multiplayer**。
  2. 點選畫面右下角的 **Direct Connect（IP 直連）**。
  3. 輸入 **`127.0.0.1:7777`** 與設定好的密碼即可連入（可避開路由器 Loopback 問題）。
- **遠端朋友加入方式**：
  1. **方法 A（列表搜尋）**：**Multiplayer → Find Server**，在右側 Filters 搜尋 `ServerName` 後點 **Join**（建議順手點愛心加入 Favorites）。
  2. **方法 B（IP 直連）**：右下角 **Direct Connect** 輸入 `房主公網IP:7777`（或虛擬區網 IP:7777）＋ 密碼。

---

## 三、日常維護：更新與備份

- **備份存檔與設定**：建議每次遊戲改版更新或調整設定前，先關閉伺服器並執行 `scripts\backup_saves.bat`，會在 `backups\` 下建立以時間戳記命名的備份資料夾。
- **更新伺服器版本**：HumanitZ 遊戲主程式有更新時，伺服端必須同步更新才能連線（否則會出現 Version Mismatch）。請先關閉伺服器、執行一次備份，再執行 `scripts\install_or_update.bat`。

---

## 四、常見問題排查

1. **朋友搜尋不到伺服器，或連線逾時（Timeout）**：
   - 確認伺服器終端機已經顯示 `Session created!`。
   - 確認路由器 Port Forwarding 指向的區網 IP 與目前電腦 IP 一致，且協定選擇的是 **UDP**（不是只有 TCP）。
   - 若不確定家中是否有實體公網 IP，先用 Tailscale / ZeroTier 測試直連最能快速排除路由器問題。
2. **進不去房間 / 提示版本不符**：
   - 請關閉伺服器後執行 `scripts\install_or_update.bat`，並請所有玩家確認 Steam 遊戲主程式皆已更新到最新版。
3. **修改設定檔後沒有生效**：
   - 確認不是在伺服器運行中編輯 `GameServerSettings.ini`；務必**先關服 → 改檔存檔 → 再重開**，並確認編輯的是實際被讀取的路徑而非 `REF_GameServerSettings.ini`。
