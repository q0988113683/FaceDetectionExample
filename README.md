# Face Pose Verification (Feature first + Clean Architecture + MVVM)


架構說明
    •    本專案採用 Feature first + Clean Architecture 分層：UI 僅訂閱狀態，不直接接觸 Camera/ML Kit 細節。
技術選擇
    •    Google ML Kit Face Detection：因為比較少機會接觸臉部偵測的功能，感覺滿強大的
安裝指南
    •    環境需求
    •    Xcode 26、iOS 17+
    •    目前將所有檔案都推上repo，應該是不太需要下載其它類別庫，就可以直接安裝
使用說明
    •    第一次啟動會請求相機權限；授權成功後顯示相機預覽與指示圈，依畫面提示依序調整頭部方向，完成後顯示「驗證完成」。
效能分析
    •    主要延遲：相機幀擷取，目前固定在10FPS、ML Kit 推論、Combine 主緒回拋與 SwiftUI 重組；建議在背景序列 queue 配置 Session 並呼叫 startRunning，避免阻塞主緒。
已知限制
    •    低光、逆光或遮擋情境下，臉部偵測與 Euler 角可能不穩定
