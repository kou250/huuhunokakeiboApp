//
//  SettingsKyuuryouView.swift
//  huuhunokakeibo
//  貯蓄/給与設定画面(妻夫共通)
//  貯蓄額と給与額を設定する画面
//
//  Created by kou on 2022/05/21.
//

import SwiftUI

/* 貯蓄/給与設定画面(妻夫共通) */
struct SettingsKyuuryouView: View {
    @State var who: Int = 1 /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @State var saveAmountText: String = "" /* 月の貯金額 textfieldで使用 */
    @State var kyuuryouText: String = "" /* 給料 textfieldで使用 */
    @State var viewTypeText: String = "" /* 登録成功ダイアログ用テキスト保持(貯金額or給料) */
    @State var isOverlayPresented = false /* 登録成功ダイアログ表示フラグ */
    @State var nowAmount: Int = 0 /* 現在の貯金額 */
    @State var nowKyuuryou: Int = -1 /* 現在の給料 */
    @EnvironmentObject var pathMng: PathMng  /* ナビゲーションパス管理クラス */
    
    var body: some View {
        /* 誰かタブ部分 */
        HStack {
            if who == 1 {
                Text("妻")
                    .onTapGesture {
                        who = 1 // タップしたら自身をselectedに.
                        /* 貯金額、給料、現在設定されている貯金額、現在設定されているの給料等を更新 */
                        updateValue()
                    }
                    .foregroundColor(Color.black)
                    .padding(.trailing, 10)
                Text("夫")
                    .onTapGesture {
                        who = 2 // タップしたら自身をselectedに.
                        /* 貯金額、給料、現在設定されている貯金額、現在設定されているの給料等を更新 */
                        updateValue()
                    }
                    .foregroundColor(Color.gray)
            } else {
                Text("妻")
                    .onTapGesture {
                        who = 1 // タップしたら自身をselectedに.
                        /* 貯金額、給料、現在設定されている貯金額、現在設定されているの給料等を更新 */
                        updateValue()
                    }
                    .foregroundColor(Color.gray)
                    .padding(.trailing, 10)
                Text("夫")
                    .onTapGesture {
                        who = 2 // タップしたら自身をselectedに.
                        /* 貯金額、給料、現在設定されている貯金額、現在設定されているの給料等を更新 */
                        updateValue()
                    }
                    .foregroundColor(Color.black)
            }
        }
        .padding(.top, 10)
        ZStack {
            List {
                /* 貯金額、給料でセクションを分ける */
                Section {
                    HStack {
                        Text("貯金額:")
                        VStack(alignment: .leading) {
                            /* 貯金額入力テキストフィールド */
                            TextField("月の貯金額", text: $saveAmountText)
                                .keyboardType(.numberPad)
                                .padding(.trailing, 10)
                                .frame(width: 180, height: 30, alignment: .center)
                                .background(Color.white)
                            /* 現在設定されている貯金額 */
                            Text("¥\(nowAmount)")
                        }
                        VStack {
                            Text("更新")
                                .onTapGesture {
                                    /* キーボードを非表示にする処理 */
                                    UIApplication.shared.endEditing()
                                    /* 貯金額を更新 */
                                    let result = false//Config.updateSaivingsAmount(who: who, amountText: saveAmountText)
                                    if result == false {
                                        /* 更新失敗したらログだけ出して何もしない */
                                        LogMng.print("失敗")
                                    } else {
                                        /* 更新成功したら現在の貯金額を更新する */
                                        if (who == 1) {
                                            nowAmount = 0//Config.getConfig().savings_amount_wife
                                        } else {
                                            nowAmount = 0//Config.getConfig().savings_amount_husband
                                        }
                                        /* 成功ダイアログに表示する文字列を登録 */
                                        viewTypeText = "貯金額"
                                        /* ポップアップ表示（1秒後に自動で非表示）*/
                                        withAnimation(.easeIn(duration: 0.2)) {
                                            isOverlayPresented = true
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                            withAnimation(.easeOut(duration: 0.1)) {
                                                isOverlayPresented = false
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(Color.black, lineWidth: 2)
                                )
                        }
                    }.listRowBackground(Color(.systemGray4))
                }
                Section {
                    HStack {
                        Text("　給料:")
                        VStack(alignment: .leading) {
                            TextField("手取り", text: $kyuuryouText)
                                .keyboardType(.numberPad)
                                .padding(.trailing, 10)
                                .frame(width: 180, height: 30, alignment: .center)
                                .background(Color.white)
                            Text(nowKyuuryou < 0 ? "" : "¥\(nowKyuuryou)")
                        }
                        VStack {
                            Text("更新")
                                .onTapGesture {
                                    /* キーボードを非表示にする処理 */
                                    UIApplication.shared.endEditing()
                                    /* 給与額を更新 */
                                    let result = false//Config.updateKyuuryou(who: who, kyuuryouText: kyuuryouText)
                                    if result == false {
                                        /* 更新失敗したらログだけ出して何もしない */
                                        LogMng.print("失敗")
                                    } else {
                                        /* 更新成功したら現在の貯金額を更新する */
                                        if (who == 1) {
                                            nowKyuuryou = 0// Config.getConfig().kyuuryou_wife
                                        } else {
                                            nowKyuuryou = 0// Config.getConfig().kyuuryou_husband
                                        }
                                        /* 成功ダイアログに表示する文字列を登録 */
                                        viewTypeText = "給料"
                                        /* ポップアップ表示（1秒後に自動で非表示）*/
                                        withAnimation(.easeIn(duration: 0.2)) {
                                            isOverlayPresented = true
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                            withAnimation(.easeOut(duration: 0.1)) {
                                                isOverlayPresented = false
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(Color.black, lineWidth: 2)
                                )
                        }
                    }.listRowBackground(Color(.systemGray4))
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
            .onAppear() {
                /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
                if (pathMng.getScreenName() == ScreenNames.settingsKyuuryou.toString) {
                    /* 貯金額、給料、現在設定されている貯金額、現在設定されているの給料等を更新 */
                    updateValue()
                }
            }
            /* 更新成功したら成功ダイアログ表示 */
            if isOverlayPresented {
                ToastView(viewText: viewTypeText+"を更新しました!")
            }
        }
    }
    /* 固定費/変動費リストを更新 */
    private func updateValue() {
        /* 貯金額、給料、現在設定されている貯金額、現在設定されているの給料等初期化 */
       /* if (who == 1) {
            saveAmountText = "\(Config.getConfig().savings_amount_wife)"
            nowAmount = Config.getConfig().savings_amount_wife
            kyuuryouText = "\(Config.getConfig().kyuuryou_wife)"
            nowKyuuryou = Config.getConfig().kyuuryou_wife
        } else {
            saveAmountText = "\(Config.getConfig().savings_amount_husband)"
            nowAmount = Config.getConfig().savings_amount_husband
            kyuuryouText = "\(Config.getConfig().kyuuryou_husband)"
            nowKyuuryou = Config.getConfig().kyuuryou_husband
        }*/
    }
}
