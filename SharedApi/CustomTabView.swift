//
//  CustomTabView.swift
//  huuhunokakeibo
//  カスタム集計画面
//  おまけ画面。収支を入出金のメモで絞り込んだり、集計範囲を自由に変更したり出来る。
//
//  Created by 高橋洸 on 2022/01/23.
//

import SwiftUI

/* カスタム集計画面 */
struct CustomTabView: View {
    @Binding var graphHideFlg: Bool /* グラフ表示フラグ */
    @State var selectTag: Int = 1  /* 支出: 1, 収入: 2 */
    @State var startDate: Date = Date()  /* 集計開始日 */
    @State var endDate: Date = Date()  /* 集計終了日 */
    @State var isMonday: Bool = false  /* 曜日フラグ */
    @State var isTuesday: Bool = false  /* 曜日フラグ */
    @State var isWednesday: Bool = false  /* 曜日フラグ */
    @State var isThursday: Bool = false  /* 曜日フラグ */
    @State var isFriday: Bool = false  /* 曜日フラグ */
    @State var isSaturday: Bool = false  /* 曜日フラグ */
    @State var isSunday: Bool = false  /* 曜日フラグ */
    @State var searchText: String = "" /* メモ検索文字列 */
    @State var startDatePre: Date = Date() /* 変更前集計開始日 */
    @State var endDatePre: Date = Date() /* 変更前集計終了日 */
    @State private var calendarSTId: UUID = UUID() /* 集計開始日時カレンダーID */
    @State private var calendarEDId: UUID = UUID() /* 集計終了日時カレンダーID */
        
    var body: some View {
        VStack {
            VStack {
                DatePicker("集計開始日時", selection: $startDate, displayedComponents: .date)
                    .id(calendarSTId)
                    .environment(\.locale, Locale(identifier: "ja_JP"))
                    .frame(width: 230)
                    .padding(.horizontal, 10)
                    .onChange(of: startDate, perform: { value in
                        LogMng.print("pickTest: stertDatePre=\(startDatePre), startDateNext=\(value)")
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
                        LogMng.print("pickTest: endDatePre=\(endDatePre), endDateNext=\(value)")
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
                        /* 現在の値を変更前の値とする */
                        endDatePre = value
                        /* カレンダーID更新　※これをすることで日時を選択したら閉じる挙動になる */
                        calendarEDId = UUID()
                    })
            }
            .padding(.bottom, 5.0)
            .padding(.horizontal, 20.0)
            /* 各曜日のチェックボタン */
            HStack(spacing: 20) {
                CustomRadioButton(isState: $isMonday, text: "月").onTapGesture {
                    isMonday = !isMonday
                }
                CustomRadioButton(isState: $isTuesday, text: "火").onTapGesture {
                    isTuesday = !isTuesday
                }
                CustomRadioButton(isState: $isWednesday, text: "水").onTapGesture {
                    isWednesday = !isWednesday
                }
                CustomRadioButton(isState: $isThursday, text: "木").onTapGesture {
                    isThursday = !isThursday
                }
                CustomRadioButton(isState: $isFriday, text: "金").onTapGesture {
                    isFriday = !isFriday
                }
                CustomRadioButton(isState: $isSaturday, text: "土").onTapGesture {
                    isSaturday = !isSaturday
                }
                CustomRadioButton(isState: $isSunday, text: "日").onTapGesture {
                    isSunday = !isSunday
                }
            }
            .padding(.bottom, 5.0)
            .padding(.horizontal, 20.0)

            /* メモ検索機能 */
            HStack(spacing: 10) {
                Text("メモ検索").padding(.leading, 20)
                TextField("検索文字入力", text: $searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .frame(width: 200)
            }
            .padding(.bottom, 5.0)
            .padding(.horizontal, 20.0)

            /* 子View */
            CustomKyoutuu(graphHideFlg: Binding.constant(graphHideFlg), startDate: Binding.constant(startDate), endDate: Binding.constant(endDate), isMonday: Binding.constant(isMonday), isTuesday: Binding.constant(isTuesday), isWednesday: Binding.constant(isWednesday), isThursday: Binding.constant(isThursday), isFriday: Binding.constant(isFriday), isSaturday: Binding.constant(isSaturday), isSunday: Binding.constant(isSunday), searchText: Binding.constant(searchText))
        }.padding(.top, 20)
    }
}
/* 曜日絞り込みラジオボタン風チェックボタン */
struct CustomRadioButton: View {
    @Binding var isState: Bool
    var text: String
    var body: some View {
        ZStack {
            if (isState == true) {
                Circle()
                    .stroke(Color.black, style: StrokeStyle(lineWidth: 2))
                    .frame(width: 30, height: 30)
                    .foregroundColor(Color.black)
                Text(text)
                    .frame(width: 15, height: 15)
                    .font(.system(size: 12))
            } else {
                Circle()
                    .stroke(Color.gray, style: StrokeStyle(lineWidth: 2))
                    .frame(width: 30, height: 30)
                    .foregroundColor(Color.white)
                Text(text)
                    .frame(width: 15, height: 15)
                    .font(.system(size: 12))
            }
        }
    }
}
