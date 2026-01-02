# To-Do-List-IOS26

iOS 17 待辦清單 App，使用 Realm 持久化與 ChameleonFramework 動態配色，支援分類與搜尋。

![image](https://github.com/appfromapexxx/To-Do-List-IOS26/blob/main/1.png)
![image](https://github.com/appfromapexxx/To-Do-List-IOS26/blob/main/2.png)

## 特色

- 分類與項目分層管理，可新增/刪除/勾選完成。
- 依分類自動生成對比度良好的配色，列表行有漸層。
- 內建搜尋，可即時篩選待辦事項。
- 本地端資料保存（Realm），離線可用。

## 技術棧

- Swift 5、iOS 17+
- UIKit + Storyboard
- RealmSwift
- ChameleonFramework
- CocoaPods 管理依賴

## 環境需求

- macOS 與 Xcode 15+（對應 iOS 17 SDK）
- CocoaPods：`brew install cocoapods`（或 `sudo gem install cocoapods`）

## 安裝與啟動

```bash
git clone <repo-url>
cd To-Do-List-IOS14-main   # 專案根目錄
pod install
open To-Do-List-IOS26.xcworkspace
```

在 Xcode 選擇 iOS 17+ 模擬器或實機，Build & Run。

## 專案結構（主要）

- `To-Do-List-IOS26/Controller/`：分類與待辦列表控制器。
- `To-Do-List-IOS26/Model/`：Realm 資料模型。
- `To-Do-List-IOS26/View/`：Storyboard。
- `Supporting Files/`：資源與設定。

## 隱私說明

- App 目前不會連網，也未串接外部 API。
- 使用 Realm 將資料儲存在裝置本地；卸載 App 即移除資料。
- 專案中未放置任何密鑰或憑證；如要新增服務，請使用環境變數或私密設定檔避免硬編碼。
