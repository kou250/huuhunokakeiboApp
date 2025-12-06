//
//  SyuushiKyoutuu.swift
//  huuhunokakeibo
//  入力画面 共通処理
//  入力画面のメインの部分。カテゴリ/金額/誰の収支か等入出金情報の入力処理を記載。
//
//  Created by 高橋洸 on 2022/01/09.
//

import SwiftUI

struct SyuushiKyoutuu: View {
    @Binding var selectDate: Date /* 日付ピッカー用日付格納変数 */
    @Binding var memo: String /* memoテキストフィールド用memo格納変数 */
    @Binding var who: Int /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @Binding var isEditCategory: Bool /* 小カテゴリ画面が編集モードかどうかのフラグ */
    @Binding var toWho: Int /* 誰へ(妻、夫、妻共通、夫共通、共通) 振替の宛先 */
    @Binding var hurikaeToggle: Bool /* 振替トグル */
    @Binding var isEdit: Bool  /* 入力画面:false, 編集画面:true */
    var nyuusyutukinId: Int /* 編集画面用入出金ID */
    @State var syuushiType: Int /* 収支タイプ(支出：0, 収入：1) */
    var resultCategoryIdsTmp: SelectCategoryInfoTmp = SelectCategoryInfoTmp() /* カテゴリ画面で選択されたカテゴリ一時情報を格納 */
    @State var calcKeybordFlg: Bool = true /* 電卓表示フラグ */
    @State var favoriteFlg: Bool = false /* お気に入りフラグ */
    @State var isOverlayPresented = false /* お気に入り登録/解除成功ダイアログ表示フラグ */
    @State var toastText: String = "" /* お気に入り登録/解除成功ダイアログ用テキスト保持 */
    @State var selectDatePre: Date = Date() /* 変更前入出金日 */
    @State private var calendarId: UUID = UUID() /* 入出金日カレンダーID */
    @FocusState var keybordFocus: Bool /* メモのテキストフィールドフォーカスフラグ */
    @EnvironmentObject var calc: Calc /* 計算機関連オブジェクト */
    @EnvironmentObject var categoryInfo: SelectCategoryInfo /* カテゴリ情報保存変数 */
    @EnvironmentObject var secondCategoryIds: SelectSecondCategoryInfo /* サブカテゴリ情報保存変数 */
    @EnvironmentObject var pathMng: PathMng  /* ナビゲーションパス管理クラス */
    
    var body: some View {
        /* カテゴリ選択画面で使用、小さいカテゴリに遷移orカテゴリ選択 */
        /* 支出タブ選択時はfalse、収入タブ選択時はtrue */
        let selectViewFlgDefValue = syuushiType == 0 ? false : true
        ZStack(alignment: .top) {
            VStack {
                /* 振替トグルとお気に入りボタンの処理 */
                HStack {
                    Spacer()
                    if (syuushiType == 0) {
                        /* 支出タブの時は振替トグルを表示する */
                        Toggle(hurikaeToggle ? "振替する" : "振替しない", isOn: $hurikaeToggle)
                            .toggleStyle(NewToggleStyle(hurikaeToggle: $hurikaeToggle))
                            .padding(.horizontal)
                    }
                    if (isEdit == true) {
                        /* 編集モードの時の処理 */
                        /* お気に入りボタン */
                        Toggle(favoriteFlg ? "" : "", isOn: $favoriteFlg)
                            .toggleStyle(FavoriteToggleStyle(
                                onFavEntry: { () -> Void in
                                    /* お気に入り登録ボタン押下時の処理を記載 */
                                    let result = Favorite.addFavorite(syuushiType: syuushiType, nyuusyutukinId: nyuusyutukinId)
                                    if (result == true) {
                                        /* 登録成功したらToastを表示（0.7秒後に自動で非表示） */
                                        toastText = "お気に入り登録しました!!"
                                        withAnimation(.easeIn(duration: 0.1)) {
                                            isOverlayPresented = true
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                                            withAnimation(.easeOut(duration: 0.2)) {
                                                isOverlayPresented = false
                                            }
                                        }
                                    }
                                }, onFavCancel: { () -> Void in
                                    let result = Favorite.deleteFavorite(nyuusyutukinId: nyuusyutukinId)
                                    if (result == true) {
                                        /* 解除成功したらToastを表示（0.7秒後に自動で非表示） */
                                        toastText = "お気に入り解除しました!!"
                                        withAnimation(.easeIn(duration: 0.1)) {
                                            isOverlayPresented = true
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                                            withAnimation(.easeOut(duration: 0.2)) {
                                                isOverlayPresented = false
                                            }
                                        }
                                    }
                                }
                            ))
                            .padding(.trailing, 10)
                    }
                }
                HStack {
                    /* 電卓の計算結果等表示する部分 */
                    Text(getDisplayText(calc: calc))
                        .font(.system(size: 60))
                        .foregroundColor(.black)
                        .frame(minWidth: 0, idealWidth: 0, maxWidth: .infinity,
                               minHeight: 0, idealHeight: 70, maxHeight: 70,
                               alignment: .trailing)
                        .padding(EdgeInsets(top: 0, leading: 10, bottom: 0, trailing: 10))
                    Spacer()
                }
                if (hurikaeToggle == false) {
                    /* 振替でない時の処理 */
                    HStack {
                        /* メインカテゴリ選択画面へ */
                        HStack {
                            let categorySmall = CategorySmall.getById(id: categoryInfo.small_category_id)
                            let categoryLarge = CategoryLarge.getByIdWithType(id: categoryInfo.large_category_id, syuushiType: 1)
                            if (categorySmall.icon_name != "" && syuushiType == 0) {
                                Image(String(categorySmall.icon_name))
                                Text(String(categorySmall.category_name))
                            } else if (categoryLarge.icon_name != "" && syuushiType == 1) {
                                Image(String(categoryLarge.icon_name))
                                Text(String(categoryLarge.category_name))
                            } else {
                                Image("noimage")
                                Text("カテゴリ")
                            }
                        }
                        .onTapGesture {
                            /* 遷移前にナビゲーションパスに遷移先の画面IDと現在の画面名と遷移先のViewをセット */
                            pathMng.pushPath(screenId: ScreenNames.categoryLarge, nextView: CategoryLargeView(resultCategoryIdsTmp: resultCategoryIdsTmp, categoryType: 0, isEditCategory: $isEditCategory, syuushiType: $syuushiType, selectViewFlg: selectViewFlgDefValue))
                        }
                        .padding(.leading, 20)
                        .foregroundColor(Color.black)
                        /* サブカテゴリ選択画面へ */
                        HStack {
                            let secondCategorySmall = CategorySmall.getById(id: secondCategoryIds.small_category_id)
                            
                            let secondCategoryLarge = CategoryLarge.getByIdWithType(id: secondCategoryIds.large_category_id, syuushiType: 1)
                            if (secondCategorySmall.icon_name != "" && syuushiType == 0) {
                                Image(String(secondCategorySmall.icon_name))
                                Text(String(secondCategorySmall.category_name))
                            } else if (secondCategoryLarge.icon_name != "" && syuushiType == 1) {
                                Image(String(secondCategoryLarge.icon_name))
                                Text(String(secondCategoryLarge.category_name))
                            } else {
                                Image("noimage")
                                Text("サブカテゴリ(任意)")
                            }
                        }
                        .onTapGesture {
                            /* 遷移前にナビゲーションパスに遷移先の画面IDと現在の画面名と遷移先のViewをセット */
                            pathMng.pushPath(screenId: ScreenNames.categoryLarge, nextView: CategoryLargeView(resultCategoryIdsTmp: resultCategoryIdsTmp, categoryType: 1, isEditCategory: $isEditCategory, syuushiType: $syuushiType, selectViewFlg: selectViewFlgDefValue))
                        }
                        .padding(.leading, 20)
                        .foregroundColor(Color.black)
                        Spacer()
                    }
                } else {
                    /* 来月情報がない場合も中央の年月日を真ん中に表示させる為空のimageを設置(後でちゃんとしたロジックにする) */
                    Image("")
                        .resizable()
                        .frame(width: 30, height: 30, alignment: .center)
                        .padding(.bottom, 4)
                }
                HStack {
                    /* 日付選択 */
                    DatePicker("日付", selection: $selectDate, displayedComponents: .date)
                        .id(calendarId)
                        .environment(\.locale, Locale(identifier: "ja_JP"))
                        .frame(width: 170)
                        .padding(.leading, 20)
                        .onChange(of: selectDate, perform: { value in
                            LogMng.print("pickTest: selectDatePre=\(selectDatePre), selectDateNext=\(value)")
                            /* 変更前との差分を取得 */
                            let components = Calendar.current.dateComponents([.year, .month, .day], from: selectDatePre, to: value)
                            LogMng.print("pickTest: year:\(String(describing: components.year)), month:\(String(describing: components.month)), day:\(String(describing: components.day))")
                            /* 日時が変更されていなかったら何もしない */
                            guard components.day != 0 else {
                                LogMng.print("pickTest: カレンダー閉じる処理cancel")
                                /* 現在の値を変更前の値とする ※ここでも更新しないと年月変えた時ここしか通らなくなる */
                                selectDatePre = value
                                return
                            }
                            LogMng.print("pickTest: カレンダー閉じる処理実行")
                            /* 日時が変更されていたら以下の処理をする */
                            /* 現在の値を変更前の値とする */
                            selectDatePre = value
                            /* カレンダーID更新　※これをすることで日時を選択したら閉じる挙動になる */
                            calendarId = UUID()
                        })
                    Spacer()
                }
                HStack {
                    if (hurikaeToggle == false) {
                        /* 振替でない時は誰の入出金か選択させるピッカー表示 */
                        Text("誰の").padding(.leading, 20)
                        Picker(selection: $who, label: Text("誰の")) {
                            Text("未選択").tag(-1)
                            Text("妻").tag(0)
                            Text("夫").tag(1)
                            Text("共通(妻)").tag(2)
                            Text("共通(夫)").tag(3)
                        }
                        .frame(width: 100)
                        .accentColor(Color.black)
                        Spacer()
                    } else {
                        /* 振替時は誰から誰への入出金か選択させるピッカー表示 */
                        Text("誰から").padding(.leading, 20)
                        Picker(selection: $who, label: Text("誰から")) {
                            Text("未選択").tag(-1)
                            Text("妻").tag(0)
                            Text("夫").tag(1)
                            Text("共通(妻)").tag(2)
                            Text("共通(夫)").tag(3)
                        }
                        .frame(width: 100)
                        .accentColor(Color.black)
                        Text("誰へ").padding(.leading, 20)
                        Picker(selection: $toWho, label: Text("誰へ")) {
                            Text("未選択").tag(-1)
                            Text("妻").tag(0)
                            Text("夫").tag(1)
                            Text("共通(妻)").tag(2)
                            Text("共通(夫)").tag(3)
                        }
                        .frame(width: 100)
                        .accentColor(Color.black)
                        Spacer()
                    }
                }
                HStack(spacing: 20) {
                    /* メモ入力欄 */
                    Text("メモ").padding(.leading, 20)
                    TextField("memo(任意)", text: $memo)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(width: 200)
                        .focused(self.$keybordFocus)
                    Spacer()
                }
                Spacer()
                if (calcKeybordFlg == true) { /* 今は常時表示 */
                    /* 電卓表示 */
                    KeyboardView(calc: calc)
                        .padding(EdgeInsets(top: 0, leading: 0, bottom: 20, trailing: 0))
                }
            }
            .ignoresSafeArea()
            /* 登録成功ダイアログ表出 */
            if isOverlayPresented {
                ToastView(viewText: toastText)
            }
        }
        .contentShape(Rectangle()) /* 情報量少ない入出金で空白箇所多いケースの処置、空白箇所もタップ判定領域にする */
        .onTapGesture {
            /* 何もないところをタップした時の処理 */
            LogMng.print("tapTest Tap!")
            self.keybordFocus = false /* キーボードを非表示にする */
            //self.calcKeybordFlg = false /* 電卓を非表示にする */
        }
        .onAppear {
            LogMng.print("categorySelect: syuushiKyoutuu onAppear categoryInfoTmp{\(resultCategoryIdsTmp.large_category_id),\(resultCategoryIdsTmp.middle_category_id),\(resultCategoryIdsTmp.small_category_id)} categoryInfo{\(categoryInfo.large_category_id),\(categoryInfo.middle_category_id),\(categoryInfo.small_category_id)}")
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.nyuuryoku.toString) {
                let favId = Favorite.getById(nyuusyutukinId: nyuusyutukinId).id
                LogMng.print("favId \(favId)")
                favoriteFlg = favId > 0
            }
        }
    }
}

/* 電卓の計算結果をテキストで返す */
func getDisplayText(calc: Calc) -> String {
    var numStr = ""
    if (calc.middleNum == 0 && calc.fixNum != 0) {
        /* =以外のオペレータは入力中数値がなくても数値の後に表示する */
        let operate = calc.opePref == OperatorType.equal ? "" : " " + calc.opePref.rawValue
        numStr = "¥" + String(calc.fixNum) + operate
    } else if (calc.fixNum == 0) {
        let operate = calc.opePref == OperatorType.equal ? "" : " " + calc.opePref.rawValue
        numStr = "¥" + String(calc.middleNum) + operate
    } else {
        /* 入力中数値があれば計算確定数値+オペレータ+入力中数値を表示 */
        numStr = "¥" + String(calc.fixNum) + " " + calc.opePref.rawValue
        numStr = numStr + " " + String(calc.middleNum)
    }
    return numStr
}
