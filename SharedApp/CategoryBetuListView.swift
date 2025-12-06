//
//  CategoryBetuListView.swift
//  huuhunokakeibo
//  カテゴリ別収支一覧画面
//  家計簿画面のカテゴリを選択すると遷移出来る画面。選択したカテゴリの入出金一覧と簡単な収支を表出
//
//  Created by kou on 2022/09/11.
//

import SwiftUI
import RealmSwift

/* カテゴリ別収支一覧(家計簿集計画面の一覧を押下時の遷移先)画面 */
struct CategoryBetuListView: View {
    @State var categorySize: String /* カテゴリサイズ */
    @State var categoryId: Int /* カテゴリID */
    @State var who: Int /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @State var month: AggRange /* 集計範囲情報変数 */
    @State var selection: Int /* 集計月ページングタブ用変数 */
    @State var setMonth: AggRange = AggRange(startOfDay: Date(), endOfDay: Date()) /* 現在選択されてる集計範囲(月) */
    @State var nyuusyutukinList: Results<Nyuusyutukin> = Nyuusyutukin.initList() /* 入出金リスト */
    @State var initFlg = false /* 初回だけ実行したい処理用のフラグ */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        ScrollView([], showsIndicators: false) {
            TabView(selection: $selection) {
                ForEach(monthList.indices, id: \.self) { index in
                    VStack {
                        /* 集計年月タブ */
                        HStack(spacing: 5) {
                            let formatter: NumberFormatter = NumberFormatter()
                            if (index > 0) {
                                /* 前月があるなら左矢印の画像を表示 */
                                Button(action: {
                                    /* 前月にページングする */
                                    selection = index - 1
                                }) {
                                    Image("left_arrow")
                                        .resizable()
                                        .frame(width: 30, height: 30, alignment: .center)
                                }
                            } else {
                                /* 先月情報がない場合も中央の年月日を真ん中に表示させる為空のimageを設置 */
                                Image("")
                                    .resizable()
                                    .frame(width: 30, height: 30, alignment: .center)
                            }
                            Spacer()
                            /* date型から年, 月, 日を抽出する */
                            let comp = Calendar
                                .current.dateComponents([.year, .month, .day],
                                                        from:monthList[index].startOfDay)
                            /* 今選択されている年月日を表示 */
                            Text("\(formatter.string(from:NSNumber(integerLiteral:comp.year!))!)年\(comp.month!)月\(comp.day!)日〜")
                                .padding(10)
                            Spacer()
                            if (index < monthList.count - 1) {
                                /* 来月があるなら左矢印の画像を表示 */
                                Button(action: {
                                    /* 来月にページングする */
                                    selection = index + 1
                                }) {
                                    Image("right_arrow")
                                        .resizable()
                                        .frame(width: 30, height: 30, alignment: .center)
                                }
                            } else {
                                /* 来月情報がない場合も中央の年月日を真ん中に表示させる為空のimageを設置 */
                                Image("")
                                    .resizable()
                                    .frame(width: 30, height: 30, alignment: .center)
                            }
                        }
                        .padding(.horizontal, 15)
                        /* メインタブビュー */
                        CategoryBetuMainTabView(who: who, month: monthList[index], categorySize: categorySize, categoryId: categoryId, nyuusyutukinList: nyuusyutukinList)
                    }
                    .tag(index)
                }
                .onAppear {
                    LogMng.print("onAp categoryBetuListView: who=\(who), month=\(month), categorySize=\(categorySize), category_id=\(categoryId)")
                    /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
                    if (pathMng.getScreenName() == ScreenNames.categoryBetu.toString) {
                        nyuusyutukinList = Nyuusyutukin.allWithCategoryId(who: who, month: month, categorySize: categorySize, category_id: categoryId)
                    }
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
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

/* 集計月タブ下のメインのビュー */
struct CategoryBetuMainTabView: View {
    @State var who: Int /* 誰か(妻、夫、妻共通、夫共通、共通) */
    @State var month: AggRange /* 集計範囲情報変数 */
    @State var categorySize: String /* カテゴリサイズ */
    @State var categoryId: Int /* カテゴリID */
    @State var whoTabSelect: Int = 0 /* 誰かタブ用select変数 */
    @State var nyuusyutukinList: Results<Nyuusyutukin> /* 入出金リスト */
    @State private var categoryMainSum: Int = 0 /* メイン収支を格納する */
    @State private var categorySubSum: Int = 0 /* サブ収支を格納する */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        /* 誰かタブ */
        HStack {
            Text("全体")
                .onTapGesture {
                    whoTabSelect = 0 // タップしたら自身をselectedに.
                    nyuusyutukinList = Nyuusyutukin.allWithCategoryId(who: whoTabSelect, month: month, categorySize: categorySize, category_id: categoryId)
                }
                .foregroundColor(whoTabSelect == 0 ? Color.black : Color.gray)
            Text("共通")
                .onTapGesture {
                    whoTabSelect = 6 // タップしたら自身をselectedに.
                    nyuusyutukinList = Nyuusyutukin.allWithCategoryId(who: whoTabSelect, month: month, categorySize: categorySize, category_id: categoryId)
                }
                .foregroundColor(whoTabSelect == 6 ? Color.black : Color.gray)
                .padding(.leading, 10)
            Text("妻")
                .onTapGesture {
                    whoTabSelect = 1 // タップしたら自身をselectedに
                    nyuusyutukinList = Nyuusyutukin.allWithCategoryId(who: whoTabSelect, month: month, categorySize: categorySize, category_id: categoryId)
                }
                .foregroundColor(whoTabSelect == 1 ? Color.black : Color.gray)
                .padding(.leading, 10)
            Text("夫")
                .onTapGesture {
                    whoTabSelect = 2 // タップしたら自身をselectedに.
                    nyuusyutukinList = Nyuusyutukin.allWithCategoryId(who: whoTabSelect, month: month, categorySize: categorySize, category_id: categoryId)
                }
                .foregroundColor(whoTabSelect == 2 ? Color.black : Color.gray)
                .padding(.leading, 10)
            Text("妻共通")
                .onTapGesture {
                    whoTabSelect = 3 // タップしたら自身をselectedに.
                    nyuusyutukinList = Nyuusyutukin.allWithCategoryId(who: whoTabSelect, month: month, categorySize: categorySize, category_id: categoryId)
                }
                .foregroundColor(whoTabSelect == 3 ? Color.black : Color.gray)
                .padding(.leading, 10)
            Text("夫共通")
                .onTapGesture {
                    whoTabSelect = 4 // タップしたら自身をselectedに.
                    nyuusyutukinList = Nyuusyutukin.allWithCategoryId(who: whoTabSelect, month: month, categorySize: categorySize, category_id: categoryId)
                }
                .foregroundColor(whoTabSelect == 4 ? Color.black : Color.gray)
                .padding(.leading, 10)
        }
        /* 選択されたカテゴリサイズに沿ったカテゴリ名を表示 */
        if (categorySize == "large") {
            Text("\(CategoryLarge.getById(id: categoryId).category_name)")
                .padding(.top, 10).bold().foregroundColor(.black)
        } else if(categorySize == "middle") {
            Text("\(CategoryMiddle.getById(id: categoryId).category_name)")
                .padding(.top, 10).bold().foregroundColor(.black)
        } else {
            Text("\(CategorySmall.getById(id: categoryId).category_name)")
                .padding(.top, 10).bold().foregroundColor(.black)
        }
        ScrollView([], showsIndicators: false) {
            /* カテゴリ別合計の表出 */
            Section {
                Text("合計：¥\(categoryMainSum + categorySubSum)").padding(.trailing, -8)
                Text("(サブ:¥\(categorySubSum))").font(.caption).padding(.trailing, 10)
            }.padding(.bottom, 10)
            /* 収支一覧表出 */
            Section {
                ScrollView([.vertical]) {
                    LazyVStack(spacing: 10) {
                        ForEach(nyuusyutukinList.indices, id: \.self) { index in
                            if (index < nyuusyutukinList.count) {
                                let calendar = Calendar(identifier: .gregorian)
                                let nowCmpts = calendar.dateComponents([.year, .month, .day, .weekday], from: nyuusyutukinList[index].date)
                                /* 日時ラベルは基本支出本体データの後に表出するが最初だけ先頭で実行する */
                                if (index == 0) {
                                    nyuusyutukinHeaderDateView(dateCmpts: Binding.constant(nowCmpts))
                                }
                                
                                /* 収支データVIEW */
                                CategoryBetuSyuushiView(nyuusyutukin: Binding.constant(nyuusyutukinList[index]))
                                
                                Divider()
                                
                                /* 次の支出データがあれば日時ラベルを表出処理に入る */
                                if nyuusyutukinList.count > (index + 1) {
                                    let nextObj = nyuusyutukinList[index + 1]
                                    let nextCmpts = calendar.dateComponents([.year, .month, .day, .weekday], from: nextObj.date)
                                    /* 次の支出データで日にちが切り替わるなら日時ラベル表出 */
                                    if (nextCmpts.day != nowCmpts.day) {
                                        nyuusyutukinHeaderDateView(dateCmpts: Binding.constant(nextCmpts))
                                    }
                                }
                            }
                        }
                    }
                    .padding(10)
                }
            }
            .onAppear {
                /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
                if (pathMng.getScreenName() == ScreenNames.categoryBetu.toString) {
                    /* メインカテゴリの集計 */
                    categoryMainSum = Nyuusyutukin.getNyuusyutukinMonthMainCategorySum(who: whoTabSelect, month: month, categorySize: categorySize, category_id: categoryId)
                    /* サブカテゴリの集計 */
                    categorySubSum = Nyuusyutukin.getNyuusyutukinMonthSubCategorySum(who: whoTabSelect, month: month, categorySize: categorySize, category_id: categoryId)
                    nyuusyutukinList = Nyuusyutukin.allWithCategoryId(who: whoTabSelect, month: month, categorySize: categorySize, category_id: categoryId)
                    LogMng.print("onAp CategoryBetuMainTabView category_id:\(categoryId), categoryMainSum=\(categoryMainSum), categorySubSum=\(categorySubSum), categorySize=\(categorySize), who=\(whoTabSelect), month=\(month)")
                }
            }
        }
    }
}
/* 収支データVIEW */
struct CategoryBetuSyuushiView: View {
    @Binding var nyuusyutukin: Nyuusyutukin /* 入出金オブジェクト */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        /* 収支をタップで入出金編集画面へ遷移する */
        Button(action: {
            /* 遷移前にナビゲーションパスに遷移先の画面IDと遷移先のViewをセット */
            pathMng.pushPath(screenId: ScreenNames.nyuuryoku, nextView: NyuuryokuView(isEdit: true, nyuusyutukinId: nyuusyutukin.id, selectTab: ScreenNames.list))
        }) {
            HStack(alignment: .center) {
                    if nyuusyutukin.syuushi_type == SyuushiType.syuunyuu.rawValue {
                        /* 入出金が収入の時 */
                        /* 収入は必ず大カテゴリ固定 */
                        if let largeCategory = CategoryList.categoryLargeList.filter("id=\(nyuusyutukin.large_category_id)").first {
                            /* 誰か(妻、夫、妻共通、夫共通、共通)情報表出 */
                            Text(WHO_STR_ARRAY[nyuusyutukin.who]).foregroundColor(.black)
                            
                            VStack(alignment: .leading, spacing: 5.0) {
                                /* メインカテゴリ情報表出 */
                                HStack {
                                    Image(largeCategory.icon_name)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 20.0, height: 20.0)
                                    Text(largeCategory.category_name)
                                        .foregroundColor(.black)
                                        .font(.body)
                                }
                                if let largeCategorySecond = CategoryList.categoryLargeList.filter("id=\(nyuusyutukin.second_large_category_id)").first {
                                    /* サブカテゴリが設定されていたらサブカテゴリ情報表出 */
                                    HStack {
                                        Image(largeCategorySecond.icon_name)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 15.0, height: 15.0)
                                        Text(largeCategorySecond.category_name)
                                            .foregroundColor(.black)
                                            .font(.subheadline)
                                    }
                                }
                                if nyuusyutukin.memo != "" {
                                    /* メモが設定されていたらメモも表出 */
                                    Text("\(nyuusyutukin.memo)")
                                        .foregroundColor(.black)
                                        .font(.caption)
                                }
                            }
                        }
                    } else {
                        /* 入出金が支出の時 */
                        if let smallCategory = CategoryList.categorySmallList.filter("id=\(nyuusyutukin.small_category_id)").first {
                            /* 誰か(妻、夫、妻共通、夫共通、共通)情報表出 */
                            Text(WHO_STR_ARRAY[nyuusyutukin.who]).foregroundColor(.black)
                                
                            VStack(alignment: .leading, spacing: 5.0) {
                                /* メインカテゴリ情報表出 */
                                HStack {
                                    Image(smallCategory.icon_name)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 20.0, height: 20.0)
                                    Text(smallCategory.category_name)
                                        .foregroundColor(.black)
                                        .font(.body)
                                }
                                if let smallCategorySecond = CategoryList.categorySmallList.filter("id=\(nyuusyutukin.second_small_category_id)").first {
                                    /* サブカテゴリが設定されていたらサブカテゴリ情報表出 */
                                    HStack {
                                        Image(smallCategorySecond.icon_name)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 15.0, height: 15.0)
                                        Text(smallCategorySecond.category_name)
                                            .foregroundColor(.black)
                                            .font(.subheadline)
                                    }
                                }
                                if nyuusyutukin.memo != "" {
                                    /* メモが設定されていたらメモも表出 */
                                    Text("\(nyuusyutukin.memo)")
                                        .foregroundColor(.black)
                                        .font(.caption)
                                }
                            }
                        }
                    }
                    Spacer()
                    /* 入出金表出 */
                    Text("¥\(nyuusyutukin.nyuusyutukin)").foregroundColor(.black)
                }
        }
    }
}
