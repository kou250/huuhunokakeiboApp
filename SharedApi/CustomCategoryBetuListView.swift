//
//  CustomCategoryBetuListView.swift
//  huuhunokakeibo
//  カテゴリ別カスタム収支一覧画面
//  基本家計簿のカテゴリ別収支と同じ構成
//
//  Created by kou on 2023/01/03.
//

import SwiftUI

/* カテゴリ別収支一覧(カスタム集計画面の一覧を押下時の遷移先) */
struct CustomCategoryBetuListView: View {
    @State var nyuusyutukinList: Array<Nyuusyutukin> = Array<Nyuusyutukin>()//Results<Nyuusyutukin> = Nyuusyutukin.initList() /* 入出金情報一覧 */
    @State var categorySize: String /* TODO  大カテゴリか小カテゴリかの判別に使っているが厳密には収入か収支かなので分かりにくい、後で変えたい */
    @State var categoryId: Int? /* カテゴリID */
    @State var who: Int /* 誰の(夫、妻など) */
    @State var whoTabSelect = 0 /* 誰の(夫、妻など)タブの選択情報 */
    @State var startDate: Date /* 集計開始日 */
    @State var endDate: Date /* 集計終了日 */
    @State var isMonday: Bool /* 曜日フラグ */
    @State var isTuesday: Bool /* 曜日フラグ */
    @State var isWednesday: Bool /* 曜日フラグ */
    @State var isThursday: Bool /* 曜日フラグ */
    @State var isFriday: Bool /* 曜日フラグ */
    @State var isSaturday: Bool /* 曜日フラグ */
    @State var isSunday: Bool /* 曜日フラグ */
    @State var searchText: String /* メモ検索文字列 */
    @State var startDatePre: Date = Date() /* 変更前集計開始日 */
    @State var endDatePre: Date = Date() /* 変更前集計終了日 */
    @State private var calendarSTId: UUID = UUID() /* 集計開始日時カレンダーID */
    @State private var calendarEDId: UUID = UUID() /* 集計終了日時カレンダーID */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
    var body: some View {
        let calendar = Calendar(identifier: .gregorian)
        /*HStack {
            /* 集計期間選択ピッカー(遷移前画面での期間を引き継ぐ) */
            VStack {
                DatePicker("集計開始日時", selection: $startDate, displayedComponents: .date)
                    .id(calendarSTId)
                    .environment(\.locale, Locale(identifier: "ja_JP"))
                    .frame(width: 230)
                    .padding(.horizontal, 10)
                    .onChange(of: startDate, perform: { value in
                        LogMng.print("pickTest: startDatePre=\(startDatePre), startDateNext=\(value)")
                        /* 変更前との差分を取得 */
                        let components = Calendar.current.dateComponents([.year, .month, .day], from: startDatePre, to: value)
                        LogMng.print("pickTest: year:\(String(describing: components.year)), month:\(String(describing: components.month)), day:\(String(describing: components.day))")
                        /* 日時が変更されていなかったら何もしない */
                        guard components.day != 0 else {
                            LogMng.print("pickTest: カレンダー閉じる処理cancel")
                            /* 現在の値を変更前の値とする ※ここでも更新しないと年月変えた時ここしか通らなくなる */
                            startDatePre = value
                            return
                        }
                        /* 日時が変更されていたら以下の処理をする */
                        LogMng.print("pickTest: カレンダー閉じる処理実行")
                        /* 入出金一覧更新 */
                        //nyuusyutukinList =Nyuusyutukin.allWithCategoryIdCustom(who: whoTabSelect, startDate: startDate, endDate: endDate, categorySize: categorySize, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], category_id: categoryId, searchText: searchText)
                        /* 現在の値を変更前の値とする */
                        startDatePre = value
                        /* カレンダーID更新　※これをすることで日時を選択したら閉じる挙動になる */
                        calendarSTId = UUID()
                    })
                DatePicker("集計終了日時", selection: $endDate, displayedComponents: .date)
                    .id(calendarEDId)
                    .environment(\.locale, Locale(identifier: "ja_JP"))
                    .frame(width: 230)
                    .padding(.horizontal, 10)
                    .onChange(of: endDate, perform: { value in
                        LogMng.print("pickTest: startDatePre=\(endDatePre), startDateNext=\(value)")
                        /* 変更前との差分を取得 */
                        let components = Calendar.current.dateComponents([.year, .month, .day], from: endDatePre, to: value)
                        LogMng.print("pickTest: year:\(String(describing: components.year)), month:\(String(describing: components.month)), day:\(String(describing: components.day))")
                        /* 日時が変更されていなかったら何もしない */
                        guard components.day != 0 else {
                            LogMng.print("pickTest: カレンダー閉じる処理cancel")
                            /* 現在の値を変更前の値とする ※ここでも更新しないと年月変えた時ここしか通らなくなる */
                            endDatePre = value
                            return
                        }
                        /* 日時が変更されていたら以下の処理をする */
                        LogMng.print("pickTest: カレンダー閉じる処理実行")
                        /* 入出金一覧更新 */
                        //nyuusyutukinList = Nyuusyutukin.allWithCategoryIdCustom(who: whoTabSelect, startDate: startDate, endDate: endDate, categorySize: categorySize, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], category_id: categoryId, searchText: searchText)
                        /* 現在の値を変更前の値とする */
                        endDatePre = value
                        /* カレンダーID更新　※これをすることで日時を選択したら閉じる挙動になる */
                        calendarEDId = UUID()
                    })
            }
            .padding(.vertical, 5.0)
            .padding(.horizontal, 20.0)
        }
        HStack {
            /* 各曜日のチェックボタン(遷移前画面での期間を引き継ぐ) */
            HStack(spacing: 20) {
                CustomRadioButton(isState: $isMonday, text: "月").onTapGesture {
                    isMonday = !isMonday
                    //nyuusyutukinList = Nyuusyutukin.allWithCategoryIdCustom(who: whoTabSelect, startDate: startDate, endDate: endDate, categorySize: categorySize, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], category_id: categoryId, searchText: searchText)
                }
                CustomRadioButton(isState: $isTuesday, text: "火").onTapGesture {
                    isTuesday = !isTuesday
                    //nyuusyutukinList = Nyuusyutukin.allWithCategoryIdCustom(who: whoTabSelect, startDate: startDate, endDate: endDate, categorySize: categorySize, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], category_id: categoryId, searchText: searchText)
                }
                CustomRadioButton(isState: $isWednesday, text: "水").onTapGesture {
                    isWednesday = !isWednesday
                    //nyuusyutukinList = Nyuusyutukin.allWithCategoryIdCustom(who: whoTabSelect, startDate: startDate, endDate: endDate, categorySize: categorySize, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], category_id: categoryId, searchText: searchText)
                }
                CustomRadioButton(isState: $isThursday, text: "木").onTapGesture {
                    isThursday = !isThursday
                    //nyuusyutukinList = Nyuusyutukin.allWithCategoryIdCustom(who: whoTabSelect, startDate: startDate, endDate: endDate, categorySize: categorySize, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], category_id: categoryId, searchText: searchText)
                }
                CustomRadioButton(isState: $isFriday, text: "金").onTapGesture {
                    isFriday = !isFriday
                    //nyuusyutukinList = Nyuusyutukin.allWithCategoryIdCustom(who: whoTabSelect, startDate: startDate, endDate: endDate, categorySize: categorySize, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], category_id: categoryId, searchText: searchText)
                }
                CustomRadioButton(isState: $isSaturday, text: "土").onTapGesture {
                    isSaturday = !isSaturday
                    //nyuusyutukinList = Nyuusyutukin.allWithCategoryIdCustom(who: whoTabSelect, startDate: startDate, endDate: endDate, categorySize: categorySize, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], category_id: categoryId, searchText: searchText)
                }
                CustomRadioButton(isState: $isSunday, text: "日").onTapGesture {
                    isSunday = !isSunday
                   // nyuusyutukinList = Nyuusyutukin.allWithCategoryIdCustom(who: whoTabSelect, startDate: startDate, endDate: endDate, categorySize: categorySize, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], category_id: categoryId, searchText: searchText)
                }
            }
            .padding(.bottom, 5.0)
            .padding(.horizontal, 20.0)
        }
        /* メモ検索機能(遷移前画面での期間を引き継ぐ) */
        HStack(spacing: 5) {
            Text("メモ検索").padding(.leading, 20)
            TextField("検索文字入力", text: $searchText)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .frame(width: 200)
        }
        .padding(.bottom, 5.0)
        .padding(.horizontal, 20.0)
        /* 誰のタブの表示とタブ押下時の処理 */
        HStack {
            Text("全体")
                .onTapGesture {
                    whoTabSelect = 0 // タップしたら自身をselectedに.
                   // nyuusyutukinList = Nyuusyutukin.allWithCategoryIdCustom(who: whoTabSelect, startDate: startDate, endDate: endDate, categorySize: categorySize, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], category_id: categoryId, searchText: searchText)
                }
                .foregroundColor(whoTabSelect == 0 ? Color.black : Color.gray)
            Text("共通")
                .onTapGesture {
                    whoTabSelect = 6 // タップしたら自身をselectedに.
                 //   nyuusyutukinList = Nyuusyutukin.allWithCategoryIdCustom(who: whoTabSelect, startDate: startDate, endDate: endDate, categorySize: categorySize, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], category_id: categoryId, searchText: searchText)
                }
                .foregroundColor(whoTabSelect == 6 ? Color.black : Color.gray)
                .padding(.leading, 10)
            Text("妻")
                .onTapGesture {
                    whoTabSelect = 1 // タップしたら自身をselectedに.
                //    nyuusyutukinList = Nyuusyutukin.allWithCategoryIdCustom(who: whoTabSelect, startDate: startDate, endDate: endDate, categorySize: categorySize, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], category_id: categoryId, searchText: searchText)
                }
                .foregroundColor(whoTabSelect == 1 ? Color.black : Color.gray)
                .padding(.leading, 10)
            Text("夫")
                .onTapGesture {
                    whoTabSelect = 2 // タップしたら自身をselectedに.
                //    nyuusyutukinList = Nyuusyutukin.allWithCategoryIdCustom(who: whoTabSelect, startDate: startDate, endDate: endDate, categorySize: categorySize, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], category_id: categoryId, searchText: searchText)
                }
                .foregroundColor(whoTabSelect == 2 ? Color.black : Color.gray)
                .padding(.leading, 10)
            Text("妻共通")
                .onTapGesture {
                    whoTabSelect = 3 // タップしたら自身をselectedに.
                //    nyuusyutukinList = Nyuusyutukin.allWithCategoryIdCustom(who: whoTabSelect, startDate: startDate, endDate: endDate, categorySize: categorySize, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], category_id: categoryId, searchText: searchText)
                }
                .foregroundColor(whoTabSelect == 3 ? Color.black : Color.gray)
                .padding(.leading, 10)
            Text("夫共通")
                .onTapGesture {
                    whoTabSelect = 4 // タップしたら自身をselectedに.
                //    nyuusyutukinList = Nyuusyutukin.allWithCategoryIdCustom(who: whoTabSelect, startDate: startDate, endDate: endDate, categorySize: categorySize, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], category_id: categoryId, searchText: searchText)
                }
                .foregroundColor(whoTabSelect == 4 ? Color.black : Color.gray)
                .padding(.leading, 10)
        }
        /*
        /* カテゴリ名表示 */
        if (categorySize == "large") {
            Text("\(Category.getById(id: categoryId!).category_name)")
                .padding(.top, 10).bold().foregroundColor(.black)
        } else if(categorySize == "middle") {
            Text("\(CategoryMiddle.getById(id: categoryId!).category_name)")
                .padding(.top, 10).bold().foregroundColor(.black)
        } else {
            Text("\(CategorySmall.getById(id: categoryId!).category_name)")
                .padding(.top, 10).bold().foregroundColor(.black)
        }*/
        ScrollView([], showsIndicators: false) {
            /* 選択されたカテゴリの収支合計 */
            Section {
                let mainCategorySum = 0//Nyuusyutukin.getNyuusyutukinMonthMainCategorySumCustom(who: whoTabSelect, startDate: startDate, endDate: endDate, categorySize: categorySize, category_id: categoryId, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], searchText: searchText)
                let subCategorySum = 0//Nyuusyutukin.getNyuusyutukinMonthSubCategorySumCustom(who: whoTabSelect, startDate: startDate, endDate: endDate, categorySize: categorySize, category_id: categoryId, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], searchText: searchText)
                Text("合計：¥\(mainCategorySum + subCategorySum)").padding(.trailing, -8)
                Text("(サブ:¥\(subCategorySum))").font(.caption).padding(.trailing, 10)
            }.padding(.bottom, 10)
            Section {
            /*    ScrollView([.vertical]) {
                    LazyVStack(spacing: 10) {
                        /* カテゴリ別収支一覧ループ */
                        ForEach(nyuusyutukinList.indices, id: \.self) { index in
                            if (index < nyuusyutukinList.count) {
                                let nowCmpts = calendar.dateComponents([.year, .month, .day, .weekday], from: nyuusyutukinList[index].date)
                                /* 日時ラベルは基本支出本体データの後に表出するが最初だけ先頭で実行する */
                                if (index == 0) {
                                    nyuusyutukinHeaderDateView(dateCmpts: Binding.constant(nowCmpts))
                                }
                                /* メイン */
                                CustomCategoryBetuSyuushiView(nyuusyutukin: Binding.constant(nyuusyutukinList[index]))
                                Divider()
                                /* ２つ目以降の収支の日付Viewを表示する(コンパイラが分けないとエラーを出すのでviewを分けた) */
                                if nyuusyutukinList.count > (index + 1) {
                                    /* 同じ日付の場合日付Viewを表示せず立て続けに修正のリストを表示する性質上次の日付で判定した方が都合がいい */
                                    let nextObj = nyuusyutukinList[index + 1]
                                    let nextCmpts = calendar.dateComponents([.year, .month, .day, .weekday], from: nextObj.date)
                                    /* 次の収支の日付が今の収支の日付と違っていたら次の日付View表示 */
                                    if (nextCmpts.day != nowCmpts.day) {
                                        nyuusyutukinHeaderDateView(dateCmpts: Binding.constant(nextCmpts))
                                    }
                                }
                            }
                        }*/
                    }
                    .padding(10)
                    .onAppear {
                        LogMng.print("onAp categoryBetuListCustomView")
                        /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
                        if (pathMng.getScreenName() == ScreenNames.categoryBetuCustom.toString) {
                            startDatePre = startDate
                            endDatePre = endDate
                            whoTabSelect = who
                            //nyuusyutukinList = Nyuusyutukin.allWithCategoryIdCustom(who: whoTabSelect, startDate: startDate, endDate: endDate, categorySize: categorySize, weekArray: [isSunday, isMonday, isTuesday,  isWednesday, isThursday, isFriday, isSaturday], category_id: categoryId, searchText: searchText)
                            //CategoryList.categorySmallList = CategorySmall.all()
                        }
                    }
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
        }*/
    }
}

/* 収支データVIEW */
struct CustomCategoryBetuSyuushiView: View {
    @Binding var nyuusyutukin: Nyuusyutukin /* 入出金オブジェクト */
    @EnvironmentObject var pathMng: PathMng  /* ナビゲーションパス管理クラス */
    
    var body: some View {
        Text("aa")
        /*
        /* リスト押下で対象収支の編集画面へ遷移 */
        Button(action: {
            /* 遷移前にナビゲーションパスに遷移先の画面IDと遷移先のViewをセット TODO:後でちゃんとした入出金OBJ入れる */
            pathMng.pushPath(screenId: ScreenNames.nyuuryoku, nextView: NyuuryokuView(isEdit: true, nyuusyutukinItem: NO_DATA_NYUUSYUTUKIN_LIST_ITEM, selectTab: ScreenNames.list))
        }) {
            HStack(alignment: .center) {
                   if nyuusyutukin.syuushi_type == SyuushiType.syuunyuu.rawValue {
                        /* 入出金が収入の時 */
                        /* 収入は必ず大カテゴリ固定 */
                        /* 対応するカテゴリIndex取得 */
                        if let categoryIndex = CategoryList.categoryLargeList.firstIndex(where: { (category) in // containsメソッドの引数whereにクロージャを指定することで、条件に一致する要素が含まれているか判定
                            category.large_category_id == nyuusyutukin.large_category_id
                        }) {
                            /* 誰か(妻、夫、妻共通、夫共通、共通)情報表出 */
                            Text(WHO_STR_ARRAY[nyuusyutukin.who]).foregroundColor(.black)
                                
                            VStack(alignment: .leading, spacing: 5.0) {
                                /* メインカテゴリ情報表出 */
                                HStack {
                                    Image(CategoryList.categoryLargeList[categoryIndex].icon_name)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 20.0, height: 20.0)
                                    Text(CategoryList.categoryLargeList[categoryIndex].category_name)
                                        .foregroundColor(.black)
                                        .font(.body)
                                }
                                if let categorySecondIndex = CategoryList.categoryLargeList.firstIndex(where: { (category) in // containsメソッドの引数whereにクロージャを指定することで、条件に一致する要素が含まれているか判定
                                    category.large_category_id == nyuusyutukin.second_large_category_id
                                }) {
                                    /* サブカテゴリが設定されていたらサブカテゴリ情報表出 */
                                    HStack {
                                        Image(CategoryList.categoryLargeList[categorySecondIndex].icon_name)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 15.0, height: 15.0)
                                        Text(CategoryList.categoryLargeList[categorySecondIndex].category_name)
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
         */
    }
}
