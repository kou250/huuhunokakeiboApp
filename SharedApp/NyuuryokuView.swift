//
//  Nyuuryoku.swift
//  huuhunokakeibo
//  入力画面
//  入出金の入力TOP画面
//  新規追加、編集、削除、コピーなどの処理を記載。
//
//  Created by 高橋洸 on 2022/01/05.
//

import SwiftUI
import RealmSwift
import GoogleMobileAds

/* 入力画面 */
struct NyuuryokuView: View {
    @State var selectTag: Int = 1  /* 支出：1, 収入：2 */
    @State var selectDate = Date() /* 日付ピッカー用日付格納変数 */
    @State var memo = ""  /* memoテキストフィールド用memo格納変数 */
    @State var who = -1  /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @State var toWho = -1  /* 誰へ(妻、夫、妻共通、夫共通、共通) 振替の宛先 */
    @State var hurikaeToggle = false  /* 振替トグルボタン用振替on/off格納変数 */
    @State var isEdit: Bool  /* 入力画面:false, 編集画面:true */
    @State var nyuusyutukinId: Int /* 編集画面用入出金ID */
    var selectTab: ScreenNames  /* 戻るボタンで遷移前画面表示するのに使用 */
    @State var onceFlg = false  /* 編集画面時変数初期化を１度だけにする為のフラグ */
    @State var favNyuusyutukinId: Int = 0 /* お気に入り画面用入出金ID */
    @State var isEditCategory: Bool = false /* 小カテゴリ画面が編集モードかどうかのフラグ */
    @State var showAlert = false  /* アラート表示フラグ(保存失敗時) */
    @State var showAlertCopySuccess = false  /* アラート表示フラグ(コピー成功時 ※アラートでは無いが...) */
    @State var alertDetailText = ""  /* どの項目が未入力等詳細エラー情報を格納 */
    @EnvironmentObject var categoryInfo: SelectCategoryInfo  /* カテゴリ情報保存変数 */
    @EnvironmentObject var secondCategoryIds: SelectSecondCategoryInfo  /* サブカテゴリ情報保存変数 */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    @EnvironmentObject var calc: Calc /* 計算機関連オブジェクト */
    @EnvironmentObject var viewModel: ViewModel /* 課金関連クラスオブジェクト */
    @Environment(\.showDialog) var showDialog /* 確認ダイアログ */
    
    var body: some View {
        VStack {
            if PAY_STATUS != PayMode.NO_PAY_AD {
                /* 広告/課金無効モードでない時のみ実施 */
                if viewModel.userPurchases == false {
                    /* 無課金だったら広告表示 */
                   /* AdMobView(kAdSizeBanner: adSizeFor(CGSize(width: 320, height: 50)))
                        .frame(width: 150, height: 60).padding()
                    */
                }
            }
            /* タブ部分 */
            HStack {
                if selectTag == 1 {
                    Text("支出")
                        .onTapGesture {
                            selectTag = 1 // タップしたら自身をselectedに.
                        }
                        .foregroundColor(Color.black)
                    Text("収入")
                        .onTapGesture {
                            selectTag = 2 // タップしたら自身をselectedに.
                        }
                        .foregroundColor(Color.gray)
                } else {
                    Text("支出")
                        .onTapGesture {
                            selectTag = 1 // タップしたら自身をselectedに.
                        }
                        .foregroundColor(Color.gray)
                    Text("収入")
                        .onTapGesture {
                            selectTag = 2 // タップしたら自身をselectedに.
                        }
                        .foregroundColor(Color.black)
                }
            }
            .padding(10)
            Spacer()
            /* タブビュー */
            TabView(selection: $selectTag) {
                ShishituTabView(selectDate: $selectDate, memo: $memo, who: $who, isEditCategory: $isEditCategory, toWho: $toWho, hurikaeToggle: $hurikaeToggle, isEdit: $isEdit, nyuusyutukinId: nyuusyutukinId).tag(1)
                SyunyuuTabView(selectDate: $selectDate, memo: $memo, who: $who, isEditCategory: $isEditCategory, isEdit: $isEdit, nyuusyutukinId: nyuusyutukinId).tag(2)
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
        }
        .toolbar {
            /* ナビゲーションバー右 */
            if (isEdit == true) {
                /* コピーボタンと削除ボタンは編集時のみ表示 */
                ToolbarItem(placement: .navigationBarTrailing){
                    /* 削除ボタン表示 */
                    DeleteNyuusyutuiinButtonView(nyuusyutukinId: nyuusyutukinId)
                }
                ToolbarItem(placement: .navigationBarTrailing){
                    /* コピーボタン */
                    Button(action: {
                        isEdit = false /* 新規登録モードに切り替え */
                        showAlertCopySuccess = true /* コピー完了アラート表示フラグを立てる */
                        updateValue(nyuusyutukin: Nyuusyutukin.getById(id: nyuusyutukinId)) /* データ更新 日付を今日にする */
                    }) {
                        ZStack {
                            Image("copy_100")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 30.0, height: 30.0)
                            Text("コピー").font(.caption2)
                                .offset(y: 5.0)
                        }
                    }
                    .foregroundColor(Color.white).font(.title3)
                }
            } else {
                /* お気に入り選択ボタンは新規入力時のみ表示 */
                ToolbarItem(placement: .navigationBarTrailing){
                    /* お気に入り選択ボタン */
                    ZStack {
                        Image("favorite_select_100")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 30.0, height: 30.0)
                    }
                    .onTapGesture {
                        LogMng.print("navTest: お気に入りPUSH: \(favNyuusyutukinId)")
                        /* 遷移前にナビゲーションパスに遷移先の画面IDと現在の画面名と遷移先のViewをセット */
                        pathMng.pushPath(screenId: ScreenNames.favorite, nextView: FavoriteView(syuushiType: (selectTag - 1), selectNyuusyutukinId: $favNyuusyutukinId))
                    }
                }
                
            }
            /* ナビゲーションバー右 */
            ToolbarItem(placement: .navigationBarTrailing){
                /* 保存ボタン */
                Button(action: {
                    /* 電卓の=ボタンが使われていない場合は入力途中のものを入出金とする ※このケースがわりと多い */
                    let nyuusyutukin = calc.fixNum > 0 ? calc.fixNum : calc.middleNum                   /* 詳細エラー情報作成(振替モードかどうかで文言を変えている) */
                    if (hurikaeToggle == false) {
                        alertDetailText = categoryInfo.large_category_id < 0 ? "「カテゴリ」を選択して下さい" : ""
                        alertDetailText += who < 0 ? alertDetailText == "" ? "「誰の」を選択して下さい" : "\n「誰の」を選択して下さい" : ""
                        alertDetailText += nyuusyutukin <= 0 ? alertDetailText == "" ? "「金額」を入力して下さい" : "\n「金額」を入力して下さい" : ""
                    } else {
                        alertDetailText = who < 0 ? "「誰から」を選択して下さい" : ""
                        alertDetailText += toWho < 0 ? alertDetailText == "" ? "「誰へ」を選択して下さい" : "\n「誰へ」を選択して下さい" : ""
                        alertDetailText += nyuusyutukin <= 0 ? alertDetailText == "" ? "「金額」を入力して下さい" : "\n「金額」を入力して下さい" : ""
                    }
                    /* 支出、収入によって処理を分ける */
                    switch (selectTag) {
                    case 1:
                        LogMng.print("nyuusyutukin insert check id:\(nyuusyutukinId), large_category_id:\(categoryInfo.large_category_id), middle_category_id:\(categoryInfo.middle_category_id), small_category_id:\(categoryInfo.small_category_id), who:\(who),  date:\(selectDate),  nyuusyutukin:\(-1*nyuusyutukin),  memo:\(memo)")
                        if (isEdit == true) {
                            /* 入出金編集処理 */
                            showAlert = !Nyuusyutukin.editNyuusyutukin(id: nyuusyutukinId, large_category_id: categoryInfo.large_category_id, middle_category_id: categoryInfo.middle_category_id, small_category_id: categoryInfo.small_category_id, second_large_category_id: secondCategoryIds.large_category_id, second_middle_category_id: secondCategoryIds.middle_category_id, second_small_category_id: secondCategoryIds.small_category_id, categorySize: "small", syuushiType: (selectTag - 1), who: who, date: selectDate, nyuusyutukin: -1*nyuusyutukin, memo: memo, to_who: toWho, hurikae_flg: hurikaeToggle)
                            if (!showAlert) {
                                initValue()
                                pathMng.popPath(count: 1) /* １つ前の画面に戻る */
                            }
                        } else {
                            /* 入出金追加処理 */
                            showAlert = !Nyuusyutukin.addNyuusyutukin(large_category_id: categoryInfo.large_category_id, middle_category_id: categoryInfo.middle_category_id, small_category_id: categoryInfo.small_category_id, second_large_category_id: secondCategoryIds.large_category_id, second_middle_category_id: secondCategoryIds.middle_category_id, second_small_category_id: secondCategoryIds.small_category_id, categorySize: "small", syuushiType: (selectTag - 1), who: who, date: selectDate, nyuusyutukin: -1*nyuusyutukin, memo: memo, to_who: toWho, hurikae_flg: hurikaeToggle)
                            if (!showAlert) {
                                initValue()
                                pathMng.popPath(count: 1) /* １つ前の画面に戻る */
                            }
                        }
                    case 2:
                        LogMng.print("id:\(nyuusyutukinId), large_category_id:\(categoryInfo.large_category_id), middle_category_id:\(categoryInfo.middle_category_id), small_category_id:\(categoryInfo.small_category_id), who:\(who),  date:\(selectDate),  nyuusyutukin:\(nyuusyutukin),  memo:\(memo)")
                        if (isEdit == true) {
                            /* 入出金編集処理 */
                            showAlert = !Nyuusyutukin.editNyuusyutukin(id: nyuusyutukinId, large_category_id: categoryInfo.large_category_id, middle_category_id: categoryInfo.middle_category_id, small_category_id: categoryInfo.small_category_id, second_large_category_id: secondCategoryIds.large_category_id, second_middle_category_id: secondCategoryIds.middle_category_id, second_small_category_id: secondCategoryIds.small_category_id, categorySize: "large", syuushiType: (selectTag - 1), who: who, date: selectDate, nyuusyutukin: nyuusyutukin, memo: memo, to_who: toWho, hurikae_flg: hurikaeToggle)
                            if (!showAlert) {
                                initValue()
                                pathMng.popPath(count: 1) /* １つ前の画面に戻る */
                            }
                        } else {
                            /* 入出金追加処理 */
                            showAlert = !Nyuusyutukin.addNyuusyutukin(large_category_id: categoryInfo.large_category_id, middle_category_id: categoryInfo.middle_category_id, small_category_id: categoryInfo.small_category_id, second_large_category_id: secondCategoryIds.large_category_id, second_middle_category_id: secondCategoryIds.middle_category_id, second_small_category_id: secondCategoryIds.small_category_id, categorySize: "large", syuushiType: (selectTag - 1), who: who, date: selectDate, nyuusyutukin: nyuusyutukin, memo: memo, to_who: toWho, hurikae_flg: hurikaeToggle)
                            if (!showAlert) {
                                initValue()
                                pathMng.popPath(count: 1) /* １つ前の画面に戻る */
                            }
                        }
                    default:
                        LogMng.print(selectTag)
                    }
                }) {
                    ZStack {
                        Image("save_100")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 30.0, height: 30.0)
                        Text("保存").font(.caption2)
                            .offset(y: 5.0)
                    }
                }
                /* 入出金保存失敗したらアラートダイアログ表示 */
                .alert(isPresented: $showAlert) {
                    return Alert(title: Text("入出金を保存出来ませんでした"), message: Text(alertDetailText))
                }
                .foregroundColor(Color.white).font(.title3)
            }
        }
        .dialogDisplayable() /* ダイアログ表示view指定 */
        .navigationBarBackButtonHidden(true)
        .navigationBarTitle(Text("\(pathMng.getScreenName())"), displayMode: .inline)
        .toolbar {
            /* ナビゲーションバー左 */
            ToolbarItem(placement: .navigationBarLeading){
                Button(action: {
                    /* 1つ前の画面に戻る */
                    pathMng.popPath(count: 1)
                }) {
                    Text("< \(pathMng.getPreScreenName())")
                        .foregroundColor(Color.white)
                        .font(.headline)
                }
            }
        }
        /* 入出金コピー成功したらダイアログ表示(アラートでは無いが...) */
        /* 新規画面に切り替わりボタンが非表示になるからかここに置かないと動かなかった */
        .alert(isPresented: $showAlertCopySuccess) {
            return Alert(title: Text("コピー出来ました!"), message: Text("保存ボタンで新規登録出来ます。"))
        }
        .onAppear {
            LogMng.print("navTest: onAppear start")
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.nyuuryoku.toString) {
                if (isEdit == true && onceFlg == false) {
                    /* ゴミデータが残るので先に初期化処理 */
                    initValue()
                    /* 入出金情報更新 */
                    updateValue(nyuusyutukin: Nyuusyutukin.getById(id: nyuusyutukinId))
                    /* 遷移後の修正をリセットさせない為更新は1回にする */
                    onceFlg = true
                } else if (onceFlg == false) {
                    /* 初期化処理 */
                    initValue()
                    onceFlg = true
                }
                LogMng.print(categoryInfo.large_category_id)
                if favNyuusyutukinId > 0 {
                    /* お気に入り選択してきた後の処理 */
                    LogMng.print("navTest: fav back Nyuuryoku: \(favNyuusyutukinId)")
                    /* 入出金情報更新 */
                    updateValue(nyuusyutukin: Nyuusyutukin.getById(id: favNyuusyutukinId))
                    favNyuusyutukinId = 0 /* お気に入り反映させたらリセット */
                }
            }
            LogMng.print("navTest: onAppear end")
        }
    }
    /* 入出金情報等初期化 */
    func initValue() {
        calc.initCalc()
        categoryInfo.large_category_id = -1
        categoryInfo.middle_category_id = -1
        categoryInfo.small_category_id = -1
        secondCategoryIds.large_category_id = -1
        secondCategoryIds.middle_category_id = -1
        secondCategoryIds.small_category_id = -1
        selectDate = Date()
        memo = ""
        who = -1
        hurikaeToggle = false
    }
    /* 入出金情報更新 */
    func updateValue(nyuusyutukin: Nyuusyutukin) {
        LogMng.print(nyuusyutukin)
        memo = nyuusyutukin.memo
        who = nyuusyutukin.who
        toWho = nyuusyutukin.to_who
        hurikaeToggle = nyuusyutukin.hurikae_flg
        
        categoryInfo.large_category_id = nyuusyutukin.large_category_id
        categoryInfo.middle_category_id = nyuusyutukin.middle_category_id
        categoryInfo.small_category_id = nyuusyutukin.small_category_id
        secondCategoryIds.large_category_id = nyuusyutukin.second_large_category_id
        secondCategoryIds.middle_category_id = nyuusyutukin.second_middle_category_id
        secondCategoryIds.small_category_id = nyuusyutukin.second_small_category_id
        
        if isEdit == true {
            /* 編集画面 */
            selectDate = nyuusyutukin.date
            let syuushiType = nyuusyutukin.syuushi_type
            selectTag = syuushiType + 1
            
            if syuushiType == 0 {
                /* 入出金が支出の時 */
                calc.fixNum = -1 * nyuusyutukin.nyuusyutukin
                selectTag = 1
            }   else if syuushiType == 1 {
                /* 入出金が収入の時 */
                calc.fixNum = nyuusyutukin.nyuusyutukin
                selectTag = 2
            } else {
                LogMng.print(syuushiType)
            }
        } else {
            /* コピーやお気に入り選択 */
            selectDate = Date()
            selectTag = nyuusyutukin.syuushi_type + 1
        }
    }
}

/* 入出金削除ボタンVIEW 削除確認ダイアログは子ビューで呼び出す必要があるのでviewを分けた */
struct DeleteNyuusyutuiinButtonView: View {
    var nyuusyutukinId: Int /* 編集画面用入出金ID */
    @Environment(\.showDialog) var showDialog
    @State var showAlertDelete = false  /* アラート表示フラグ(削除失敗時) */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        Button(action: {
            showDialog(.init(title: "入出金削除確認", message: "本当に削除しても大丈夫ですか？", confirmText: "削除する", cancelText: "Cancel"
                , onConfirm: { () -> Void in
                    /* 削除するボタンが押されたら削除処理を入れる */
                    showAlertDelete = !Nyuusyutukin.deleteNyuusyutukin(id: nyuusyutukinId)
                    if (!showAlertDelete) {
                        /* 削除成功したら画面を閉じる */
                        pathMng.popPath(count: 1)
                    }
                })
            )
        }) {
            ZStack {
                Image("delete_100")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 30.0, height: 30.0)
                Text("削除").font(.caption2)
                    .offset(y: 6.0)
                    .foregroundColor(.white)
            }
        }
        /* 削除失敗したらアラート */
        .alert(isPresented: $showAlertDelete) {
            return Alert(title: Text("入出金を削除出来ませんでした"))
        }
    }
}
