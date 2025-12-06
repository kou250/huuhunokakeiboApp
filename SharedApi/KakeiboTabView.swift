//
//  SyuukeiTabView.swift
//  huuhunokakeibo
//  家計簿画面
//  毎月の収支をグラフやカテゴリ別で表出。妻/夫等個別でも集計している
//
//  Created by 高橋洸 on 2022/01/04.
//

import SwiftUI

/* 家計簿画面 */
struct KakeiboTabView: View {
    @Binding var kakeiboViewId: UUID /* 家計簿view強制リフレッシュ用viewID */
    @Binding var monthSumAllList: Array<NyuusyutukinMonthSumItem> /* 月毎の収支格納 */
    @Binding var categoryAllList: Array<CategoryWithSyuushiItem> /* 全期間のカテゴリリスト */
    @Binding var nyuusyutukinAllList: Array<NyuusyutukinListItem> /* 全期間入出金リスト */
    @State var monthSum: NyuusyutukinMonthSumItem = NO_DATA_API_DATA_NYUUSYUTUKIN_MONTH_SUM_ITEM  /* 指定月の収支格納 */
    @State var categoryList: Array<CategoryWithSyuushiItem> = Array<CategoryWithSyuushiItem>()  /* 指定月のカテゴリリスト */
    @State var nyuusyutukinList: Array<NyuusyutukinListItem> = Array<NyuusyutukinListItem>()  /* 指定月のカテゴリリスト */
    @State private var selection: Int = monthList.count - 1 /* 選択タブ情報(集計日時のページング用) */
    @State private var syuushiType: Int = 0 /* 0:支出、1:収入 */
    @EnvironmentObject var selectTag: TabState  /* 選択タブ情報 */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    @EnvironmentObject var viewModel: ViewModel /* 課金関連クラスオブジェクト */
    
    var body: some View {
        /* スクロールビューは使用しないが、タブが分裂するバグ対策 */
        ScrollView([], showsIndicators: false) {
            /* ページングビュータブ */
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
                                    /* 月絞り込みカテゴリリスト更新 */
                                    updateList()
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
                                                        from: monthList[index].startOfDay)
                            /* 今選択されている年月日を表示 */
                            Text("\(formatter.string(from:NSNumber(integerLiteral:comp.year!))!)年\(comp.month!)月\(comp.day!)日〜")
                                .padding(10)
                            Spacer()
                            if (index < monthList.count - 1) {
                                /* 来月があるなら左矢印の画像を表示 */
                                Button(action: {
                                    /* 来月にページングする */
                                    selection = index + 1
                                    /* 月絞り込みカテゴリリスト更新 */
                                    updateList()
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
                        /* 誰かタブ部分 */
                        HStack(spacing: 20) {
                            switch selectTag.kakeiboWhoState {
                            case 0:
                                /* 妻タブアクティブ時 */
                                Text("全体")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState = 5
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 4
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("妻")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 0
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.black)
                                Text("夫")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 1
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(妻)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 2
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(夫)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 3
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                            case 1:
                                /* 夫タブアクティブ時 */
                                Text("全体")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState = 5
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 4
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("妻")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 0
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("夫")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 1
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.black)
                                Text("共通(妻)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 2
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(夫)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 3
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                            case 2:
                                /* 共通(妻)タブアクティブ時 */
                                Text("全体")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState = 5
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 4
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("妻")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 0
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("夫")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 1
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(妻)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 2
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.black)
                                Text("共通(夫)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 3
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                            case 3:
                                /* 共通(夫)タブアクティブ時 */
                                Text("全体")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState = 5
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 4
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("妻")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 0
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("夫")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 1
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(妻)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 2
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(夫)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 3
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.black)
                            case 4:
                                /* 共通タブアクティブ時 */
                                Text("全体")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState = 5
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 4
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.black)
                                Text("妻")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 0
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("夫")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 1
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(妻)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 2
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(夫)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 3
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                            case 5:
                                /* 全体タブアクティブ時 */
                                Text("全体")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState = 5
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.black)
                                Text("共通")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 4
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("妻")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 0
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("夫")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 1
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(妻)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 2
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(夫)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 3
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        /* 月絞り込みカテゴリリスト更新 */
                                        updateList()
                                    }
                                    .foregroundColor(Color.gray)
                            default:
                                VStack {
                                    
                                }
                            }
                        }
                        .padding(.horizontal, 20.0)
                         /* タブビュー 夫や妻等のタブ毎に引数を変えることで処理を分ける */
                        switch selectTag.kakeiboWhoState {
                        case 0:
                            KakeiboKyoutuu(who: Binding.constant(0), monthScrollIndex: Binding.constant(index), syuushiType: $syuushiType, categoryList: $categoryList, monthSum: $monthSum, nyuusyutukinAllList: $nyuusyutukinAllList, updateCategoryList: updateList)
                        case 1:
                            KakeiboKyoutuu(who: Binding.constant(1), monthScrollIndex: Binding.constant(index), syuushiType: $syuushiType, categoryList: $categoryList, monthSum: $monthSum, nyuusyutukinAllList: $nyuusyutukinAllList,  updateCategoryList: updateList)
                        case 2:
                            KakeiboKyoutuu(who: Binding.constant(2), monthScrollIndex: Binding.constant(index), syuushiType: $syuushiType, categoryList: $categoryList, monthSum: $monthSum, nyuusyutukinAllList: $nyuusyutukinAllList,  updateCategoryList: updateList)
                        case 3:
                            KakeiboKyoutuu(who: Binding.constant(3), monthScrollIndex: Binding.constant(index), syuushiType: $syuushiType, categoryList: $categoryList, monthSum: $monthSum, nyuusyutukinAllList: $nyuusyutukinAllList,  updateCategoryList: updateList)
                        case 4:
                            KakeiboKyoutuu(who: Binding.constant(4), monthScrollIndex: Binding.constant(index), syuushiType: $syuushiType, categoryList: $categoryList, monthSum: $monthSum, nyuusyutukinAllList: $nyuusyutukinAllList,  updateCategoryList: updateList)
                        case 5:
                            KakeiboKyoutuu(who: Binding.constant(5), monthScrollIndex: Binding.constant(index), syuushiType: $syuushiType, categoryList: $categoryList, monthSum: $monthSum, nyuusyutukinAllList: $nyuusyutukinAllList,  updateCategoryList: updateList)
                        default:
                            VStack {
                                
                            }
                        }
                    }
                    .tag(index)
                }
            }
            /* ページングビュースタイルに設定 */
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            .onAppear {
                LogMng.print("KakeiboTabView: main onAppear!!")
                /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
                if (pathMng.getScreenName() == ScreenNames.kakeibo.toString) {
                    /* api通信が必要な処理や頻繁に変わらないデータの更新処理は最低限にする */
                    if (viewModel.isDataRefresh == true) {
                        /* 月情報リスト更新 */
                        monthList = Common.getMonthList()
                        initList(monthScrollIndex: selection)
                        viewModel.isDataRefresh = false
                    } else {
                        /* 月絞り込みカテゴリリスト更新 */
                        updateList()
                    }
                }
            }
        }.id(kakeiboViewId)
    }
    
    func initList(monthScrollIndex: Int = 0) {
        /* 全期間カテゴリリストの更新 */
        Task {
            viewModel.isShowProgress = true
            do {
                /* カテゴリ別収支付カテゴリリスト(全サイズ分)取得。一旦メインカテゴリ固定 */
                categoryAllList = try await Category.allWithSyuushi(aggRange: Common.getAggRangeMaxAndMin())
                LogMng.print("onAp KakeiboSyuushiKyoutuu categoryAllList:\(categoryAllList)")
                /* 月別収支(全月)一覧取得 */
                monthSumAllList = try await Nyuusyutukin.getMonthSum(aggRange:
                                                                        Common.getAggRangeMaxAndMin())
                LogMng.print("onAp KakeiboSyuushiKyoutuu monthSum:\(monthSumAllList)")
                /* 入出金一覧(全て)取得 */
                nyuusyutukinAllList = try await Nyuusyutukin.allApi(aggRange: Common.getAggRangeMaxAndMin())
                /* 月別リスト更新 */
                updateList()
            } catch {
                LogMng.print("API Request Error: \(error)")
            }
            viewModel.isShowProgress = false
        }
    }
    /* 月絞り込みリスト更新 */
    func updateList() {
        /* カテゴリリストの更新 */
        categoryList = Common.getListWithCategoryWithSyuushi(list: categoryAllList, year_month_no: selection, who: selectTag.kakeiboWhoState, syuushi_type: syuushiType)
        monthSum = Common.getListWithMonthSum(list: monthSumAllList, year_month_no: selection, who: selectTag.kakeiboWhoState)
        LogMng.print("kakeiboTabView: zengetu > select=\(selection), categoryList =\(categoryList), monthSumList =\(monthSum)")
    }
}
