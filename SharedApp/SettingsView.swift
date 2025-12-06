//
//  Setting.swift
//  huuhunokakeibo
//  設定TOP画面
//  各種設定画面へのリンクが貼ってある
//
//  Created by 高橋洸 on 2022/01/05.
//

import SwiftUI
import GoogleMobileAds

/* 設定TOP画面(妻夫共通) */
struct SettingsView: View {
    @EnvironmentObject var viewModel: ViewModel /* 課金関連クラスオブジェクト */
    @EnvironmentObject var pathMng: PathMng  /* ナビゲーションパス管理クラス */
    
    var body: some View {
        ZStack {
            VStack(alignment: .center, spacing: 10) {
                if PAY_STATUS != PayMode.NO_PAY_AD {
                    /* 広告/課金無効モードでない時のみ実施 */
                    if viewModel.userPurchases == false {
                        /* 無課金だったら広告表示 */
                        /*
                        AdMobView(kAdSizeBanner: adSizeFor(CGSize(width: 320, height: 50)))
                            .frame(width: 150, height: 60).padding()
                         */
                        Text("使ってみてよかったら課金お願いします。")
                        Text("広告消えます。")
                            .padding(.bottom, 10)
                        Button(action: {
                            viewModel.isShowProgress = true
                            viewModel.makePurchase()
                        }){
                            Text("Click!!")
                                .foregroundColor(Color.white)
                                .padding(.horizontal, 20)
                        }
                        .padding()
                        .background(Color.gray)
                        .cornerRadius(25)
                    }
                }
                /* 集計範囲設定画面へ遷移ボタン表示 */
                VStack {
                    Text(ScreenNames.settingsAggRange.toString)
                        .foregroundColor(Color.white)
                        .padding(15)
                }
                .frame(maxWidth: .infinity)
                .background(Color.gray)
                .cornerRadius(25)
                .padding(20)
                .onTapGesture {
                    /* 遷移前にナビゲーションパスに遷移先の画面IDと遷移先のViewをセット */
                    pathMng.pushPath(screenId: ScreenNames.settingsAggRange, nextView: SettingsAggRangeView())
                }
                /* 貯金給与設定画面へ遷移ボタン表示 */
                VStack {
                    Text(ScreenNames.settingsKyuuryou.toString)
                        .foregroundColor(Color.white)
                        .padding(15)
                }
                .frame(maxWidth: .infinity)
                .background(Color.gray)
                .cornerRadius(25)
                .padding(20)
                .onTapGesture {
                    /* 遷移前にナビゲーションパスに遷移先の画面IDと遷移先のViewをセット */
                    pathMng.pushPath(screenId: ScreenNames.settingsKyuuryou, nextView: SettingsKyuuryouView())
                }
                /* 固定費/変動費設定画面へ遷移ボタン表示 */
                VStack {
                    Text(ScreenNames.settingsAggfixedCost.toString)
                        .foregroundColor(Color.white)
                        .padding(15)
                }
                .frame(maxWidth: .infinity)
                .background(Color.gray)
                .cornerRadius(25)
                .padding(20)
                .onTapGesture {
                    /* 遷移前にナビゲーションパスに遷移先の画面IDと遷移先のViewをセット */
                    pathMng.pushPath(screenId: ScreenNames.settingsAggfixedCost, nextView: SettingsAggFixedCostView())
                }
            }
            .navigationBarBackButtonHidden(true)
            .navigationBarTitle(Text("\(pathMng.getScreenName())"), displayMode: .inline)
            .toolbar {
                /* ナビゲーションバー左 */
                ToolbarItem(placement: .navigationBarLeading){
                    if (pathMng.isMainTab() == false) {
                        /* メインタブ以外は戻りボタン表示 */
                        Button(action: {
                            LogMng.print("navTest push back \(pathMng.getScreenName())")
                            /* 1つ前の画面に戻る */
                            pathMng.popPath(count: 1)
                        }) {
                            Text("< \(pathMng.getPreScreenName())")
                                .foregroundColor(Color.white)
                                .font(.headline)
                        }
                    }
                }
            }
        }
    }
}
