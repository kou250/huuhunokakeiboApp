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
    @EnvironmentObject var selectTag: TabState  /* 選択タブ情報 */
    @State private var selection: Int = monthList.count - 1 /* 選択タブ情報(集計日時のページング用) */
    @State private var syuushiType: Int = 0 /* 0:支出、1:収入 */
    @EnvironmentObject var pathMng: PathMng /* ルートパス管理クラス */
    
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
                        /* 誰かタブ部分 */
                        HStack(spacing: 20) {
                            switch selectTag.kakeiboWhoState  {
                            case 1:
                                Text("全体")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState = 1 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.black)
                                Text("共通")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 2 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("妻")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 3 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("夫")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 4 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                        LogMng.print("monthScrollIndex:\(index)")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(妻)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 5 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(夫)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 6 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                            case 2:
                                Text("全体")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 1 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 2 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.black)
                                Text("妻")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 3 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("夫")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 4 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(妻)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 5 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(夫)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 6 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                            case 3:
                                Text("全体")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 1 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 2 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("妻")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 3 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.black)
                                Text("夫")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 4 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(妻)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 5 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(夫)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 6 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                            case 4:
                                Text("全体")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 1 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 2 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("妻")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 3 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("夫")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 4 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.black)
                                Text("共通(妻)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 5 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(夫)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 6 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                            case 5:
                                Text("全体")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 1 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 2 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("妻")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 3 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("夫")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 4 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(妻)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 5 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.black)
                                Text("共通(夫)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 6 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                            case 6:
                                Text("全体")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 1 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 2 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("妻")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 3 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("夫")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 4 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(妻)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 5 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.gray)
                                Text("共通(夫)")
                                    .onTapGesture {
                                        selectTag.kakeiboWhoState  = 6 // タップしたら自身をselectedに.
                                        LogMng.print("selectTag.kakeiboWhoState =\(selectTag.kakeiboWhoState )")
                                    }
                                    .foregroundColor(Color.black)
                            default:
                                VStack {
                                    
                                }
                            }
                        }
                        .padding(.horizontal, 20.0)
                         /* タブビュー 夫や妻等のタブ毎に引数を変えることで処理を分ける */
                         if (selectTag.kakeiboWhoState == 1) {
                             KakeiboKyoutuu(who: Binding.constant(0), monthScrollIndex: Binding.constant(index), syuushiType: $syuushiType)
                         } else if (selectTag.kakeiboWhoState == 2) {
                             KakeiboKyoutuu(who: Binding.constant(6), monthScrollIndex: Binding.constant(index), syuushiType: $syuushiType)
                         } else if (selectTag.kakeiboWhoState == 3) {
                             KakeiboKyoutuu(who: Binding.constant(1), monthScrollIndex: Binding.constant(index), syuushiType: $syuushiType)
                         } else if (selectTag.kakeiboWhoState == 4) {
                             KakeiboKyoutuu(who: Binding.constant(2), monthScrollIndex: Binding.constant(index), syuushiType: $syuushiType)
                         } else if (selectTag.kakeiboWhoState == 5) {
                             KakeiboKyoutuu(who: Binding.constant(3), monthScrollIndex: Binding.constant(index), syuushiType: $syuushiType)
                         } else if (selectTag.kakeiboWhoState == 6) {
                             KakeiboKyoutuu(who: Binding.constant(4), monthScrollIndex: Binding.constant(index), syuushiType: $syuushiType)
                         }
                    }
                    .tag(index)
                }
            }
            /* ページングビュースタイルに設定 */
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            .onAppear {
                LogMng.print("KakeiboTabTest: main onAppear!!")
                /* ios18の端末だと何故か他view開いた時呼ばれるので応急処置 */
                if (pathMng.getScreenName() == ScreenNames.kakeibo.toString) {
                    /* 月情報リスト更新 */
                    monthList = Common.getMonthList()
                }
            }
        }
    }
}
