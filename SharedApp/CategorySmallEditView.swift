//
//  CategorySmallEditView.swift
//  huuhunokakeibo
//  小カテゴリ編集画面
//  カテゴリ名やどの大/中カテゴリにぶら下がるか等を変更出来る
//
//  Created by 高橋洸 on 2022/04/01.
//

import SwiftUI
import RealmSwift

/* カテゴリ編集画面 */
struct CategorySmallEditView: View {
    var resultCategoryIdsTmp: SelectCategoryInfoTmp  /* カテゴリID一時保存変数 */
    var categoryType: Int  /* メインカテゴリ: 0, サブカテゴリ: 1 */
    @State var categoryText: String = ""  /* 小カテゴリ名テキストエディタの文字列保管用変数 */
    @State var categoryLargeId: Int = 0  /* 大カテゴリピッカー用のID保管用変数 */
    @State var categoryMiddleId: Int = 0  /* 中カテゴリピッカー用のID保管用変数 */
    @State var largeCategoryList = CategoryLarge.allWithType(syuushiType: 0)  /* 大カテゴリリスト保管用 */
    @State var middleCategoryList = CategoryMiddle.all()  /* 中カテゴリリスト保管用 */
    @State var showAlert = false  /* アラート表示フラグ */
    @State var onceFlg = false /* 1度だけしかしたくない処理用フラグ */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        VStack(alignment: .center, spacing: 10) {
            Text("カテゴリを選択してください。")
            HStack {
                /* 大カテゴリピッカー */
                Picker(selection: $categoryLargeId, label: Text("")) {
                    ForEach(largeCategoryList, id: \.id) { largeCategory in
                        Text(largeCategory.category_name).tag(largeCategory.id)
                    }
                }.onChange(of: categoryLargeId) { index in
                    LogMng.print("カテゴリEdit change categoryLargeId : largeId=\(categoryLargeId), index=\(index), onceFlg=\(onceFlg)")
                    /* 大カテゴリが変更されたら中カテゴリリストを更新する */
                    middleCategoryList = CategoryMiddle.allWithLargeId(large_id: categoryLargeId)
                    if onceFlg == false {
                        /* 初回は遷移前の値を設定 */
                        categoryMiddleId = categoryType == 0 ? resultCategoryIdsTmp.middle_category_id : resultCategoryIdsTmp.second_middle_category_id
                    } else {
                        /* それ以外は選択された大カテゴリに紐づく中カテゴリ一覧の先頭IDを設定 */
                        categoryMiddleId = middleCategoryList.first!.id
                    }
                    /* 大カテゴリピッカー等初回だけ別処理したいのでフラグ使う */
                    onceFlg = true
                }
                .frame(width: 100)
                .accentColor(Color.black)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color(.black), lineWidth: 2)
                )
                /* 中カテゴリピッカー */
                Picker(selection: $categoryMiddleId, label: Text("")) {
                    ForEach(middleCategoryList, id: \.id) { middleCategory in
                        Text(middleCategory.category_name).tag(middleCategory.id)
                    }
                }
                .frame(width: 100)
                .accentColor(Color.black)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color(.black), lineWidth: 2)
                )
                VStack(alignment: .center, spacing: 10) {
                    /* 小カテゴリテキストフィールド */
                    TextField("カテゴリ名", text:$categoryText)
                        .frame(width: 100, height: 30, alignment: .center)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color(.black), lineWidth: 2)
                        )
                        .background(Color.white)
                        .multilineTextAlignment(TextAlignment.center)
                }
            }.padding(.bottom, 10)
            VStack {
                Text("編集")
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.black, lineWidth: 2)
                    )
                    .contentShape(RoundedRectangle(cornerRadius: 20))
                    .onTapGesture {
                        LogMng.print("カテゴリEdit Tap!! : largeId=\(categoryLargeId), middleId=\(categoryMiddleId), smallId=\(resultCategoryIdsTmp.small_category_id)")
                        /* 編集ボタン押下でカテゴリ編集処理、失敗したらアラート、成功したらカテゴリ編集画面を閉じる */
                        showAlert = !CategorySmall.editCaetgory(id: resultCategoryIdsTmp.small_category_id, middle_category_id: categoryMiddleId, category_name: categoryText)
                        if showAlert == false {
                            LogMng.print("カテゴリEdit 編集 OK")
                            /* 1つ前の画面に戻る */
                            pathMng.popPath(count: 1)
                        }
                    }.alert(isPresented: $showAlert) {
                        return Alert(title: Text("カテゴリを編集出来ませんでした"))
                    }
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
        .onAppear {
            LogMng.print("カテゴリEdit onAppear categoryType=\(categoryType), onceFlg=\(onceFlg)")
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.categorySmallEdit.toString) {
                /* ピッカー用リストとIDを初期化 */
                if (categoryType == 0) {
                    categoryLargeId = resultCategoryIdsTmp.large_category_id
                    categoryMiddleId = resultCategoryIdsTmp.middle_category_id
                    middleCategoryList = CategoryMiddle.allWithLargeId(large_id: categoryLargeId)
                    categoryText = CategorySmall.getById(id: resultCategoryIdsTmp.small_category_id).category_name
                } else {
                    categoryLargeId = resultCategoryIdsTmp.second_large_category_id
                    categoryMiddleId = resultCategoryIdsTmp.second_middle_category_id
                    middleCategoryList = CategoryMiddle.allWithLargeId(large_id: categoryLargeId)
                    categoryText = CategorySmall.getById(id: resultCategoryIdsTmp.second_small_category_id).category_name
                }
            }
        }
    }
}
