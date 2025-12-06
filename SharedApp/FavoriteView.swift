//
//  FavoriteView.swift
//  huuhunokakeibo
//  お気に入り画面
//  入力画面から遷移可能。お気に入りの入出金一覧を表示。一覧選択で入力画面に戻り選択した入出金と同じ内容を自動入力
//  登録や削除も可能。
//
//  Created by kou on 2024/05/25.
//

import SwiftUI
import RealmSwift

/* お気に入り画面 */
struct FavoriteView: View {
    @State var syuushiType: Int /* 収支タイプ(支出：0, 収入：1) */
    @Binding var selectNyuusyutukinId: Int /* 選択された入出金ID返却用 */
    @State var nyuusyutukinIdArr: [Int] = Favorite.getNyuusyutukinIdArr(syuushiType: 0) /* お気に入り入出金配列 */
    @State var isEditDummy: Bool = false /* トグルボタンに必要なので用意したが使うのは下のeditMode */
    @Environment(\.editMode) private var editMode /* エディットモード制御用 */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        VStack {
            List {
                ForEach(Array(nyuusyutukinIdArr.enumerated()), id: \.element) { index, nyuusyutukinId in
                    HStack {
                        /* お気に入り入出金が押下された時の処理 */
                        if editMode?.wrappedValue.isEditing == true {
                            /* 編集モードの時の処理 */
                            DeleteFavoriteButtonView(nyuusyutukinId: nyuusyutukinId, favRank: (index + 1), nyuusyutukinIdArr: $nyuusyutukinIdArr, syuushiType: syuushiType)
                        }
                        HStack {
                            let nyuusyutukin = Nyuusyutukin.getById(id: nyuusyutukinId)
                            if syuushiType == 1 {
                                /* 「収入」のお気に入り表出時の処理 */
                                Text(WHO_STR_ARRAY[nyuusyutukin.who]) /* 妻、夫等日本語で誰の入出金か表出 */
                                VStack(alignment: .leading) {
                                    HStack {
                                        let categoryLarge = CategoryLarge.getById(id: nyuusyutukin.large_category_id)
                                        /* 対応するカテゴリアイコン表出 */
                                        Image(categoryLarge.icon_name)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 20.0, height: 20.0)
                                        /* 対応するカテゴリ名表出 */
                                        Text(categoryLarge.category_name).font(.body)
                                    }
                                    if (nyuusyutukin.second_large_category_id >= 0) {
                                        /* サブカテゴリも登録されている場合はサブカテゴリ情報も表出 */
                                        HStack {
                                            let categoryLarge = CategoryLarge.getById(id: nyuusyutukin.second_large_category_id)
                                            Image(categoryLarge.icon_name)
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 15.0, height: 15.0)
                                            Text(categoryLarge.category_name).font(.subheadline)
                                        }.padding(.leading, 5)
                                    }
                                    if (nyuusyutukin.memo.count > 0) {
                                        /* メモが登録されていたらメモも表出 */
                                        Text("\(nyuusyutukin.memo)").font(.caption)
                                    }
                                }
                            } else {
                                /* 「支出」のお気に入り表出時の処理 */
                                if nyuusyutukin.hurikae_flg == false {
                                    Text(WHO_STR_ARRAY[nyuusyutukin.who])
                                }
                                VStack(alignment: .leading) {
                                    if nyuusyutukin.hurikae_flg == true {
                                        HStack {
                                            Text("振替")
                                                .foregroundColor(.white)
                                                .padding(2)
                                        }
                                        .background(.gray)
                                        HStack {
                                            Text(WHO_STR_ARRAY[nyuusyutukin.who])
                                            Text("->")
                                            Text(WHO_STR_ARRAY[nyuusyutukin.to_who])
                                        }
                                    } else {
                                        HStack {
                                            let categorySmall = CategorySmall.getById(id: nyuusyutukin.small_category_id)
                                            /* 対応するカテゴリアイコン表出 */
                                            Image(categorySmall.icon_name)
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 20.0, height: 20.0)
                                            /* 対応するカテゴリ名表出 */
                                            Text(categorySmall.category_name).font(.body)
                                        }
                                        if (nyuusyutukin.second_small_category_id >= 0) {
                                            /* サブカテゴリも登録されている場合はサブカテゴリ情報も表出 */
                                            HStack {
                                                let categorySmall = CategorySmall.getById(id: nyuusyutukin.second_small_category_id)
                                                Image(categorySmall.icon_name)
                                                    .resizable()
                                                    .scaledToFit()
                                                    .frame(width: 15.0, height: 15.0)
                                                Text(categorySmall.category_name).font(.subheadline)
                                            }.padding(.leading, 5)
                                        }
                                    }
                                    if (nyuusyutukin.memo.count > 0) {
                                        /* メモが登録されていたらメモも表出 */
                                        Text("\(nyuusyutukin.memo)").font(.caption)
                                    }
                                }
                            }
                            Spacer()
                            Text("¥\(nyuusyutukin.nyuusyutukin)")
                        }
                        .contentShape(Rectangle()) /* 情報量少ない入出金で空白箇所多いケースの処置、空白箇所もタップ判定領域にする */
                        .onTapGesture {
                            /* お気に入り入出金が押下された時の処理 */
                            if editMode?.wrappedValue.isEditing == false {
                                /* お気に入り入出金が押下された時の処理 */
                                selectNyuusyutukinId = nyuusyutukinId
                                LogMng.print("navTest favLog listSelect: \(selectNyuusyutukinId)")
                                /* 1つ前の画面に戻る */
                                pathMng.popPath(count: 1)
                            }
                        }
                    }
                }
                .onMove(perform: moveRow)
                /* デフォルトのデザインがこのアプリに合わないので削除機能は自分で作る */
                //.onDelete(perform: removeRow)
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
            /* ナビゲーションバー右 */
            ToolbarItem(placement: .navigationBarTrailing){
                HStack {
                    /* 編集/選択 切り替えボタン */
                    MyEditButton()
                }
            }
        }
        .padding(10)
        .dialogDisplayable() /* ダイアログ表示view指定 */
        .onAppear {
            LogMng.print("onAp お気に入り")
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.favorite.toString) {
                nyuusyutukinIdArr = Favorite.getNyuusyutukinIdArr(syuushiType: syuushiType)
            }
            LogMng.print("onAp お気に入りend \(nyuusyutukinIdArr)")
        }
    }
    private func moveRow(from source: IndexSet, to destination: Int) {
        /* IndexSetだが先頭しか使わないのでnullチェックした上で変数に格納 */
        guard let sourceInt = source.first else {
          return
        }
        let destinationInt = (sourceInt < destination) ? (destination - 1) : destination
        /* 念の為不正値チェック */
        if (sourceInt < 0 || destinationInt < 0  || destinationInt >= nyuusyutukinIdArr.count || sourceInt >= nyuusyutukinIdArr.count) {
            return
        }
        /* DBのsortデータを更新 */
        let res = Favorite.editSortNo(fromId: nyuusyutukinIdArr[sourceInt], toId: nyuusyutukinIdArr[destinationInt])
        //LogMng.print("favTes: res:\(res)")
        //Favorite.allWithCostType(syuushiType: syuushiType).forEach { fav in
        //    LogMng.print("favTes: fav_item:\(fav.nyuusyutukin_id), \(fav.sort_no)")
        //}
        if res == true {
            /* DBのソート更新が出来たら配列も更新 */
            nyuusyutukinIdArr.move(fromOffsets: source, toOffset: destination)
        }
    }
    /* デフォルトのデザインがこのアプリに合わないので削除機能は自分で作る
     private func removeRow(from source: IndexSet) {
     nyuusyutukinIdArr.remove(atOffsets: source)
     }
     */
}

/* お気に入り削除ボタンVIEW 削除確認ダイアログは子ビューで呼び出す必要があるのでviewを分けた */
struct DeleteFavoriteButtonView: View {
    var nyuusyutukinId: Int /* お気に入り入出金ID */
    var favRank: Int /* お気にranking */
    @Binding var nyuusyutukinIdArr: [Int] /* お気に入り入出金配列 */
    var syuushiType: Int /* 収支タイプ(支出：0, 収入：1) */
    @Environment(\.showDialog) var showDialog
    @State var showAlertDelete = false  /* アラート表示フラグ(削除失敗時) */
    
    var body: some View {
        ZStack {
            Image("delete_100")
                .resizable()
                .scaledToFit()
                .frame(width: 20.0, height: 20.0)
        }
        .padding(.trailing, 5)
        .onTapGesture {
            showDialog(.init(title: "お気に入り削除確認", message: "本当に\(favRank)番目のお気に入りを削除しても大丈夫ですか？", confirmText: "削除する", cancelText: "Cancel"
                             , onConfirm: { () -> Void in
                /* 削除するボタンが押されたら削除処理を入れる */
                showAlertDelete = !Favorite.deleteFavorite(nyuusyutukinId: nyuusyutukinId)
                if (!showAlertDelete) {
                    /* 削除成功したら画面更新 */
                    nyuusyutukinIdArr = Favorite.getNyuusyutukinIdArr(syuushiType: syuushiType)
                }
            })
            )
            
        }
        /* 削除失敗したらアラート */
        .alert(isPresented: $showAlertDelete) {
            return Alert(title: Text("お気に入りを削除出来ませんでした"))
        }
    }
}
