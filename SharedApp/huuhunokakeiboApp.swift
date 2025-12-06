//
//  huuhunokakeiboApp.swift
//  huuhunokakeibo
//  最初に呼ばれるファイル 共通変数等はここで設定
//
//  Created by 高橋洸 on 2022/01/25.
//

import SwiftUI

@main
struct huuhunokakeiboApp: App {    
    var body: some Scene {
        WindowGroup {
            /* 共有変数の設定 */
            ContentView().environmentObject(SelectCategoryInfo()).environmentObject(SelectSecondCategoryInfo())
                .environmentObject(ViewModel())
                .environmentObject(TabState())
                .environmentObject(PathMng())
                .environmentObject(Calc())
        }
    }
}
