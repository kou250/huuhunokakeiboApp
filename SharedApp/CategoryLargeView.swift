//
//  CategoryLarge.swift
//  huuhunokakeibo
//  大カテゴリ一覧画面
//  カテゴリを選択したり、同ジャンルの中カテゴリに遷移したりする
//
//  Created by 高橋洸 on 2022/01/05.
//

import SwiftUI
import RealmSwift

/* カテゴリ大選択画面 */
struct CategoryLargeView: View {
    let realm = try! Realm()  /* Realmオブジェクト */
    var resultCategoryIdsTmp: SelectCategoryInfoTmp  /* カテゴリID一時保存変数 */
    var categoryType: Int  /* メインカテゴリ: 0, サブカテゴリ: 1 */
    @Binding var isEditCategory: Bool  /* 小カテゴリ画面が編集モードかどうかのフラグ */
    @Binding var syuushiType: Int  /* 支出: 0, 収入: 1 */
    @State var selectViewFlg: Bool /* 大カテゴリ選択モードフラグ falseだと通常通り中カテゴリ遷移モード */
    @State var categoryText: String = ""  /* カテゴリ名テキストエディタの文字列保管用変数 */
    @State var categoryList: Results<CategoryLarge> = CategoryList.categoryLargeList  /* 大カテゴリリスト */
    @EnvironmentObject var categoryInfo: SelectCategoryInfo  /* カテゴリ情報保存変数 */
    @EnvironmentObject var secondCategoryIds: SelectSecondCategoryInfo  /* サブカテゴリ情報保存変数 */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        if (syuushiType == 0 && pathMng.getPreScreenName() != ScreenNames.nyuuryoku.toString) {
            /* 支出モード且つ固定費設定時のみ中カテゴリ遷移か大カテゴリ選択か選べる */
            Toggle(selectViewFlg ? "大カテゴリ選択モード" : "中カテゴリ遷移モード", isOn: $selectViewFlg)
                .toggleStyle(NewToggleStyle(hurikaeToggle: $selectViewFlg))
                .padding(20)
        }
        List {
            if (syuushiType == 1) {
                /* 大カテゴリの追加は収入のみ可 */
                Section {
                    addCategoryView()
                }
            }
            Section {
                if (selectViewFlg == false) {
                    /* 中カテゴリ遷移モード(デフォルト) */
                    NavigationMiddleCategoryView()
                } else {
                    /* 大カテゴリ選択モード */
                    SelectLargeCategoryView()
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
            /* 遷移前選択した大カテゴリのIDに対応した中カテゴリリストを取得 */
            /* (メインカテゴリの場合とサブカテゴリの場合で)             */
            LogMng.print("categoryLargeListTest: syuushiType=\(syuushiType), tmp_main_category_id=\(resultCategoryIdsTmp.large_category_id), tmp_second_category_id=\(resultCategoryIdsTmp.second_large_category_id)")
            /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
            if (pathMng.getScreenName() == ScreenNames.categoryLarge.toString) {
                /* 全大カテゴリリストを取得 */
                categoryList = CategoryLarge.allWithType(syuushiType: syuushiType)
                resultCategoryIdsTmp.large_category_id = -1
                resultCategoryIdsTmp.middle_category_id = -1
                resultCategoryIdsTmp.second_large_category_id = -1
                resultCategoryIdsTmp.second_middle_category_id = -1
            }
        }
    }
    /* 新規カテゴリ追加(収入タブ選択時のみ) */
    func addCategoryView() -> some View {
        HStack() {
            TextField("好きなカテゴリ名", text:$categoryText)
                .padding(.trailing, 10)
                .frame(width: 200, height: 30, alignment: .center)
                .background(Color.white)
            VStack {
                Text("追加")
                    .onTapGesture {
                        let result = CategoryLarge().addCategory(name: categoryText, syuushiType: syuushiType)
                        if (result == true) {
                            categoryText = ""
                            /* 全大カテゴリリストを取得 */
                            categoryList = CategoryLarge.allWithType(syuushiType: syuushiType)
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
    /* 中カテゴリ遷移用リスト時の処理 */
    func NavigationMiddleCategoryView() -> some View {
        ForEach(categoryList, id: \.id) { category in
            /* カテゴリを押下で対応する中カテゴリへ遷移させる */
            Button(action: {
                /* 中カテゴリ画面遷移時に大カテゴリIDを仮保存 */
                if (categoryType == 0) {
                    /* メインカテゴリ選択時の処理 */
                    resultCategoryIdsTmp.large_category_id = category.id
                } else {
                    /* サブカテゴリ選択時の処理 */
                    resultCategoryIdsTmp.second_large_category_id = category.id
                }
                LogMng.print("categorySelect: NavigationMiddleCategoryView: syuushiType=\(syuushiType), tmp_main_category_id=\(resultCategoryIdsTmp.large_category_id), tmp_second_category_id=\(resultCategoryIdsTmp.second_large_category_id)")
                /* 遷移前にナビゲーションパスに遷移先の画面IDと現在の画面名と遷移先のViewをセット */
                pathMng.pushPath(screenId: ScreenNames.categoryMiddle, nextView: CategoryMiddleView(resultCategoryIdsTmp: resultCategoryIdsTmp, categoryType: categoryType, isEditCategory:$isEditCategory))
            }) {
                HStack {
                    Image(category.icon_name)
                    Text("")  /* リストの区切り線が文字列の長さ分しか表示されなくなってしまったので暫定処置 */
                    Spacer()
                    Text(category.category_name)
                        .foregroundColor(Color.black)
                }
            }
        }
    }
    /* 大カテゴリ選択用リスト時の処理 */
    func SelectLargeCategoryView() -> some View {
        ForEach(categoryList, id: \.id) { category in
            Button(action: {
                /* 中カテゴリ画面遷移時に大カテゴリIDを仮保存 */
                if (categoryType == 0) {
                    /* メインカテゴリ選択時の処理 */
                    categoryInfo.large_category_id = category.id
                    categoryInfo.category_size = "large"
                } else {
                    /* サブカテゴリ選択時の処理 */
                    secondCategoryIds.large_category_id = category.id
                }
                /* 収入のカテゴリは大しかないので選択したら閉じる */
                LogMng.print("navTest push back \(pathMng.getScreenName()), type:\(categoryType), category_id:\(categoryInfo.large_category_id)")
                /* 1つ前の画面に戻る */
                pathMng.popPath(count: 1)
            }) {
                HStack {
                    Image(category.icon_name)
                    Text("")  /* リストの区切り線が文字列の長さ分しか表示されなくなってしまったので暫定処置 */
                    Spacer()
                    Text(category.category_name)
                        .foregroundColor(Color.black)
                }
            }
        }
    }
}
