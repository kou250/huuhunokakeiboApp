//
//  Db.swift
//  huuhunokakeibo
//  DB関連のロジック記載
//
//  Created by 高橋洸 on 2022/01/04.
//

import Foundation
import RealmSwift
import SwiftUI

/* マイグレーション処理(カラム追加、削除した時用) */
class MigrationOrg:Object {
    @objc dynamic var sampleParam : String? = nil
    
    static func migration() {
        /* 次のバージョン（カラムを追加、削除したら1プラスする） */
        let nextSchemaVersion: UInt64 = 15
        
        // マイグレーション設定
        let config = Realm.Configuration(
            schemaVersion: nextSchemaVersion,
            migrationBlock: { migration, oldSchemaVersion in
                LogMng.print(oldSchemaVersion)
                if (oldSchemaVersion < nextSchemaVersion) {
                }
            })
        Realm.Configuration.defaultConfiguration = config
    }
}

/* 年月日格納 */
struct DateYMD {
    let year: String
    let month: String
    let day: String
}

/* 集計開始日、集計終了日を年月日で格納 */
struct AggRangeYMD {
    let startOfDay: DateYMD
    let endOfDay: DateYMD
}

/* 集計開始日、集計終了日格納 */
struct AggRange {
    let startOfDay: Date
    let endOfDay: Date
}

/* グラフデータ格納 */
struct Graph {
    let categoryName: String /* カテゴリ名 */
    let iconName: String /* アイコン名 */
    let syuushi: Int /* カテゴリ別集計結果 */
    let startDegrees: Double /* 対応カテゴリのグラフの描画開始位置 */
    let endDegrees: Double /* 対応カテゴリのグラフの描画終了位置 */
    let labelOffsetX: Double /* x座標のグラフ中央からのoffset値 */
    let labelOffsetY: Double /* y座標のグラフ中央からのoffset値 */
}

/* Home画面Charts(横グラフ等)で使用 */
struct GraphYoko: Identifiable {
    var id = UUID()
    var name: String
    var value: Int
    var color: Color
}

/* DB関連の共通クラス */
class Common:Object {
    @objc dynamic var sampleParam : String? = nil
    
    /* 指定された年の集計開始日と終了日を取得 */
    static func getYear(date: Date) -> AggRange {
        var comp = Calendar
            .current.dateComponents([.year, .month, .day, .hour],
                                    from:date)
        comp.month = 1
        comp.day = 1
        comp.hour = 9
        let startOfDay = Calendar.current.date(from: comp)!
        comp.month = 12
        let lastMonth = Calendar.current.date(from: comp)!
        
        let range = Calendar.current.range(of: .day, in: .month, for: lastMonth as Date)
        let lastDay = range?.last
        comp.day = lastDay
        let endOfDay = Calendar.current.date(from: comp)!
        
        let year = AggRange(startOfDay: startOfDay, endOfDay: endOfDay)
        
        return year
    }
    
    /* 指定された月の集計開始日と終了日を取得 */
    static func getAggRange(date: Date) -> AggRange {
        var comp = Calendar
            .current.dateComponents([.year, .month, .day, .hour],
                                    from:date)
        comp.day = 1
        comp.hour = 9
        let startOfDay =  Calendar.current.date(from: comp)!
        
        let range = Calendar.current.range(of: .day, in: .month, for: startOfDay as Date)
        let lastDay = range?.last
        comp.day = lastDay
        let endOfDay = Calendar.current.date(from: comp)!
        
        let aggRange = AggRange(startOfDay: startOfDay, endOfDay: endOfDay)
        
        return aggRange
    }
    
    /* 指定された月の集計開始日と終了日を取得(集計範囲の設定反映ver) */
    static func getAggRangeWithSettingAggRange(date: Date) -> AggRange {
        /* 設定されている集計範囲の基点日を取得 */
        let setAggRangeDay = Config.getConfig().agg_base_day
        /* 指定された日時データから日(数値)を取得(不正なデータだったら今月を返す) */
        guard let day = Calendar
            .current.dateComponents([.year, .month, .day, .hour],
                                    from:date).day else {
            return getAggRange(date: Date())
        }
        if (day >= setAggRangeDay) {
            /* 設定した基点日以上だったら今月の基点日〜来月の基点日-1を集計範囲とする */
            /* カレンダーオブジェクトを使用して日付操作 */
            var comp = Calendar
                .current.dateComponents([.year, .month, .day, .hour],
                                        from:date)
            comp.day = setAggRangeDay /* 集計開始日を設定した基点日に設定 */
            comp.hour = 9 /* DBとタイムゾーンを合わせる */
            /* 集計開始日格納 */
            let startOfDay =  Calendar.current.date(from: comp)!
            /* 集計開始日を１か月後にして格納 */
            let startOfDayAddMonth = Calendar.current.date(byAdding: .month, value: 1, to: startOfDay)!
            /* 集計開始日+１か月-1日を集計終了日として格納 */
            let endOfDay = Calendar.current.date(byAdding: .day, value: -1, to: startOfDayAddMonth)!
            /* 集計範囲を月データオブジェクトに格納 */
            let aggRange = AggRange(startOfDay: startOfDay, endOfDay: endOfDay)
            
            return aggRange
        } else {
            /* 設定した基点日未満だったら先月の基点日〜今月の基点日-1を集計範囲とする */
            /* 先月のデータを取得 */
            let beforeDate = Calendar.current.date(byAdding: .month, value: -1, to: date)!
            /* カレンダーオブジェクトを使用して日付操作(先月) */
            var comp = Calendar
                .current.dateComponents([.year, .month, .day, .hour],
                                        from:beforeDate)
            comp.day = setAggRangeDay /* 集計開始日を設定した基点日に設定 */
            comp.hour = 9 /* DBとタイムゾーンを合わせる */
            /* 集計開始日格納 */
            let startOfDay =  Calendar.current.date(from: comp)!
            /* 集計開始日を１か月後にして格納 */
            let startOfDayAddMonth = Calendar.current.date(byAdding: .month, value: 1, to: startOfDay)!
            /* 集計開始日+１か月-1日を集計終了日として格納 */
            let endOfDay = Calendar.current.date(byAdding: .day, value: -1, to: startOfDayAddMonth)!
            /* 集計範囲を月データオブジェクトに格納 */
            let aggRange = AggRange(startOfDay: startOfDay, endOfDay: endOfDay)
            
            return aggRange
        }
    }
    
    /* 指定された月の集計開始日と終了日を取得 */
    static func getAggRangeYMD(date: Date) -> AggRangeYMD {
        LogMng.print("getAggRangeYMD start")
        let formatter: NumberFormatter = NumberFormatter()
        let aggRange = getAggRangeWithSettingAggRange(date: date)
        LogMng.print("getAggRangeYMD aggRange=\(aggRange)")
        /* カレンダーオブジェクトを使用して日付操作(集計開始日) */
        let compStart = Calendar
            .current.dateComponents([.year, .month, .day, .hour],
                                    from:aggRange.startOfDay)
        /* 集計開始日(YMD)オブジェクトに格納 */
        /* 年月日それぞれ文字列として格納(nullチェックもする) */
        guard let startYear = compStart.year, let startMonth = compStart.month, let startDay = compStart.day else {
            return AggRangeYMD(startOfDay: DateYMD(year: "", month: "", day: ""), endOfDay: DateYMD(year: "", month: "", day: ""))
        }
        /* 年月日それぞれ文字列として格納(nullチェックもする) */
        guard let startYearStr = formatter.string(from:NSNumber(integerLiteral:startYear)), let startMonthStr = formatter.string(from:NSNumber(integerLiteral:startMonth)), let startDayStr = formatter.string(from:NSNumber(integerLiteral:startDay)) else {
            return AggRangeYMD(startOfDay: DateYMD(year: "", month: "", day: ""), endOfDay: DateYMD(year: "", month: "", day: ""))
        }
        let startAggRangeYMD = DateYMD(year: startYearStr, month: startMonthStr, day: startDayStr)
        /* カレンダーオブジェクトを使用して日付操作(集計終了日) */
        let compEnd = Calendar
            .current.dateComponents([.year, .month, .day, .hour],
                                    from:aggRange.endOfDay)
        /* 集計終了日(YMD)オブジェクトに格納 */
        /* 年月日それぞれ定数に格納(nullチェックもする) */
        guard let endYear = compStart.year, let endMonth = compStart.month, let endDay = compEnd.day else {
            return AggRangeYMD(startOfDay: DateYMD(year: "", month: "", day: ""), endOfDay: DateYMD(year: "", month: "", day: ""))
        }
        /* 年月日それぞれ文字列として格納(nullチェックもする) */
        guard let endYearStr = formatter.string(from:NSNumber(integerLiteral:endYear)), let endMonthStr = formatter.string(from:NSNumber(integerLiteral:endMonth)), let endDayStr = formatter.string(from:NSNumber(integerLiteral:endDay)) else {
            return AggRangeYMD(startOfDay: DateYMD(year: "", month: "", day: ""), endOfDay: DateYMD(year: "", month: "", day: ""))
        }
        let endAggRangeYMD = DateYMD(year: endYearStr, month: endMonthStr, day: endDayStr)
        /* 集計範囲(YMD)オブジェクトに格納 */
        let aggRangeYMD = AggRangeYMD(startOfDay: startAggRangeYMD, endOfDay: endAggRangeYMD)
        
        return aggRangeYMD
    }
    
    /* 与えられた日付を集計開始日として使えるように時間を0とする */
    static func startDateTime(date: Date) -> Date {
        var comp = Calendar
            .current.dateComponents([.year, .month, .day, .hour], from:date)
        comp.hour = 0
        
        return Calendar.current.date(from: comp)!
    }
    
    /* 与えられた日付を集計終了日として使えるように時間を23:59:59とする */
    static func endDateTime(date: Date) -> Date {
        var comp = Calendar
            .current.dateComponents([.year, .month, .day, .hour, .minute, .second], from:date)
        comp.hour = 23
        comp.minute = 59
        comp.second = 59
        
        return Calendar.current.date(from: comp)!
    }
    
    /* 現在日時より指定年前の日付を取得する(年リスト作成に使用) */
    static func getDateAndMinusYear(minusYear: Int) -> Date {
        let calendar = Calendar(identifier: .gregorian)
        let modifiedDate = calendar.date(byAdding: .year, value: -1 * minusYear, to: Date())!
        return modifiedDate
    }
    
    /* 現在日時より指定月前の日付を取得する(月リスト作成に使用) */
    static func getDateAndMinusMonth(minusMonth: Int) -> Date {
        let calendar = Calendar(identifier: .gregorian)
        let modifiedDate = calendar.date(byAdding: .month, value: -1 * minusMonth, to: Date())!
        return modifiedDate
    }
    
    /* 年リストを取得 */
    static func getYearList() -> Array<AggRange> {
        var list = Array<AggRange>()
        for i in (0..<5).reversed() {
            let year = Common.getYear(date: Common.getDateAndMinusYear(minusYear: i))
            list.append(year)
        }
        return list
    }
    
    /* 月リストを取得 */
    static func getMonthList() -> Array<AggRange> {
        var list = Array<AggRange>()
        for i in (0..<11).reversed() {
            let month = Common.getAggRange(date: Common.getDateAndMinusMonth(minusMonth: i))
            list.append(month)
        }
        return list
    }
    
    /* 曜日をDB用にboolからintに変換 */
    static func getWeekQueryArray(array: Array<Bool>) -> Array<Int> {
        var result: Array<Int> = []
        for (index, item) in array.enumerated() {
            if (item == true) {
                result.append(index + 1)
            }
        }
        return result
    }
    
    /* 固定費一覧から固定費で使用されているカテゴリID一覧に変換 */
    static func getCategoryIdArray(fixedCostList: Results<FixedCost>) -> Array<Int> {
        var result: Array<Int> = []
        LogMng.print("getCategoryIdArray:\(fixedCostList)")
        fixedCostList.forEach { fixedCost in
            result.append(fixedCost.category_id)
        }
        return result
    }
    
    /* 指定した集計期間内にある収支に含まれるカテゴリIDの一覧を取得 */
    static func getSyuushiCategoryIds(month: AggRange, categorySize: String, syuushi_type: Int) -> Set<Int> {
        let nyuusyutukinList = Nyuusyutukin.getNyuusyutukinListMonth(month: month, syuushi_type: syuushi_type)
        var categoryIds: Set<Int> = []
        if categorySize == "large" {
            nyuusyutukinList.forEach { nyuusyutukin in
                categoryIds.insert(nyuusyutukin.large_category_id)
                categoryIds.insert(nyuusyutukin.second_large_category_id)
            }
        } else {
            nyuusyutukinList.forEach { nyuusyutukin in
                categoryIds.insert(nyuusyutukin.small_category_id)
                categoryIds.insert(nyuusyutukin.second_small_category_id)
            }
        }
        return categoryIds
    }
}

/* 大カテゴリ */
class CategoryLarge: Object {
    @objc dynamic var id = 0  /* ID */
    @objc dynamic var icon_name = ""  /* アイコン名 */
    @objc dynamic var category_name = ""  /* カテゴリ名 */
    @objc dynamic var category_type = 0  /* カテゴリタイプ(支出: 0, 収入: 1) */
    
    private static var realm = try! Realm()
    
    /* 全て取得 */
    static func all() -> Results<CategoryLarge> {
        let sortDescriptors = [
            SortDescriptor(keyPath: "id", ascending: true)
        ]
        return realm.objects(CategoryLarge.self).sorted(by: sortDescriptors)
    }
    
    /* 支出、収入のどちらかのカテゴリリストを取得 */
    static func allWithType(syuushiType: Int) -> Results<CategoryLarge> {
        let sortDescriptors = [
            SortDescriptor(keyPath: "id", ascending: true)
        ]
        return realm.objects(CategoryLarge.self).filter("category_type = \(syuushiType)").sorted(by: sortDescriptors)
    }
    
    /* カテゴリIDの配列からカテゴリオブジェクトのリストを取得 */
    static func getCategoryListById(categoryIds: Set<Int>) -> Results<CategoryLarge> {
        return realm.objects(CategoryLarge.self).filter("id IN %@", categoryIds)
    }
    
    /* 初期カテゴリを作成 */
    static func initCategoryLarge() -> Array<CategoryLarge> {
        var result = Array<CategoryLarge>()
        result.append(CategoryLarge(value:["id": 0, "icon_name": "category_syokuji", "category_name": "食事", "category_type": 0]))
        result.append(CategoryLarge(value:["id": 1, "icon_name": "category_nitiyouhin", "category_name": "日用品", "category_type": 0]))
        result.append(CategoryLarge(value:["id": 2, "icon_name": "category_syumi", "category_name": "趣味・娯楽", "category_type": 0]))
        result.append(CategoryLarge(value:["id": 3, "icon_name": "category_kyuuryou", "category_name": "給料", "category_type": 1]))
        result.append(CategoryLarge(value:["id": 4, "icon_name": "category_kousaihi", "category_name": "交際費", "category_type": 0]))
        result.append(CategoryLarge(value:["id": 5, "icon_name": "category_koutuuhi", "category_name": "交通費", "category_type": 0]))
        result.append(CategoryLarge(value:["id": 6, "icon_name": "category_ihuku", "category_name": "衣服・美容", "category_type": 0]))
        result.append(CategoryLarge(value:["id": 7, "icon_name": "category_iryou", "category_name": "健康・医療", "category_type": 0]))
        result.append(CategoryLarge(value:["id": 8, "icon_name": "category_kyouyou", "category_name": "教養", "category_type": 0]))
        result.append(CategoryLarge(value:["id": 9, "icon_name": "category_kounetuhi", "category_name": "光熱費", "category_type": 0]))
        result.append(CategoryLarge(value:["id": 10, "icon_name": "category_tuushinhi", "category_name": "通信費", "category_type": 0]))
        result.append(CategoryLarge(value:["id": 11, "icon_name": "category_jjyuutaku", "category_name": "住宅", "category_type": 0]))
        result.append(CategoryLarge(value:["id": 12, "icon_name": "category_hoken", "category_name": "保険", "category_type": 0]))
        result.append(CategoryLarge(value:["id": 13, "icon_name": "category_sonota", "category_name": "その他", "category_type": 0]))
        return result
    }
    
    /* 指定されたIDのカテゴリを取得 */
    static func getById(id: Int) -> CategoryLarge {
        guard let result = realm.objects(CategoryLarge.self).filter("id=\(id)").first else {
            return CategoryLarge()
        }
        return result
    }
    
    /* 指定されたID、カテゴリタイプのカテゴリを取得 */
    static func getByIdWithType(id: Int, syuushiType: Int) -> CategoryLarge {
        guard let result = realm.objects(CategoryLarge.self).filter("id=\(id) AND category_type=\(syuushiType)").first else {
            return CategoryLarge()
        }
        return result
    }
    
    /* 新規カテゴリの追加 */
    func addCategory(name: String, syuushiType: Int) -> Bool {
        if name == "" {
            return false
        }
        let realm = try! Realm()
        let icon_name = "category_kyuuryou"
        let category = CategoryLarge(value: ["id": createNewId(), "icon_name": icon_name as Any, "category_name": name, "category_type": syuushiType])
        LogMng.print(category)
        try! realm.write {
            realm.add(category)
        }
        return true
    }
    
    /* 新規追加カテゴリ用ID裁判 */
    private func createNewId() -> Int {
        let realm = try! Realm()
        return (realm.objects(type(of: self).self).sorted(byKeyPath: "id", ascending: false).first?.id ?? 0) + 1
    }
    
    /* プライマリーキーの設定 */
    override static func primaryKey() -> String? {
        return "id"
    }
}

/* 中カテゴリ */
class CategoryMiddle: Object {
    @objc dynamic var id = 0  /* ID */
    @objc dynamic var large_category_id = 0  /* 紐づいてる大カテゴリID */
    @objc dynamic var icon_name = ""  /* アイコン名 */
    @objc dynamic var category_name = ""  /* カテゴリ名 */
    
    private static var realm = try! Realm()
    
    /* 全て取得 */
    static func all() -> Results<CategoryMiddle> {
        let sortDescriptors = [
            SortDescriptor(keyPath: "large_category_id", ascending: true),
            SortDescriptor(keyPath: "id", ascending: true)
        ]
        return realm.objects(CategoryMiddle.self).sorted(by: sortDescriptors)
    }
    
    /* 指定された大カテゴリIDに紐づいたカテゴリ一覧を取得 */
    static func allWithLargeId(large_id: Int) -> Results<CategoryMiddle> {
        let sortDescriptors = [
            SortDescriptor(keyPath: "large_category_id", ascending: true),
            SortDescriptor(keyPath: "id", ascending: true)
        ]
        return realm.objects(CategoryMiddle.self).filter("large_category_id = \(large_id)").sorted(by: sortDescriptors)
    }
    
    /* 指定IDのカテゴリを取得 */
    static func getById(id: Int) -> CategoryMiddle {
        guard let result = realm.objects(CategoryMiddle.self).filter("id=\(id)").first else {
            return CategoryMiddle()
        }
        return result
    }
    
    /* 初期カテゴリを作成 */
    static func initCategoryMiddle() -> Array<CategoryMiddle> {
        var result = Array<CategoryMiddle>()
        result.append(CategoryMiddle(value:["id": 0, "large_category_id": 0, "icon_name": "category_syokuji", "category_name": "食事"]))
        result.append(CategoryMiddle(value:["id": 1, "large_category_id": 1, "icon_name": "category_nitiyouhin", "category_name": "日用品"]))
        result.append(CategoryMiddle(value:["id": 2, "large_category_id": 2, "icon_name": "category_syumi", "category_name": "趣味・娯楽"]))
        result.append(CategoryMiddle(value:["id": 4, "large_category_id": 4, "icon_name": "category_kousaihi", "category_name": "交際費"]))
        result.append(CategoryMiddle(value:["id": 5, "large_category_id": 5, "icon_name": "category_koutuuhi", "category_name": "交通費"]))
        result.append(CategoryMiddle(value:["id": 6, "large_category_id": 6, "icon_name": "category_ihuku", "category_name": "衣服・美容"]))
        result.append(CategoryMiddle(value:["id": 7, "large_category_id": 7, "icon_name": "category_iryou", "category_name": "健康・医療"]))
        result.append(CategoryMiddle(value:["id": 8, "large_category_id": 8, "icon_name": "category_kyouyou", "category_name": "教養"]))
        result.append(CategoryMiddle(value:["id": 9, "large_category_id": 9, "icon_name": "category_kounetuhi", "category_name": "光熱費"]))
        result.append(CategoryMiddle(value:["id": 10, "large_category_id": 10, "icon_name": "category_tuushinhi", "category_name": "通信費"]))
        result.append(CategoryMiddle(value:["id": 11, "large_category_id": 11, "icon_name": "category_jjyuutaku", "category_name": "住宅"]))
        result.append(CategoryMiddle(value:["id": 12, "large_category_id": 12, "icon_name": "category_hoken", "category_name": "保険"]))
        result.append(CategoryMiddle(value:["id": 13, "large_category_id": 13, "icon_name": "category_sonota", "category_name": "その他"]))
        return result
    }
    
    /* 新規カテゴリ追加 */
    func addCategory(large_id: Int, name: String) -> Bool {
        if name == "" {
            return false
        }
        let realm = try! Realm()
        let icon_name = realm.objects(CategoryLarge.self).filter("id=\(large_id)").first?.icon_name
        let category = CategoryMiddle(value: ["id": createNewId(), "large_category_id": large_id, "icon_name": icon_name as Any, "category_name": name])
        try! realm.write {
            realm.add(category)
        }
        return true
    }
    
    /* 新しいIDを採番します */
    private func createNewId() -> Int {
        let realm = try! Realm()
        return (realm.objects(type(of: self).self).sorted(byKeyPath: "id", ascending: false).first?.id ?? 0) + 1
    }
    
    /* プライマリーキーの設定 */
    override static func primaryKey() -> String? {
        return "id"
    }
}

/* 小カテゴリ */
class CategorySmall: Object {
    @objc dynamic var id = 0  /* ID */
    @objc dynamic var middle_category_id = 0  /* 中カテゴリID */
    @objc dynamic var icon_name = ""  /* アイコン名 */
    @objc dynamic var category_name = ""  /* カテゴリ名 */
    
    private static var realm = try! Realm()  /* Realmオブジェクト */
    
    /* 全てのカテゴリ取得 */
    static func all() -> Results<CategorySmall> {
        let sortDescriptors = [
            SortDescriptor(keyPath: "middle_category_id", ascending: true),
            SortDescriptor(keyPath: "id", ascending: true)
        ]
        return realm.objects(CategorySmall.self).sorted(by: sortDescriptors)
    }
    
    /*  空のカテゴリリスト取得 */
    static func getEmptyList() -> Results<CategorySmall> {
        return realm.objects(CategorySmall.self).filter("id = -1")
    }
    
    /* カテゴリIDの配列からカテゴリオブジェクトのリストを取得 */
    static func getCategoryListById(categoryIds: Set<Int>) -> Results<CategorySmall> {
        return realm.objects(CategorySmall.self).filter("id IN %@", categoryIds)
    }
    
    /* 初期カテゴリ登録 */
    static func initCategorySmall() -> Array<CategorySmall> {
        var result = Array<CategorySmall>()
        result.append(CategorySmall(value:["id": 0, "middle_category_id": 0, "icon_name": "category_syokuji", "category_name": "食事"]))
        result.append(CategorySmall(value:["id": 1, "middle_category_id": 1, "icon_name": "category_nitiyouhin", "category_name": "日用品"]))
        result.append(CategorySmall(value:["id": 2, "middle_category_id": 2, "icon_name": "category_syumi", "category_name": "趣味・娯楽"]))
        result.append(CategorySmall(value:["id": 4, "middle_category_id": 4, "icon_name": "category_kousaihi", "category_name": "交際費"]))
        result.append(CategorySmall(value:["id": 5, "middle_category_id": 5, "icon_name": "category_koutuuhi", "category_name": "交通費"]))
        result.append(CategorySmall(value:["id": 6, "middle_category_id": 6, "icon_name": "category_ihuku", "category_name": "衣服・美容"]))
        result.append(CategorySmall(value:["id": 7, "middle_category_id": 7, "icon_name": "category_iryou", "category_name": "健康・医療"]))
        result.append(CategorySmall(value:["id": 8, "middle_category_id": 8, "icon_name": "category_kyouyou", "category_name": "教養"]))
        result.append(CategorySmall(value:["id": 9, "middle_category_id": 9, "icon_name": "category_kounetuhi", "category_name": "光熱費"]))
        result.append(CategorySmall(value:["id": 10, "middle_category_id": 10, "icon_name": "category_tuushinhi", "category_name": "通信費"]))
        result.append(CategorySmall(value:["id": 11, "middle_category_id": 11, "icon_name": "category_jjyuutaku", "category_name": "住宅"]))
        result.append(CategorySmall(value:["id": 12, "middle_category_id": 12, "icon_name": "category_hoken", "category_name": "保険"]))
        result.append(CategorySmall(value:["id": 13, "middle_category_id": 13, "icon_name": "category_sonota", "category_name": "その他"]))
        result.append(CategorySmall(value:["id": 14, "middle_category_id": 0, "icon_name": "category_syokuji", "category_name": "外食"]))
        result.append(CategorySmall(value:["id": 15, "middle_category_id": 1, "icon_name": "category_nitiyouhin", "category_name": "ドラッグストア"]))
        result.append(CategorySmall(value:["id": 16, "middle_category_id": 2, "icon_name": "category_syumi", "category_name": "アウトドア"]))
        result.append(CategorySmall(value:["id": 17, "middle_category_id": 0, "icon_name": "category_syokuji", "category_name": "特別な外食"]))
        result.append(CategorySmall(value:["id": 18, "middle_category_id": 1, "icon_name": "category_nitiyouhin", "category_name": "歯ブラシ"]))
        result.append(CategorySmall(value:["id": 19, "middle_category_id": 2, "icon_name": "category_syumi", "category_name": "テント"]))
        return result
    }
    
    /* 指定の小カテゴリ取得 */
    static func getById(id: Int) -> CategorySmall {
        guard let result = realm.objects(CategorySmall.self).filter("id=\(id)").first else {
            return CategorySmall()
        }
        return result
    }
    
    /* 指定された中カテゴリIDに紐づく小カテゴリを全て取得 */
    static func allWithMiddleId(middle_id: Int) -> Results<CategorySmall> {
        let sortDescriptors = [
            SortDescriptor(keyPath: "middle_category_id", ascending: true),
            SortDescriptor(keyPath: "id", ascending: true)
        ]
        return realm.objects(CategorySmall.self).filter("middle_category_id = \(middle_id)").sorted(by: sortDescriptors)
    }
    
    /* 新規カテゴリ登録 */
    func addCategory(middle_id: Int, name: String) -> Bool {
        if name == "" {
            return false
        }
        let realm = try! Realm()
        let icon_name = realm.objects(CategoryMiddle.self).filter("id=\(middle_id)").first?.icon_name
        let category = CategorySmall(value: ["id": createNewId(), "middle_category_id": middle_id, "icon_name": icon_name as Any, "category_name": name])
        try! realm.write {
            realm.add(category)
        }
        return true
    }
    
    /* カテゴリ編集 */
    static func editCaetgory(id: Int, middle_category_id: Int, category_name: String) -> Bool {
        LogMng.print("カテゴリEdit editCaetgory : smallId=\(id), middleId=\(middle_category_id)")
        if id < 0 || middle_category_id < 0 || category_name == "" {
            return false
        }
        guard let obj = realm.objects(CategorySmall.self).filter("id = \(id)").first else {
            return false
        }
        guard let middleObj = realm.objects(CategoryMiddle.self).filter("id = \(middle_category_id)").first  else {
            return false
        }
        try! realm.write {
            obj.middle_category_id = middle_category_id
            obj.icon_name = middleObj.icon_name
            obj.category_name = category_name
        }
        
        return true
    }
    
    /* 新しいIDを採番します */
    private func createNewId() -> Int {
        let realm = try! Realm()
        return (realm.objects(type(of: self).self).sorted(byKeyPath: "id", ascending: false).first?.id ?? 0) + 1
    }
    
    /* プライマリーキーの設定 */
    override static func primaryKey() -> String? {
        return "id"
    }
}

/* 入出金 */
class Nyuusyutukin: Object {
    @objc dynamic var id = 0  /* ID */
    @objc dynamic var large_category_id = 0  /* 大カテゴリID */
    @objc dynamic var middle_category_id = 0  /* 中カテゴリID */
    @objc dynamic var small_category_id = 0  /* 小カテゴリID */
    @objc dynamic var second_large_category_id = 0  /* 大サブカテゴリID */
    @objc dynamic var second_middle_category_id = 0  /* 中サブカテゴリID */
    @objc dynamic var second_small_category_id = 0  /* 小サブカテゴリID */
    @objc dynamic var category_size = ""  /* カテゴリサイズ(large, middle, small) */
    @objc dynamic var syuushi_type = 0 /* 収支タイプ(支出: 0, 収支: 1) */
    @objc dynamic var who = -1  /* 誰の(妻:0、夫:1、妻共通:2、夫共通:3、共通:4) */
    @objc dynamic var date = Date()  /* 日付 */
    @objc dynamic var nyuusyutukin = 0  /* 入出金 */
    @objc dynamic var memo = ""  /* メモ(ect:誕生日プレゼントのネックレス) */
    @objc dynamic var delete_flg = false  /* 削除フラグ */
    @objc dynamic var week = 0  /* 曜日(日:0、月:1、火:2、水:3、木:4、金:5、土:6) */
    @objc dynamic var hurikae_flg = false  /* 振替フラグ */
    @objc dynamic var to_who = -1  /* 誰へ(振替機能用) */
    
    private static var realm = try! Realm()  /* Realmオブジェクト */
    
    /* 全ての入出金取得 */
    static func all() -> Results<Nyuusyutukin> {
        let sortDescriptors = [
            SortDescriptor(keyPath: "date", ascending: false),
            SortDescriptor(keyPath: "id", ascending: true)
        ]
        return realm.objects(Nyuusyutukin.self).filter("delete_flg = false").sorted(by: sortDescriptors)
    }
    
    /* 指定期間の入出金一覧取得 */
    static func getNyuusyutukinListMonth(month: AggRange, syuushi_type: Int) -> Results<Nyuusyutukin> {
        return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND date >= %@ AND date <= %@ AND syuushi_type = %@ AND hurikae_flg = false", Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay), syuushi_type)
    }
    
    /* 初期化用 */
    static func initList() -> Results<Nyuusyutukin> {
        return realm.objects(Nyuusyutukin.self).filter("who=-1")
    }
    
    /* 指定の集計期間、カテゴリIDの入出金を取得 */
    static func allWithCategoryId(who: Int, month: AggRange, categorySize: String, category_id: Int) -> Results<Nyuusyutukin> {
        LogMng.print("who:\(who), month:\(month), categorySize:\(categorySize), category_id:\(category_id)")
        /* 全員 */
        if (who == 0) {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (large_category_id = %@ OR second_large_category_id = %@) AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay))
            /* 中カテゴリ */
            case "middle":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (middle_category_id = %@ OR second_middle_category_id = %@) AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay))
            /* 小カテゴリ */
            case "small":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (small_category_id = %@ OR second_small_category_id = %@) AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay))
            default:
                return Nyuusyutukin.all().filter("large_category_id = -2")
            }
        /* 共通 */
        } else if (who == 6) {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (large_category_id = %@ OR second_large_category_id = %@) AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay))
            /* 中カテゴリ */
            case "middle":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (middle_category_id = %@ OR second_middle_category_id = %@) AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay))
            /* 小カテゴリ */
            case "small":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (small_category_id = %@ OR second_small_category_id = %@) AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay))
            default:
                return Nyuusyutukin.all().filter("large_category_id = -2")
            }
        /* 妻、夫、妻共通、夫共通 */
        } else {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (large_category_id = %@ OR second_large_category_id = %@) AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, (who - 1), Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay))
            /* 中カテゴリ */
            case "middle":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (middle_category_id = %@ OR second_middle_category_id = %@) AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, (who - 1), Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay))
            /* 小カテゴリ */
            case "small":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (small_category_id = %@ OR second_small_category_id = %@) AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, (who - 1), Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay))
            default:
                return Nyuusyutukin.all().filter("large_category_id = -2")
            }
        }
    }
    
    /* 指定の集計期間、曜日のカテゴリIDの入出金を取得(カスタム集計) */
    static func allWithCategoryIdCustom(who: Int, startDate: Date, endDate: Date, categorySize: String, weekArray: Array<Bool>, category_id: Int, searchText: String) -> Results<Nyuusyutukin> {
        //LogMng.print("who:\(who), startDate:\(startDate), endDate:\(endDate), categorySize:\(categorySize), weekArray:\(weekArray), searchText\(searchText), category_id:\(category_id)")
        /* Boolの配列をSQL用にintの配列に変換 */
        let weekArrayInt = Common.getWeekQueryArray(array: weekArray)
        /* メモ絞り込みのSQLを格納する変数の宣言(検索のテキストが空だったら絞り込みしない) */
        var addSearchTextSQL = ""
        if (searchText.count > 0) {
            addSearchTextSQL = "AND memo CONTAINS %@"
        }
        /* 全員 */
        if (who == 0) {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND date >= %@ AND date <= %@ AND (large_category_id = %@ OR second_large_category_id = %@) AND hurikae_flg = false \(addSearchTextSQL)",Common.startDateTime(date: startDate), Common.endDateTime(date: endDate), category_id, category_id, searchText)
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND date >= %@ AND date <= %@ AND (large_category_id = %@ OR second_large_category_id = %@) AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", Common.startDateTime(date: startDate), Common.endDateTime(date: endDate), category_id, category_id,  weekArrayInt, searchText)
                }
            /* 中カテゴリ */
            case "middle":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND date >= %@ AND date <= %@ AND (middle_category_id = %@ OR second_middle_category_id = %@) AND hurikae_flg = false \(addSearchTextSQL)", Common.startDateTime(date: startDate), Common.endDateTime(date: endDate), category_id, category_id, searchText)
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND date >= %@ AND date <= %@ AND (middle_category_id = %@ OR second_middle_category_id = %@) AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", Common.startDateTime(date: startDate), Common.endDateTime(date: endDate), category_id, category_id,  weekArrayInt, searchText)
                }
            /* 小カテゴリ */
            case "small":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND date >= %@ AND date <= %@ AND (small_category_id = %@ OR second_small_category_id = %@) AND hurikae_flg = false \(addSearchTextSQL)", Common.startDateTime(date: startDate), Common.endDateTime(date: endDate), category_id, category_id, searchText)
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND date >= %@ AND date <= %@ AND (small_category_id = %@ OR second_small_category_id = %@) AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", Common.startDateTime(date: startDate), Common.endDateTime(date: endDate), category_id, category_id, weekArrayInt, searchText)
                }
            default:
                return Nyuusyutukin.all().filter("id = -1") /* 空のリストを取得 */
            }
        /* 共通 */
        } else if (who == 6) {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND date >= %@ AND date <= %@ AND (large_category_id = %@ OR second_large_category_id = %@) AND (who = 2 OR who = 3) AND hurikae_flg = false \(addSearchTextSQL)", Common.startDateTime(date: startDate), Common.startDateTime(date: endDate), category_id, category_id, searchText)
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND date >= %@ AND date <= %@ AND (large_category_id = %@ OR second_large_category_id = %@) AND (who = 2 OR who = 3) AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", Common.startDateTime(date: startDate), Common.startDateTime(date: endDate), category_id, category_id,  weekArrayInt, searchText)
                }
            /* 中カテゴリ */
            case "middle":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND date >= %@ AND date <= %@ AND (middle_category_id = %@ OR second_middle_category_id = %@) AND (who = 2 OR who = 3) AND hurikae_flg = false \(addSearchTextSQL)", Common.startDateTime(date: startDate), Common.startDateTime(date: endDate), category_id, category_id, searchText)
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND date >= %@ AND date <= %@ AND (middle_category_id = %@ OR second_middle_category_id = %@) AND (who = 2 OR who = 3) AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", Common.startDateTime(date: startDate), Common.startDateTime(date: endDate), category_id, category_id,  weekArrayInt, searchText)
                }
            /* 小カテゴリ */
            case "small":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND date >= %@ AND date <= %@ AND (small_category_id = %@ OR second_small_category_id = %@) AND (who = 2 OR who = 3) AND hurikae_flg = false \(addSearchTextSQL)", Common.startDateTime(date: startDate), Common.startDateTime(date: endDate), category_id, category_id, searchText)
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false  AND date >= %@ AND date <= %@ AND (small_category_id = %@ OR second_small_category_id = %@) AND (who = 2 OR who = 3) AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", Common.startDateTime(date: startDate), Common.startDateTime(date: endDate), category_id, category_id,  weekArrayInt, searchText)
                }
            default:
                return Nyuusyutukin.all().filter("true = false") /* 空のリストを取得 */
            }
        /* 妻、夫、妻共通、夫共通 */
        } else {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND date >= %@ AND date <= %@ AND (large_category_id = %@ OR second_large_category_id = %@) AND who = %@ AND hurikae_flg = false \(addSearchTextSQL)", Common.startDateTime(date: startDate), Common.startDateTime(date: endDate), category_id, category_id, (who - 1), searchText)
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND date >= %@ AND date <= %@ AND (large_category_id = %@ OR second_large_category_id = %@) AND who = %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", Common.startDateTime(date: startDate), Common.startDateTime(date: endDate), category_id, category_id, (who - 1), weekArrayInt, searchText)
                }
            /* 中カテゴリ */
            case "middle":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND date >= %@ AND date <= %@ AND (middle_category_id = %@ OR second_middle_category_id = %@) AND who = %@ AND hurikae_flg = false \(addSearchTextSQL)", Common.startDateTime(date: startDate), Common.startDateTime(date: endDate), category_id, category_id, (who - 1), searchText)
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND date >= %@ AND date <= %@ AND (middle_category_id = %@ OR second_middle_category_id = %@) AND who = %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", Common.startDateTime(date: startDate), Common.startDateTime(date: endDate), category_id, category_id, (who - 1), weekArrayInt, searchText)
                }
            /* 小カテゴリ */
            case "small":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND date >= %@ AND date <= %@ AND (small_category_id = %@ OR second_small_category_id = %@) AND who = %@ AND hurikae_flg = false \(addSearchTextSQL)",  Common.startDateTime(date: startDate), Common.startDateTime(date: endDate), category_id, category_id, (who - 1), searchText)
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND date >= %@ AND date <= %@ AND (small_category_id = %@ OR second_small_category_id = %@) AND who = %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", Common.startDateTime(date: startDate), Common.startDateTime(date: endDate), category_id, category_id, (who - 1), weekArrayInt, searchText)
                }
            default:
                return Nyuusyutukin.all().filter("true = false")
            }
        }
    }
    
    /* 指定の集計期間、曜日の支出or収入の入出金の合計を取得(カスタム集計用) */
    static func getNyuusyutukinMonthSumCustom(who: Int, startDate: Date, endDate: Date, categorySize: String, weekArray: Array<Bool>, searchText: String) -> Int {
        /* 集計開始日、集計終了日を時間情報を切り捨てオブジェクトに格納 */
        let month = AggRange(startOfDay: Common.startDateTime(date: startDate), endOfDay: Common.endDateTime(date: endDate))
        /* Boolの配列をSQL用にintの配列に変換 */
        let weekArrayInt = Common.getWeekQueryArray(array: weekArray)
        LogMng.print("getNyusyutikinMonthSumCustom:who:\(who), month:\(month), categorySize:\(categorySize), week:\(weekArrayInt), count:\(weekArrayInt.count), searchText:\(searchText)")
        /* メモ絞り込みのSQLを格納する変数の宣言(検索のテキストが空だったら絞り込みしない) */
        var addSearchTextSQL = ""
        if (searchText.count > 0) {
            addSearchTextSQL = "AND memo CONTAINS %@"
        }
        /* 全員 */
        if (who == 0) {
            /* 曜日指定なし */
            if (weekArrayInt.count == 0) {
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND %K = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", "category_size", categorySize, month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
            /* 曜日指定あり */
            } else {
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND %K = %@ AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", "category_size", categorySize, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
            }
        /* 共通 */
        } else if (who == 6) {
            /* 曜日指定なし */
            if (weekArrayInt.count == 0) {
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND %K = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", "category_size", categorySize, month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
            /* 曜日指定あり */
            } else {
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND %K = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", "category_size", categorySize, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
            }
        /* 妻、夫、妻共通、夫共通 */
        } else {
            /* 曜日指定なし */
            if (weekArrayInt.count == 0) {
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND %K = %@ AND who= %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", "category_size", categorySize, (who - 1), month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
            /* 曜日指定あり */
            } else {
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND %K = %@ AND who= %@ AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", "category_size", categorySize, (who - 1), month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
            }
        }
    }
    
    /* 指定された月の支出or収入の合計取得 */
    static func getNyuusyutukinMonthSum(who: Int, month: AggRange, syuushiType: Int) -> Int {
        LogMng.print("who:\(who), month:\(month), syuushiType:\(syuushiType)")
        /* 全員 */
        if (who == 0) {
            return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND syuushi_type = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", syuushiType, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
        /* 共通 */
        } else if (who == 6) {
            return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND syuushi_type = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false", syuushiType, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
        /* 妻、夫、妻共通、夫共通 */
        } else {
            return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND syuushi_type = %@ AND who= %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", syuushiType, (who - 1), Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
        }
    }
    
    /* 指定された月、カテゴリの支出or収入の合計を取得(メインカテゴリ) */
    static func getNyuusyutukinMonthMainCategorySum(who: Int, month: AggRange, categorySize: String, category_id: Int) -> Int {
        LogMng.print("categoryMainSumTest: who:\(who), month:\(month), categorySize:\(categorySize), category_id:\(category_id)")
        /* 全員 */
        if (who == 0) {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND large_category_id = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            /* 中カテゴリ */
            case "middle":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND middle_category_id = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            /* 小カテゴリ */
            case "small":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND small_category_id = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            default:
                return -1
            }
        /* 共通 */
        } else if (who == 6) {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND large_category_id = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            /* 中カテゴリ */
            case "middle":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND middle_category_id = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            /* 小カテゴリ */
            case "small":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND small_category_id = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            default:
                return -1
            }
        /* 妻、夫、妻共通、夫共通 */
        } else {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND large_category_id = %@ AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, (who - 1), Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            /* 中カテゴリ */
            case "middle":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND middle_category_id = %@ AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, (who - 1), Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            /* 小カテゴリ */
            case "small":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND small_category_id = %@ AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, (who - 1), Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            default:
                return -1
            }
        }
    }
    
    /* 指定された月、カテゴリの支出or収入の合計を取得(サブカテゴリ) */
    static func getNyuusyutukinMonthSubCategorySum(who: Int, month: AggRange, categorySize: String, category_id: Int) -> Int {
        LogMng.print("categorySubSumTest: who:\(who), month:\(month), categorySize:\(categorySize), category_id:\(category_id)")
        /* 全員 */
        if (who == 0) {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND  large_category_id <> %@ AND second_large_category_id = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            /* 中カテゴリ */
            case "middle":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND  middle_category_id <> %@ AND second_middle_category_id = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            /* 小カテゴリ */
            case "small":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND  small_category_id <> %@ AND second_small_category_id = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            default:
                return -1
            }
        /* 共通 */
        } else if (who == 6) {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND  large_category_id <> %@ AND second_large_category_id = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            /* 中カテゴリ */
            case "middle":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND  middle_category_id <> %@ AND second_middle_category_id = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            /* 小カテゴリ */
            case "small":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND  small_category_id <> %@ AND second_small_category_id = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            default:
                return -1
            }
        /* 妻、夫、妻共通、夫共通 */
        } else {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND  large_category_id <> %@ AND second_large_category_id = %@ AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, (who - 1), Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            /* 中カテゴリ */
            case "middle":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND  middle_category_id <> %@ AND second_middle_category_id = %@ AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, (who - 1), Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            /* 小カテゴリ */
            case "small":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND  small_category_id <> %@ AND second_small_category_id = %@ AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, (who - 1), Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            default:
                return -1
            }
        }
    }
    
    /* 指定された月、カテゴリの支出or収入の合計を取得(メインAndサブカテゴリ) */
    static func getNyuusyutukinMonthCategorySum(who: Int, month: AggRange, categorySize: String, category_id: Int) -> Int {
        LogMng.print("categorySumTest: who:\(who), month:\(month), categorySize:\(categorySize), category_id:\(category_id)")
        /* 全員 */
        if (who == 0) {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND  (large_category_id = %@ OR second_large_category_id = %@) AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            /* 中カテゴリ */
            case "middle":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND  (middle_category_id = %@ OR second_middle_category_id = %@) AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            /* 小カテゴリ */
            case "small":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND  (small_category_id = %@ OR second_small_category_id = %@) AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            default:
                return -1
            }
        /* 共通 */
        } else if (who == 6) {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND  (large_category_id = %@ OR second_large_category_id = %@) AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            /* 中カテゴリ */
            case "middle":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND  (middle_category_id = %@ OR second_middle_category_id = %@) AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            /* 小カテゴリ */
            case "small":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND  (small_category_id = %@ OR second_small_category_id = %@) AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            default:
                return -1
            }
        /* 妻、夫、妻共通、夫共通 */
        } else {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND  (large_category_id = %@ OR second_large_category_id = %@) AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, (who - 1), Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            /* 中カテゴリ */
            case "middle":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND  (middle_category_id = %@ OR second_middle_category_id = %@) AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, (who - 1), Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            /* 小カテゴリ */
            case "small":
                return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND  (small_category_id = %@ OR second_small_category_id = %@) AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false", category_id, category_id, (who - 1), Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay)).sum(ofProperty: "nyuusyutukin")
            default:
                return -1
            }
        }
    }
    
    /* 指定された集計期間、メインカテゴリ、曜日の支出or収入の合計を取得(カスタム集計) */
    static func getNyuusyutukinMonthMainCategorySumCustom(who: Int, startDate: Date, endDate: Date, categorySize: String, category_id: Int, weekArray: Array<Bool>, searchText: String) -> Int {
        LogMng.print("categoryMainSumCustomTest: who:\(who), startDate:\(startDate), categorySize:\(categorySize), category_id:\(category_id)")
        /* 集計開始日、集計終了日を時間情報を切り捨てオブジェクトに格納 */
        let month = AggRange(startOfDay: Common.startDateTime(date: startDate), endOfDay: Common.endDateTime(date: endDate))
        /* Boolの配列をSQL用にintの配列に変換 */
        let weekArrayInt = Common.getWeekQueryArray(array: weekArray)
        let formatter = DateFormatter()
        LogMng.print("formatDate = \(formatter.string(from:startDate))")
        LogMng.print("who:\(who), month:\(month), categorySize:\(categorySize), category_id:\(category_id), weekArrayInt:\(weekArrayInt)")
        /* メモ絞り込みのSQLを格納する変数の宣言(検索のテキストが空だったら絞り込みしない) */
        var addSearchTextSQL = ""
        if (searchText.count > 0) {
            addSearchTextSQL = "AND memo CONTAINS %@"
        }
        /* 全員 */
        if (who == 0) {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND large_category_id = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND large_category_id = %@ AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            /* 中カテゴリ */
            case "middle":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND middle_category_id = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND middle_category_id = %@ AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            /* 小カテゴリ */
            case "small":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND small_category_id = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND small_category_id = %@ AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            default:
                return -1
            }
        /* 共通 */
        } else if (who == 6) {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND large_category_id = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND large_category_id = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            /* 中カテゴリ */
            case "middle":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND middle_category_id = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND middle_category_id = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            /* 小カテゴリ */
            case "small":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND small_category_id = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND small_category_id = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            default:
                return -1
            }
        /* 妻、夫、妻共通、夫共通 */
        } else {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND large_category_id = %@ AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, (who - 1), month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND large_category_id = %@ AND who = %@ AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, (who - 1), month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            /* 中カテゴリ */
            case "middle":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND middle_category_id = %@ AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, (who - 1), month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND middle_category_id = %@ AND who = %@ AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, (who - 1), month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            /* 小カテゴリ */
            case "small":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND small_category_id = %@ AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, (who - 1), month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND small_category_id = %@ AND who = %@ AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, (who - 1), month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            default:
                return -1
            }
        }
    }
    
    /* 指定された集計期間、サブカテゴリ、曜日の支出or収入の合計を取得(カスタム集計) */
    static func getNyuusyutukinMonthSubCategorySumCustom(who: Int, startDate: Date, endDate: Date, categorySize: String, category_id: Int, weekArray: Array<Bool>, searchText: String) -> Int {
        /* 集計開始日、集計終了日を時間情報を切り捨てオブジェクトに格納 */
        let month = AggRange(startOfDay: Common.startDateTime(date: startDate), endOfDay: Common.endDateTime(date: endDate))
        /* Boolの配列をSQL用にintの配列に変換 */
        let weekArrayInt = Common.getWeekQueryArray(array: weekArray)
        let formatter = DateFormatter()
        LogMng.print("formatDate = \(formatter.string(from:startDate))")
        LogMng.print("who:\(who), month:\(month), categorySize:\(categorySize), category_id:\(category_id), weekArrayInt:\(weekArrayInt)")
        /* メモ絞り込みのSQLを格納する変数の宣言(検索のテキストが空だったら絞り込みしない) */
        var addSearchTextSQL = ""
        if (searchText.count > 0) {
            addSearchTextSQL = "AND memo CONTAINS %@"
        }
        /* 全員 */
        if (who == 0) {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND large_category_id <> %@ AND second_large_category_id = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND large_category_id <> %@ AND second_large_category_id = %@ AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            /* 中カテゴリ */
            case "middle":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND middle_category_id <> %@ AND second_middle_category_id = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND middle_category_id <> %@ AND second_middle_category_id = %@ AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            /* 小カテゴリ */
            case "small":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND small_category_id <> %@ AND second_small_category_id = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND small_category_id <> %@ AND second_small_category_id = %@ AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            default:
                return -1
            }
        /* 共通 */
        } else if (who == 6) {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND large_category_id <> %@ AND second_large_category_id = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND large_category_id <> %@ AND second_large_category_id = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            /* 中カテゴリ */
            case "middle":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND middle_category_id <> %@ AND second_middle_category_id = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id,  month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND middle_category_id <> %@ AND second_middle_category_id = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            /* 小カテゴリ */
            case "small":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND small_category_id <> %@ AND second_small_category_id = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND small_category_id <> %@ AND second_small_category_id = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            default:
                return -1
            }
        /* 妻、夫、妻共通、夫共通 */
        } else {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND large_category_id <> %@ AND second_large_category_id = %@ AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, (who - 1), month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND large_category_id <> %@ AND second_large_category_id = %@ AND who = %@ AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, (who - 1), month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            /* 中カテゴリ */
            case "middle":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND middle_category_id <> %@ AND second_middle_category_id = %@ AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, (who - 1), month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND middle_category_id <> %@ AND second_middle_category_id = %@ AND who = %@ AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, (who - 1), month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            /* 小カテゴリ */
            case "small":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND small_category_id <> %@ AND second_small_category_id = %@ AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, (who - 1), month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND small_category_id <> %@ AND second_small_category_id = %@ AND who = %@ AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, (who - 1), month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            default:
                return -1
            }
        }
    }
    
    /* 指定された集計期間、メインANDサブカテゴリ、曜日の支出or収入の合計を取得(カスタム集計) */
    static func getNyuusyutukinMonthCategorySumCustom(who: Int, startDate: Date, endDate: Date, categorySize: String, category_id: Int, weekArray: Array<Bool>, searchText: String) -> Int {
        /* 集計開始日、集計終了日を時間情報を切り捨てオブジェクトに格納 */
        let month = AggRange(startOfDay: Common.startDateTime(date: startDate), endOfDay: Common.endDateTime(date: endDate))
        /* Boolの配列をSQL用にintの配列に変換 */
        let weekArrayInt = Common.getWeekQueryArray(array: weekArray)
        let formatter = DateFormatter()
        LogMng.print("formatDate = \(formatter.string(from:startDate))")
        LogMng.print("who:\(who), month:\(month), categorySize:\(categorySize), category_id:\(category_id), weekArrayInt:\(weekArrayInt)")
        /* メモ絞り込みのSQLを格納する変数の宣言(検索のテキストが空だったら絞り込みしない) */
        var addSearchTextSQL = ""
        if (searchText.count > 0) {
            addSearchTextSQL = "AND memo CONTAINS %@"
        }
        /* 全員 */
        if (who == 0) {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (large_category_id = %@ OR second_large_category_id = %@) AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (large_category_id = %@ OR second_large_category_id = %@) AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            /* 中カテゴリ */
            case "middle":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (middle_category_id = %@ OR second_middle_category_id = %@) AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (middle_category_id = %@ OR second_middle_category_id = %@) AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            /* 小カテゴリ */
            case "small":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (small_category_id = %@ OR second_small_category_id = %@) AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (small_category_id = %@ OR second_small_category_id = %@) AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            default:
                return -1
            }
        /* 共通 */
        } else if (who == 6) {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (large_category_id = %@ OR second_large_category_id = %@) AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (large_category_id = %@ OR second_large_category_id = %@) AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            /* 中カテゴリ */
            case "middle":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (middle_category_id = %@ OR second_middle_category_id = %@) AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id,  month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (middle_category_id = %@ OR second_middle_category_id = %@) AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            /* 小カテゴリ */
            case "small":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (small_category_id = %@ OR second_small_category_id = %@) AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (small_category_id = %@ OR second_small_category_id = %@) AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            default:
                return -1
            }
        /* 妻、夫、妻共通、夫共通 */
        } else {
            switch (categorySize) {
            /* 大カテゴリ */
            case "large":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (large_category_id = %@ OR second_large_category_id = %@) AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, (who - 1), month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (large_category_id = %@ OR second_large_category_id = %@) AND who = %@ AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, (who - 1), month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            /* 中カテゴリ */
            case "middle":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (middle_category_id = %@ OR second_middle_category_id = %@) AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, (who - 1), month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (middle_category_id = %@ OR second_middle_category_id = %@) AND who = %@ AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, (who - 1), month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            /* 小カテゴリ */
            case "small":
                /* 曜日指定なし */
                if (weekArrayInt.count == 0) {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (small_category_id = %@ OR second_small_category_id = %@) AND who = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, (who - 1), month.startOfDay, month.endOfDay, searchText).sum(ofProperty: "nyuusyutukin")
                /* 曜日指定あり */
                } else {
                    return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (small_category_id = %@ OR second_small_category_id = %@) AND who = %@ AND date >= %@ AND date <= %@ AND week IN %@ AND hurikae_flg = false \(addSearchTextSQL)", category_id, category_id, (who - 1), month.startOfDay, month.endOfDay, weekArrayInt, searchText).sum(ofProperty: "nyuusyutukin")
                }
            default:
                return -1
            }
        }
    }
    
    /* 指定IDの入出金を取得 */
    static func getById(id: Int) -> Nyuusyutukin {
        guard let result = realm.objects(Nyuusyutukin.self).filter("id=\(id)").first else {
            return Nyuusyutukin()
        }
        return result
    }
    
    /* バグがありシンプルに夫と妻の収支を足す仕様に変更 */
    /* 全体の収支の総計を取得 */
    /*
    static func getZentaiSouAll() -> Int {
        return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND hurikae_flg = false").sum(ofProperty: "nyuusyutukin")
    }
    */
    
    /* 妻の収支の総計を取得 */
    static func getWifeSouAll() -> Int {
        return getWifeSouAllSyushi() - getWifeSouAllHurikae()
    }
    
    /* 妻の収支の総計の振替以外の部分を取得 */
    private static func getWifeSouAllSyushi() -> Int {
        return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (who=0 OR who=2)").sum(ofProperty: "nyuusyutukin")
    }
    
    /* 妻の収支の総計の振替部分を取得 */
    private static func getWifeSouAllHurikae() -> Int {
        return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND ((hurikae_flg = true AND to_who=0) OR (hurikae_flg = true AND to_who=2))").sum(ofProperty: "nyuusyutukin")
    }
    
    /* 夫の収支の総計を取得 */
    static func getHusbandSouAll() -> Int {
        return getHusbandSouAllSyushi() - getHusbandSouAllHurikae()
    }
    
    /* 夫の収支の総計の振替以外の部分を取得 */
    private static func getHusbandSouAllSyushi() -> Int {
        return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND (who=1 OR who=3)").sum(ofProperty: "nyuusyutukin")
    }
    
    /* 夫の収支の総計の振替部分を取得 */
    private static func getHusbandSouAllHurikae() -> Int {
        return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND ((hurikae_flg = true AND to_who=1) OR (hurikae_flg = true AND to_who=3))").sum(ofProperty: "nyuusyutukin")
    }
    
    /* 指定された月、誰かの使用額取得(固定費は除外) */
    static func getNyuusyutukinUse(who: Int, month: AggRange) -> Int {
        LogMng.print("who:\(who), month:\(month)")
        /* 固定費を除外する為固定費のカテゴリ一覧を取得 */
        let categoryArray = Common.getCategoryIdArray(fixedCostList: FixedCost.allWithWho(who: who, costType: 0))
        /* 全員 */
        if (who == 0) {
            return 0
            /* バグがありシンプルに夫と妻の使用額を足す仕様に変更 */
            //return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND %K = %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false AND NOT (small_category_id IN %@)", "categorySize", "small", Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay), categoryArray).sum(ofProperty: "nyuusyutukin")
        /* 共通 */
        } else if (who == 6) {
            return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND %K = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false AND NOT (small_category_id IN %@)", "syuushi_type", 0, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay), categoryArray).sum(ofProperty: "nyuusyutukin")
        /* 妻、夫、妻共通、夫共通 */
        } else {
            return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND %K = %@ AND who= %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false AND NOT (small_category_id IN %@)", "syuushi_type", 0, (who - 1), Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay), categoryArray).sum(ofProperty: "nyuusyutukin")
        }
    }
    
    /* 指定された月、誰かの使用額取得(固定費or変動費のみ) */
    static func getNyuusyutukinFixedCostUse(who: Int, month: AggRange, costType: Int) -> Int {
        LogMng.print("who:\(who), month:\(month), costType:\(costType)")
        /* 固定費を除外する為固定費のカテゴリ一覧を取得 */
        let categoryArray = Common.getCategoryIdArray(fixedCostList: FixedCost.allWithWho(who: who, costType: costType))
        /* 全員 */
        if (who == 0) {
            return 0
        /* 共通 */
        } else if (who == 6) {
            return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND %K = %@ AND (who = 2 OR who = 3) AND date >= %@ AND date <= %@ AND hurikae_flg = false AND small_category_id IN %@", "syuushi_type", 0, Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay), categoryArray).sum(ofProperty: "nyuusyutukin")
        /* 妻、夫、妻共通、夫共通 */
        } else {
            return realm.objects(Nyuusyutukin.self).filter("delete_flg = false AND %K = %@ AND who= %@ AND date >= %@ AND date <= %@ AND hurikae_flg = false AND small_category_id IN %@", "syuushi_type", 0, (who - 1), Common.startDateTime(date: month.startOfDay), Common.endDateTime(date: month.endOfDay), categoryArray).sum(ofProperty: "nyuusyutukin")
        }
    }
    
    /* ホーム画面のグラフに使用するデータを取得(大カテゴリで集計) */
    static func getGraphDataHome(who: Int, month: AggRange = Common.getAggRangeWithSettingAggRange(date: Date())) -> Array<Graph> {
        LogMng.print("getGraphDataHomeTest: month=\(month)")
        let categoryIds = Common.getSyuushiCategoryIds(month: month, categorySize: "large", syuushi_type: 0)
        let categoryLargeList = CategoryLarge.getCategoryListById(categoryIds: categoryIds)
        var list = Array<Graph>()
        var allSyuushi = 0 /* 修正合計初期化 */
        /* 小カテゴリ毎カテゴリ名と収支を取得、収支の合計も計算しておく(サブ/メインカテゴリ集計合算) */
        categoryLargeList.forEach { categoryLarge in
            let syuushi = getNyuusyutukinMonthCategorySum(who: who, month: month, categorySize: "large", category_id: categoryLarge.id)
            list.append(Graph(categoryName: categoryLarge.category_name, iconName: categoryLarge.icon_name, syuushi: syuushi, startDegrees: 0, endDegrees: 0, labelOffsetX: 0, labelOffsetY: 0))
            allSyuushi = allSyuushi + syuushi
        }
        /* 収支ない時はこれ以降の処理は行わない */
        if (allSyuushi == 0) {
            return Array<Graph>()
        }
        /* 収支が高い順にソート(同順の場合は名前順) */
        list.sort(by: {
            ($0.syuushi,$0.categoryName) < ($1.syuushi,$1.categoryName)
        })
        LogMng.print("listt:\(list)")
        var resultList = Array<Graph>() /* 最終的に返すリストを作成 */
        var otherSyuushi = 0 /* その他収支初期化 */
        var beforeEndDegrees = 0.0 /* ２回目以降の度の計算の為に前回の度を残しとく */
        var sumDegrees = 0.0 /* 度の合計 */
        for (index, result) in list.enumerated() {
            /* 収支0のカテゴリはグラフに載せない */
            if (result.syuushi == 0) {
                break
            }
            /* ランキング５位までの処理 */
            if (index < 5) {
                var startDegrees = 0.0
                var endDegrees = 0.0
                /* 収支の割合を度として計算 */
                let degress = abs(360.0 * Double(result.syuushi) / Double(allSyuushi))
                LogMng.print("degress:\(degress)")
                /* path(円グラフの描画に使用してるライブラリ)が270度が頂点の位置なので初回だけ違うロジックにしている */
                if (index == 0) {
                    startDegrees = 270.0
                    endDegrees = startDegrees + degress - 0.01
                } else {
                    startDegrees = beforeEndDegrees
                    endDegrees = startDegrees + degress
                }
                /* 360度以上は無効となってしまうので0にリセットして計算 */
                if (startDegrees >= 360) {
                    startDegrees = startDegrees - 360
                }
                if (endDegrees >= 360) {
                    endDegrees = endDegrees - 360
                }
                LogMng.print("sumDegrees:\(sumDegrees)")
                /* ラベルの位置情報の計算 */
                /* 対応したグラフの円周の中央に来るよう調整 */
                let tmpDegress = (sumDegrees + (degress / 2))
                /* 出来るだけ他のラベルと重ならないように少しずつグラフの外側にずらす */
                /* ラベルのx座標の計算(グラフ中央からのoffset) */
                let labelOffsetX = GraphConst.radius * cos(GraphConst.getRadian(degres: tmpDegress)) / 2.0 + GraphConst.radius * cos(GraphConst.getRadian(degres: tmpDegress)) * Double(index) * 0.1
                /* ラベルのy座標の計算(グラフ中央からのoffset) */
                let labelOffsetY = GraphConst.radius * sin(GraphConst.getRadian(degres: tmpDegress)) / 2.0 + GraphConst.radius * sin(GraphConst.getRadian(degres: tmpDegress)) * Double(index) * 0.1
                /* 上位５位までカテゴリ別にグラフデータを取得 */
                resultList.append(Graph(categoryName: result.categoryName, iconName: result.iconName, syuushi: result.syuushi, startDegrees: startDegrees, endDegrees: endDegrees, labelOffsetX: labelOffsetX, labelOffsetY: labelOffsetY))
                beforeEndDegrees = endDegrees
                sumDegrees += degress
            } else {
                /* ６位以降はその他にまとめる */
                otherSyuushi = otherSyuushi + result.syuushi
            }
        }
        /* 6位以降はその他としてグラフデータリストに追加 */
        if (otherSyuushi < 0) {
            /* 計算方法は基本５位以下と一緒(度の計算が少し違う) */
            let labelOffsetX = GraphConst.radius * cos(GraphConst.getRadian(degres: sumDegrees + ((360 - sumDegrees) / 2)))
            let labelOffsetY = GraphConst.radius * sin(GraphConst.getRadian(degres: sumDegrees + ((360 - sumDegrees) / 2)))
            resultList.append(Graph(categoryName: "その他合計", iconName: "graph_other", syuushi: otherSyuushi, startDegrees: beforeEndDegrees, endDegrees: 270, labelOffsetX: labelOffsetX, labelOffsetY: labelOffsetY))
        }
        LogMng.print("resultList:\(resultList):who\(who)")
        return resultList
    }
    
    /* HOME画面変動費円グラフ用データ取得(妻or夫)(大カテゴリで集計) */
    static func getGraphDataHomeHendo(who: Int, month: AggRange = Common.getAggRangeWithSettingAggRange(date: Date())) -> Array<Graph> {
        let hendohiList = FixedCost.allWithWho(who: who, costType: 1) /* 変動費一覧取得 */
        var list = Array<Graph>()
        var allSyuushi = 0 /* 修正合計初期化 */
        /* カテゴリ毎カテゴリ名と収支を取得、収支の合計も計算しておく(サブメインカテゴリ集計合算) */
        hendohiList.forEach { hendohi in
            let syuushi = getNyuusyutukinMonthMainCategorySum(who: who, month: month, categorySize: hendohi.category_size, category_id: hendohi.category_id)
            if hendohi.category_size == "Large" {
                let categoryLarge = CategoryLarge.getById(id: hendohi.category_id)
                list.append(Graph(categoryName: categoryLarge.category_name, iconName: categoryLarge.icon_name, syuushi: syuushi, startDegrees: 0, endDegrees: 0, labelOffsetX: 0, labelOffsetY: 0))
            } else if hendohi.category_size == "Middle" {
                let categoryMiddle = CategoryMiddle.getById(id: hendohi.category_id)
                list.append(Graph(categoryName: categoryMiddle.category_name, iconName: categoryMiddle.icon_name, syuushi: syuushi, startDegrees: 0, endDegrees: 0, labelOffsetX: 0, labelOffsetY: 0))
            } else {
                let categorySmall = CategorySmall.getById(id: hendohi.category_id)
                list.append(Graph(categoryName: categorySmall.category_name, iconName: categorySmall.icon_name, syuushi: syuushi, startDegrees: 0, endDegrees: 0, labelOffsetX: 0, labelOffsetY: 0))
            }
            allSyuushi = allSyuushi + syuushi
        }
        /* 収支ない時はこれ以降の処理は行わない */
        if (allSyuushi == 0) {
            return Array<Graph>()
        }
        /* 収支が高い順にソート(同順の場合は名前順) */
        list.sort(by: {
            ($0.syuushi,$0.categoryName) < ($1.syuushi,$1.categoryName)
        })
        LogMng.print("listt:\(list)")
        var resultList = Array<Graph>() /* 最終的に返すリストを作成 */
        var otherSyuushi = 0 /* その他収支初期化 */
        var beforeEndDegrees = 0.0 /* ２回目以降の度の計算の為に前回の度を残しとく */
        var sumDegrees = 0.0 /* 度の合計 */
        for (index, result) in list.enumerated() {
            /* 収支0のカテゴリはグラフに載せない */
            if (result.syuushi == 0) {
                break
            }
            /* ランキング５位までの処理 */
            if (index < 5) {
                var startDegrees = 0.0
                var endDegrees = 0.0
                /* 収支の割合を度として計算 */
                let degress = abs(360.0 * Double(result.syuushi) / Double(allSyuushi))
                LogMng.print("degress:\(degress)")
                /* path(円グラフの描画に使用してるライブラリ)が270度が頂点の位置なので初回だけ違うロジックにしている */
                if (index == 0) {
                    startDegrees = 270.0
                    endDegrees = startDegrees + degress - 0.01
                } else {
                    startDegrees = beforeEndDegrees
                    endDegrees = startDegrees + degress
                }
                /* 360度以上は無効となってしまうので0にリセットして計算 */
                if (startDegrees >= 360) {
                    startDegrees = startDegrees - 360
                }
                if (endDegrees >= 360) {
                    endDegrees = endDegrees - 360
                }
                LogMng.print("sumDegrees:\(sumDegrees)")
                /* ラベルの位置情報の計算 */
                /* 対応したグラフの円周の中央に来るよう調整 */
                let tmpDegress = (sumDegrees + (degress / 2))
                /* 出来るだけ他のラベルと重ならないように少しずつグラフの外側にずらす */
                /* ラベルのx座標の計算(グラフ中央からのoffset) */
                let labelOffsetX = GraphConst.radius * cos(GraphConst.getRadian(degres: tmpDegress)) / 2.0 + GraphConst.radius * cos(GraphConst.getRadian(degres: tmpDegress)) * Double(index) * 0.1
                /* ラベルのy座標の計算(グラフ中央からのoffset) */
                let labelOffsetY = GraphConst.radius * sin(GraphConst.getRadian(degres: tmpDegress)) / 2.0 + GraphConst.radius * sin(GraphConst.getRadian(degres: tmpDegress)) * Double(index) * 0.1
                /* 上位５位までカテゴリ別にグラフデータを取得 */
                resultList.append(Graph(categoryName: result.categoryName, iconName: result.iconName, syuushi: result.syuushi, startDegrees: startDegrees, endDegrees: endDegrees, labelOffsetX: labelOffsetX, labelOffsetY: labelOffsetY))
                beforeEndDegrees = endDegrees
                sumDegrees += degress
            } else {
                /* ６位以降はその他にまとめる */
                otherSyuushi = otherSyuushi + result.syuushi
            }
        }
        /* 6位以降はその他としてグラフデータリストに追加 */
        if (otherSyuushi < 0) {
            /* 計算方法は基本５位以下と一緒(度の計算が少し違う) */
            let labelOffsetX = GraphConst.radius * cos(GraphConst.getRadian(degres: sumDegrees + ((360 - sumDegrees) / 2)))
            let labelOffsetY = GraphConst.radius * sin(GraphConst.getRadian(degres: sumDegrees + ((360 - sumDegrees) / 2)))
            resultList.append(Graph(categoryName: "その他合計", iconName: "graph_other", syuushi: otherSyuushi, startDegrees: beforeEndDegrees, endDegrees: 270, labelOffsetX: labelOffsetX, labelOffsetY: labelOffsetY))
        }
        LogMng.print("resultList_test:\(resultList):who\(who)")
        return resultList
    }
    
    /* HOME画面変動費横グラフ用データ取得(妻or夫) */
    static func getGraphDataHomeHendouYoko(month: AggRange, who: Int) -> Array<GraphYoko> {
        var resultList = Array<GraphYoko>() /* 最終的に返すリストを作成 */
        
        /* 妻or夫以外は除外 */
        if (!(who == 1 || who == 2)) {
            /* 妻or夫以外は空オブジェクトを返す */
            return GraphConst.graphHomeYokoEmpty
        }
        let useCost = getNyuusyutukinFixedCostUse(who: who, month: month, costType: 1)
        let hendouhi = FixedCost.getSumFixedCost(who: who, costType: 1)
        let hendouhiZan = hendouhi + useCost
        /* 支出、変動費残をグラフデータ用オブジェクトに格納 */
        if (hendouhi == 0) {
            /* 変動費未設定の場合空オブジェクトを返す */
            return GraphConst.graphHomeYokoEmpty
        } else if (hendouhiZan > 0) {
            /* 変動費設定済みで予算オーバでない場合 */
            resultList.append(GraphYoko(name: "変動費", value: useCost, color: GraphConst.graphHomeYokoColors[0]))
            resultList.append(GraphYoko(name: "変動費", value: hendouhiZan, color: GraphConst.graphHomeYokoColors[1]))
        } else if(hendouhiZan < 0) {
            /* 変動費設定済みで予算オーバー時の処理(全部グレーにする) */
            resultList.append(GraphYoko(name: "変動費", value: useCost, color: GraphConst.graphHomeYokoColors[0]))
            resultList.append(GraphYoko(name: "変動費", value: hendouhiZan, color: GraphConst.graphHomeYokoColors[0]))
        }
        return resultList
    }
    
    /* 家計簿のグラフに使用するデータを取得 */
    static func getGraphData(who: Int, month: AggRange) -> Array<Graph> {
        let categoryIds = Common.getSyuushiCategoryIds(month: month, categorySize: "small", syuushi_type: 0)
        let categorySmallList = CategorySmall.getCategoryListById(categoryIds: categoryIds)
        var list = Array<Graph>()
        var allSyuushi = 0 /* 修正合計初期化 */
        /* 小カテゴリ毎カテゴリ名と収支を取得、収支の合計も計算しておく(サブメインカテゴリ集計合算) */
        categorySmallList.forEach { categorySmall in
            let syuushi = getNyuusyutukinMonthCategorySum(who: who, month: month, categorySize: "small", category_id: categorySmall.id)
            list.append(Graph(categoryName: categorySmall.category_name, iconName: categorySmall.icon_name, syuushi: syuushi, startDegrees: 0, endDegrees: 0, labelOffsetX: 0, labelOffsetY: 0))
            allSyuushi = allSyuushi + syuushi
        }
        /* 収支ない時はこれ以降の処理は行わない */
        if (allSyuushi == 0) {
            return Array<Graph>()
        }
        /* 収支が高い順にソート(同順の場合は名前順) */
        list.sort(by: {
            ($0.syuushi,$0.categoryName) < ($1.syuushi,$1.categoryName)
        })
        //LogMng.print("listt:\(list)")
        var resultList = Array<Graph>() /* 最終的に返すリストを作成 */
        var otherSyuushi = 0 /* その他収支初期化 */
        var beforeEndDegrees = 0.0 /* ２回目以降の度の計算の為に前回の度を残しとく */
        var sumDegrees = 0.0 /* 度の合計 */
        for (index, result) in list.enumerated() {
            /* 収支0のカテゴリはグラフに載せない */
            if (result.syuushi == 0) {
                break
            }
            /* ランキング５位までの処理 */
            if (index < 5) {
                var startDegrees = 0.0
                var endDegrees = 0.0
                /* 収支の割合を度として計算 */
                let degress = abs(360.0 * Double(result.syuushi) / Double(allSyuushi))
                //LogMng.print("degress:\(degress)")
                /* path(円グラフの描画に使用してるライブラリ)が270度が頂点の位置なので初回だけ違うロジックにしている */
                if (index == 0) {
                    startDegrees = 270.0
                    endDegrees = startDegrees + degress - 0.01
                } else {
                    startDegrees = beforeEndDegrees
                    endDegrees = startDegrees + degress
                }
                /* 360度以上は無効となってしまうので0にリセットして計算 */
                if (startDegrees >= 360) {
                    startDegrees = startDegrees - 360
                }
                if (endDegrees >= 360) {
                    endDegrees = endDegrees - 360
                }
                //LogMng.print("sumDegrees:\(sumDegrees)")
                /* ラベルの位置情報の計算 */
                /* 対応したグラフの円周の中央に来るよう調整 */
                let tmpDegress = (sumDegrees + (degress / 2))
                /* 出来るだけ他のラベルと重ならないように少しずつグラフの外側にずらす */
                /* ラベルのx座標の計算(グラフ中央からのoffset) */
                let labelOffsetX = GraphConst.radius * cos(GraphConst.getRadian(degres: tmpDegress)) / 2.0 + GraphConst.radius * cos(GraphConst.getRadian(degres: tmpDegress)) * Double(index) * 0.1
                /* ラベルのy座標の計算(グラフ中央からのoffset) */
                let labelOffsetY = GraphConst.radius * sin(GraphConst.getRadian(degres: tmpDegress)) / 2.0 + GraphConst.radius * sin(GraphConst.getRadian(degres: tmpDegress)) * Double(index) * 0.1
                /* 上位５位までカテゴリ別にグラフデータを取得 */
                resultList.append(Graph(categoryName: result.categoryName, iconName: result.iconName, syuushi: result.syuushi, startDegrees: startDegrees, endDegrees: endDegrees, labelOffsetX: labelOffsetX, labelOffsetY: labelOffsetY))
                beforeEndDegrees = endDegrees
                sumDegrees += degress
            } else {
                /* ６位以降はその他にまとめる */
                otherSyuushi = otherSyuushi + result.syuushi
            }
        }
        /* 6位以降はその他としてグラフデータリストに追加 */
        if (otherSyuushi < 0) {
            /* 計算方法は基本５位以下と一緒(度の計算が少し違う) */
            let labelOffsetX = GraphConst.radius * cos(GraphConst.getRadian(degres: sumDegrees + ((360 - sumDegrees) / 2)))
            let labelOffsetY = GraphConst.radius * sin(GraphConst.getRadian(degres: sumDegrees + ((360 - sumDegrees) / 2)))
            resultList.append(Graph(categoryName: "その他合計", iconName: "graph_other", syuushi: otherSyuushi, startDegrees: beforeEndDegrees, endDegrees: 270, labelOffsetX: labelOffsetX, labelOffsetY: labelOffsetY))
        }
        //LogMng.print("resultList:\(resultList):who\(who)")
        return resultList
    }
    
    /* 家計簿のグラフに使用するデータを取得(カスタム) */
    static func getGraphDataCustom(who: Int, startDate: Date, endDate: Date, weekArray: Array<Bool>, searchText: String) -> Array<Graph> {
        let categoryIds = Common.getSyuushiCategoryIds(month: AggRange(startOfDay: startDate, endOfDay: endDate), categorySize: "small", syuushi_type: 0)
        let categorySmallList = CategorySmall.getCategoryListById(categoryIds: categoryIds)
        var list = Array<Graph>()
        var allSyuushi = 0 /* 修正合計初期化 */
        /* 小カテゴリ毎カテゴリ名と収支を取得、収支の合計も計算しておく(サブ/メインカテゴリ合算) */
        categorySmallList.forEach { categorySmall in
            let syuushi = getNyuusyutukinMonthCategorySumCustom(who: who, startDate: startDate, endDate: endDate, categorySize: "small", category_id: categorySmall.id, weekArray: weekArray, searchText: searchText)
            list.append(Graph(categoryName: categorySmall.category_name, iconName: categorySmall.icon_name, syuushi: syuushi, startDegrees: 0, endDegrees: 0, labelOffsetX: 0, labelOffsetY: 0))
            allSyuushi = allSyuushi + syuushi
        }
        /* 収支ない時はこれ以降の処理は行わない */
        if (allSyuushi == 0) {
            return Array<Graph>()
        }
        /* 収支が高い順にソート(同順の場合は名前順) */
        list.sort(by: {
            ($0.syuushi,$0.categoryName) < ($1.syuushi,$1.categoryName)
        })
        LogMng.print("listt:\(list)")
        var resultList = Array<Graph>() /* 最終的に返すリストを作成 */
        var otherSyuushi = 0 /* その他収支初期化 */
        var beforeEndDegrees = 0.0 /* ２回目以降の度の計算の為に前回の度を残しとく */
        var sumDegrees = 0.0 /* 度の合計 */
        for (index, result) in list.enumerated() {
            /* 収支0のカテゴリはグラフに載せない */
            if (result.syuushi == 0) {
                break
            }
            /* ランキング５位までの処理 */
            if (index < 5) {
                var startDegrees = 0.0
                var endDegrees = 0.0
                /* 収支の割合を度として計算 */
                let degress = abs(360.0 * Double(result.syuushi) / Double(allSyuushi))
                LogMng.print("degress:\(degress)")
                /* path(円グラフの描画に使用してるライブラリ)が270度が頂点の位置なので初回だけ違うロジックにしている */
                if (index == 0) {
                    startDegrees = 270.0
                    endDegrees = startDegrees + degress - 0.01
                } else {
                    startDegrees = beforeEndDegrees
                    endDegrees = startDegrees + degress
                }
                /* 360度以上は無効となってしまうので0にリセットして計算 */
                if (startDegrees >= 360) {
                    startDegrees = startDegrees - 360
                }
                if (endDegrees >= 360) {
                    endDegrees = endDegrees - 360
                }
                LogMng.print("sumDegrees:\(sumDegrees)")
                /* ラベルの位置情報の計算 */
                /* 対応したグラフの円周の中央に来るよう調整 */
                let tmpDegress = (sumDegrees + (degress / 2))
                /* 出来るだけ他のラベルと重ならないように少しずつグラフの外側にずらす */
                /* ラベルのx座標の計算(グラフ中央からのoffset) */
                let labelOffsetX = GraphConst.radius * cos(GraphConst.getRadian(degres: tmpDegress)) / 2.0 + GraphConst.radius * cos(GraphConst.getRadian(degres: tmpDegress)) * Double(index) * 0.1
                /* ラベルのy座標の計算(グラフ中央からのoffset) */
                let labelOffsetY = GraphConst.radius * sin(GraphConst.getRadian(degres: tmpDegress)) / 2.0 + GraphConst.radius * sin(GraphConst.getRadian(degres: tmpDegress)) * Double(index) * 0.1
                /* 上位５位までカテゴリ別にグラフデータを取得 */
                resultList.append(Graph(categoryName: result.categoryName, iconName: result.iconName, syuushi: result.syuushi, startDegrees: startDegrees, endDegrees: endDegrees, labelOffsetX: labelOffsetX, labelOffsetY: labelOffsetY))
                beforeEndDegrees = endDegrees
                sumDegrees += degress
            } else {
                /* ６位以降はその他にまとめる */
                otherSyuushi = otherSyuushi + result.syuushi
            }
        }
        /* 6位以降はその他としてグラフデータリストに追加 */
        if (otherSyuushi < 0) {
            /* 計算方法は基本５位以下と一緒(度の計算が少し違う) */
            let labelOffsetX = GraphConst.radius * cos(GraphConst.getRadian(degres: sumDegrees + ((360 - sumDegrees) / 2)))
            let labelOffsetY = GraphConst.radius * sin(GraphConst.getRadian(degres: sumDegrees + ((360 - sumDegrees) / 2)))
            resultList.append(Graph(categoryName: "その他合計", iconName: "graph_other", syuushi: otherSyuushi, startDegrees: beforeEndDegrees, endDegrees: 270, labelOffsetX: labelOffsetX, labelOffsetY: labelOffsetY))
        }
        LogMng.print("resultList:\(resultList):who\(who)")
        return resultList
    }
    
    /* 入出金の編集 */
    static func editNyuusyutukin(id: Int, large_category_id: Int, middle_category_id: Int, small_category_id: Int, second_large_category_id: Int, second_middle_category_id: Int, second_small_category_id: Int,categorySize: String, syuushiType: Int, who: Int, date: Date, nyuusyutukin: Int, memo: String, to_who: Int, hurikae_flg: Bool) -> Bool {
        if (hurikae_flg == false && categorySize == "") || nyuusyutukin == 0 || who < 0 || (hurikae_flg == true && to_who < 0) || (hurikae_flg == false && large_category_id < 0) {
            return false
        }
        guard let obj = realm.objects(Nyuusyutukin.self).filter("id = \(id)").first else {
            return false
        }
        let week = Calendar.current.dateComponents([.weekday], from:date).weekday!
        try! realm.write {
            obj.large_category_id = large_category_id
            obj.middle_category_id = middle_category_id
            obj.small_category_id = small_category_id
            obj.second_large_category_id = second_large_category_id
            obj.second_middle_category_id = second_middle_category_id
            obj.second_small_category_id = second_small_category_id
            obj.category_size = categorySize
            obj.syuushi_type = syuushiType
            obj.who = who
            obj.date = date
            obj.nyuusyutukin = nyuusyutukin
            obj.memo = memo
            obj.week = week
            obj.to_who = to_who
            obj.hurikae_flg = hurikae_flg
        }
        
        return true
    }
    
    /* 入出金の削除 */
    static func deleteNyuusyutukin(id: Int) -> Bool {
        if id < 0 {
            return false
        }
        guard let obj = realm.objects(Nyuusyutukin.self).filter("id = \(id)").first else {
            return false
        }
        try! realm.write {
            obj.delete_flg = true
        }
        return true
    }
    
    /* 入出金の新規追加 */
    static func addNyuusyutukin(large_category_id: Int, middle_category_id: Int, small_category_id: Int, second_large_category_id: Int, second_middle_category_id: Int, second_small_category_id: Int, categorySize: String, syuushiType: Int, who: Int, date: Date, nyuusyutukin: Int, memo: String, to_who: Int, hurikae_flg: Bool) -> Bool {
        if (hurikae_flg == false && categorySize == "") || nyuusyutukin == 0 || who < 0 || (hurikae_flg == true && to_who < 0) || (hurikae_flg == false && large_category_id < 0) {
            return false
        }
        let week = Calendar.current.dateComponents([.weekday], from:date).weekday!
        let obj = Nyuusyutukin(value: ["id": createNewId(), "large_category_id": large_category_id, "middle_category_id": middle_category_id, "small_category_id": small_category_id, "second_large_category_id": second_large_category_id, "second_middle_category_id": second_middle_category_id, "second_small_category_id": second_small_category_id, "category_size": categorySize, "syuushi_type": syuushiType, "who": who, "date": date, "nyuusyutukin": nyuusyutukin, "memo": memo, "week": week, "to_who": to_who, "hurikae_flg": hurikae_flg])
        LogMng.print(obj)
        try! realm.write {
            realm.add(obj)
        }
        return true
    }
    
    /* 一括編集(本番ではやらない) */
    /*
    static func editAllNyuusyutukin() -> Bool {
        let nyuusyutukinList = all()
        let start = Date()
        try! realm.write {
            nyuusyutukinList.forEach { nyuusyutukin in
                if nyuusyutukin.small_category_id > 0 {
                    nyuusyutukin.category_size = "small"
                    nyuusyutukin.syuushi_type = 0
                } else {
                    nyuusyutukin.category_size = "large"
                    nyuusyutukin.syuushi_type = 1
                }
            }
        }
        let elapsed = Date().timeIntervalSince(start)
        LogMng.print("editAllNyuusyutukin 処理時間:\(elapsed)")
        return true
    }
    */
    
    /* testデータ投入 */
    static func addTestData() {
        let delData = realm.objects(Nyuusyutukin.self)
        
        var result = Array<Nyuusyutukin>()
        var cnt = 0
        for i in (1..<9) {
            let date = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2023,month: i,day: (1+i),hour: 9,minute: 0,second: 0))
            let week = Calendar.current.dateComponents([.weekday], from:date!).weekday!
            for j in (0..<10) {
                for k in (1..<20) {
                    if j == 3 {
                        
                    } else {
                        result.append(Nyuusyutukin(value: ["id": createNewId()+cnt, "large_category_id": j, "middle_category_id": j, "small_category_id": j, "second_large_category_id": -1, "second_middle_category_id": -1, "second_small_category_id": -1, "category_size": "small", "syuushi_type": 0, "who": k%2, "date": date!, "nyuusyutukin": (-300*j), "memo": "test\(cnt)", "week": week, "to_who": 0, "hurikae_flg": false]))
                    }
                    cnt = cnt + 1
                }
            }
        }
        try! realm.write {
            realm.delete(delData)
            realm.add(result)
        }
    }
    
    /* 新しいIDを採番 */
    private static func createNewId() -> Int {
        return (realm.objects(Nyuusyutukin.self).sorted(byKeyPath: "id", ascending: false).first?.id ?? 0) + 1
    }
    
    /* プライマリーキーの設定 */
    override static func primaryKey() -> String? {
        return "id"
    }
}

/* コンフィグとして使用(1レコードのみ登録し、更新処理しかしない) */
class Config: Object {
    @objc dynamic var id = 0  /* ID */
    @objc dynamic var savings_amount_wife = 0  /* 妻貯金額 */
    @objc dynamic var savings_amount_husband = 0  /* 夫貯金額 */
    @objc dynamic var kyuuryou_wife = -1  /* 妻給料 */
    @objc dynamic var kyuuryou_husband = -1  /* 夫給料 */
    @objc dynamic var agg_base_day = 1  /* 集計範囲の基点(1だと通常の1~31の月度集計) */
    
    private static var realm = try! Realm() /* Realmオブジェクト */
    
    /* コンフィグオブジェクト取得 */
    static func getConfig() -> Config {
        if let config = realm.objects(Config.self).first {
            //LogMng.print(config)
            return config
        } else {
            return Config()
        }
    }
    
    /* コンフィグ追加(初回起動のみ１レコード追加する) */
    static func addConfig() {
        let result = realm.objects(Config.self)
        if (result.count == 0) {
            realm.add(Config())
        }
    }
    
    /* 貯金額更新 */
    static func updateSaivingsAmount(who: Int, amountText: String) -> Bool {
        LogMng.print("dblog_Config who:\(who), amountText:\(amountText)")
        if (who < 0 || who > 2)  || amountText == "" {
            return false
        }
        guard let amount = Int(amountText) else {
            return false
        }
        LogMng.print("dblog_Config amount:\(amount)")
        let obj = getConfig()
        try! realm.write {
            if (who == 1) {
                obj.savings_amount_wife = amount
            } else {
                obj.savings_amount_husband = amount
            }
        }
        LogMng.print("dblog_Config config:\(obj)")
        return true
    }
    
    /* 給料額更新 */
    static func updateKyuuryou(who: Int, kyuuryouText: String) -> Bool {
        LogMng.print("dblog_Config who:\(who), kyuuryouText:\(kyuuryouText)")
        if (who < 0 || who > 2)  || kyuuryouText == "" {
            return false
        }
        let obj = getConfig()
        guard let kyuuryou = Int(kyuuryouText) else {
            return false
        }
        LogMng.print("dblog_Config kyuuryou:\(kyuuryou)")
        try! realm.write {
            if (who == 1) {
                obj.kyuuryou_wife = kyuuryou
            } else {
                obj.kyuuryou_husband = kyuuryou
            }
        }
        LogMng.print("dblog_Config config:\(obj)")
        return true
    }
    
    /* 集計範囲基点日更新 */
    static func updateAggBaseDay(aggBaseDay: Int) -> Bool {
        LogMng.print("updateAggBaseDay aggBaseDay:\(aggBaseDay)")
        if (aggBaseDay < 1 || aggBaseDay > 31) {
            return false
        }
        let obj = getConfig()

        try! realm.write {
            obj.agg_base_day = aggBaseDay
        }
        return true
    }
    
    /* 新しいIDを採番 */
    private func createNewId() -> Int {
        guard let realm = self.realm else {
            return 0
        }
        return (realm.objects(type(of: self).self).sorted(byKeyPath: "id", ascending: false).first?.id ?? 0) + 1
    }
    
    /* プライマリーキーの設定 */
    override static func primaryKey() -> String? {
        return "id"
    }
}

/* 固定費/変動費 */
class FixedCost: Object {
    @objc dynamic var id = 0  /* ID */
    @objc dynamic var category_size = "small"  /* カテゴリサイズ */
    @objc dynamic var category_id = 0  /* カテゴリID */
    @objc dynamic var cost = 0  /* 固定費 */
    @objc dynamic var who = 0  /* 誰の(夫、妻) */
    @objc dynamic var cost_type = 0 /* コストタイプ(固定費: 0, 変動費: 1) */
    @objc dynamic var hurikae_flg = false  /* 振替フラグ */
    @objc dynamic var delete_flg = false  /* 削除フラグ */
    
    private static var realm = try! Realm()  /* Realmオブジェクト */
    
    /* 妻or夫の固定費or変動費一覧取得 */
    static func allWithWho(who: Int, costType: Int) -> Results<FixedCost> {
        let sortDescriptors = [
            SortDescriptor(keyPath: "id", ascending: true)
        ]
        return realm.objects(FixedCost.self).filter("delete_flg = false AND who = %@ AND cost_type = %@", (who - 1), costType).sorted(by: sortDescriptors)
    }
    
    /* 指定IDの固定費or変動費取得 */
    static func getById(id: Int) -> FixedCost {
        if let fixedCost = realm.objects(FixedCost.self).filter("id = \(id)").first {
            LogMng.print(fixedCost)
            return fixedCost
        } else {
            return FixedCost()
        }
    }
    
    /* 妻or夫の固定費の合計を取得(ホーム画面使用限度額の計算に使用) */
    static func getSumFixedCostCalc(who: Int) -> Int {
        if (who < 0 || who > 2) {
            return 0
        }
        if (who == 0) {
            return realm.objects(FixedCost.self).filter("delete_flg = false AND cost_type = 0 AND hurikae_flg = false").sum(ofProperty: "cost")
        } else {
            /* 固定費or変動費の合計取得 */
            var sumCost: Int = realm.objects(FixedCost.self).filter("delete_flg = false AND who = %@ AND cost_type = 0", (who - 1)).sum(ofProperty: "cost")
            /* 振替()固定費or変動費の合計取得 */
            sumCost -= realm.objects(FixedCost.self).filter("delete_flg = false AND who = %@ AND cost_type = 0", (who == 1 ? 2 : 1 - 1)).sum(ofProperty: "cost")
            return sumCost
        }
    }
    
    /* 妻or夫の固定費or変動費の合計を取得 */
    static func getSumFixedCost(who: Int, costType: Int) -> Int {
        if (who < 0 || who > 2 || costType < 0 || costType > 1) {
            return 0
        }
        if (who == 0) {
            return realm.objects(FixedCost.self).filter("delete_flg = false AND cost_type = %@ AND hurikae_flg = false", costType).sum(ofProperty: "cost")
        } else {
            /* 固定費or変動費の合計取得 */
            return realm.objects(FixedCost.self).filter("delete_flg = false AND who = %@ AND cost_type = %@", (who - 1), costType).sum(ofProperty: "cost")
        }
    }
    
    /* 新規固定費or変動費追加 */
    static func addFixedCost(costText: String, categorySize: String, categoryId: Int, who: Int, costType: Int, hurikaeFlg: Bool) -> Bool {
        if costText == "" || categorySize == "" || categoryId < 0 || costType < 0 || costType > 1 {
            return false
        }
        guard let cost = Int(costText) else {
            return false
        }
        let obj = FixedCost(value: ["id": createNewId(), "category_size": categorySize, "category_id": categoryId, "cost": cost, "who": (who - 1), "cost_type": costType, "hurikae_flg":hurikaeFlg])
        LogMng.print(obj)
        try! realm.write {
            realm.add(obj)
        }
        return true
    }
    
    /* 固定費or変動費編集 */
    static func editFixedCost(id: Int, costText: String, categorySize: String, categoryId: Int, costType: Int, hurikaeFlg: Bool) -> Bool {
        LogMng.print("id:\(id), cost:\(costText), categoryId:\(categoryId), hurikaeFlg\(hurikaeFlg)")
        if id < 0 || costText == "" || categorySize == "" || categoryId < 0 {
            return false
        }
        guard let cost = Int(costText) else {
            return false
        }
        guard let obj = realm.objects(FixedCost.self).filter("id = \(id)").first else {
            return false
        }
        try! realm.write {
            obj.category_size = categorySize
            obj.category_id = categoryId
            obj.cost = cost
            obj.hurikae_flg = hurikaeFlg
        }
        return true
    }
    
    /* 固定費or変動費削除 */
    static func deleteFixedCost(id: Int) -> Bool {
        LogMng.print("id:\(id)")
        if id < 0 {
            return false
        }
        guard let obj = realm.objects(FixedCost.self).filter("id = \(id)").first else {
            return false
        }
        try! realm.write {
            obj.delete_flg = true
        }
        return true
    }
    
    /* 新しいIDを採番 */
    private static func createNewId() -> Int {
        let realm = try! Realm()
        return (realm.objects(FixedCost.self).sorted(byKeyPath: "id", ascending: false).first?.id ?? 0) + 1
    }
    
    /* プライマリーキーの設定 */
    override static func primaryKey() -> String? {
        return "id"
    }
}

/* お気に入り */
class Favorite: Object {
    @objc dynamic var id = 0  /* ID */
    @objc dynamic var nyuusyutukin_id = 0  /* 入出金ID */
    @objc dynamic var syuushi_type = 0 /* 収支タイプ(支出: 0, 収支: 1) */
    @objc dynamic var sort_no = 0  /* ソートNo */
    @objc dynamic var delete_flg = false  /* 削除フラグ */
    private static var realm = try! Realm()  /* Realmオブジェクト */
    
    /* 指定した収支タイプのお気に入り一覧取得 */
    static func allWithCostType(syuushiType: Int) -> Results<Favorite> {
        let sortDescriptors = [
            SortDescriptor(keyPath: "sort_no", ascending: true)
        ]
        return realm.objects(Favorite.self).filter("delete_flg = false AND syuushi_type = %@", syuushiType).sorted(by: sortDescriptors)
    }
    
    /* 指定した収支タイプのお気に入りの入出金ID一覧を取得 */
    static func getNyuusyutukinIdArr(syuushiType: Int) -> Array<Int> {
        let sortDescriptors = [
            SortDescriptor(keyPath: "sort_no", ascending: true)
        ]
        let favList = realm.objects(Favorite.self).filter("delete_flg = false AND syuushi_type = %@", syuushiType).sorted(by: sortDescriptors)
        var arr = Array<Int>()
        favList.forEach { fav in
            arr.append(fav.nyuusyutukin_id)
        }
        return arr
    }
    
    /* 指定入出金IDのお気に入り入出金情報取得 */
    static func getById(nyuusyutukinId: Int) -> Favorite {
        if let favorite = realm.objects(Favorite.self).filter("nyuusyutukin_id = \(nyuusyutukinId)").first {
            LogMng.print(favorite)
            return favorite
        } else {
            return Favorite()
        }
    }
    
    /* お気に入り追加 */
    static func addFavorite(syuushiType: Int, nyuusyutukinId: Int) -> Bool {
        /* 不正値チェック */
        if !(syuushiType == 0 || syuushiType == 1) || nyuusyutukinId <= 0 {
            return false
        }
        /* 重複チェック */
        if getById(nyuusyutukinId: nyuusyutukinId).id > 0 {
            return false
        }
        LogMng.print("favTes: addfav1:\(allWithCostType(syuushiType: syuushiType).count)")
        allWithCostType(syuushiType: syuushiType).forEach { fav in
            LogMng.print("favTes: addfav2:\(fav.nyuusyutukin_id), \(fav.sort_no)")
        }
        if (allWithCostType(syuushiType: syuushiType).count == 0) {
            /* お気に入り未登録の場合は固定でsortNoに1を登録 */
            /* 登録するお気に入りオブジェクトを生成 */
            let obj = Favorite(value: ["id": createNewId(), "nyuusyutukin_id": nyuusyutukinId, "syuushi_type": syuushiType, "sort_no": 1])
            try! realm.write {
                realm.add(obj)
            }
        } else {
            /* お気に入りが既にいくつかある場合は最大のソートNo+1で登録 */
            /* ソートNo降順に設定 */
            let sortDescriptors = [
                SortDescriptor(keyPath: "sort_no", ascending: false)
            ]
            /* 新規登録のお気に入りのソートを一番後ろにしたいので、ソートNoの最大値を取得 */
            guard let maxSortNo = realm.objects(Favorite.self).filter("delete_flg = false AND syuushi_type = %@", syuushiType).sorted(by: sortDescriptors).first?.sort_no else {
                return false
            }
            /* 登録するお気に入りオブジェクトを生成 */
            let obj = Favorite(value: ["id": createNewId(), "nyuusyutukin_id": nyuusyutukinId, "syuushi_type": syuushiType, "sort_no": (maxSortNo + 1)])
            try! realm.write {
                realm.add(obj)
            }
        }
        return true
    }
    
    /* ソートNo編集 */
    static func editSortNo(fromId: Int, toId: Int) -> Bool {
        let objFrom = getById(nyuusyutukinId: fromId)
        let objTo = getById(nyuusyutukinId: toId)
        LogMng.print("favTes: objFrom:\(objFrom.sort_no)")
        LogMng.print("favTes: objTo:\(objTo.sort_no)")
        /* 不正値チェック */
        if (objFrom.id == 0) || (objTo.id == 0) {
            return false
        }
        let sortType = objFrom.sort_no < objTo.sort_no ? true : false
        /* ソートNo降順に設定 */
        let sortDescriptors = [
            SortDescriptor(keyPath: "sort_no", ascending: sortType)
        ]
        var filterStr = ""
        if sortType == true {
            filterStr = "sort_no > \(objFrom.sort_no) AND sort_no <= \(objTo.sort_no)"
        } else {
            filterStr = "sort_no >= \(objTo.sort_no) AND sort_no < \(objFrom.sort_no)"
        }
        let toSortNo = objTo.sort_no
        let favList = realm.objects(Favorite.self).filter(filterStr).sorted(by: sortDescriptors)
        LogMng.print("favTes: favlistCount:\(favList.count)")
        var prevSortNo = objFrom.sort_no
        LogMng.print("favTes: prevSortNo:\(objFrom.nyuusyutukin_id),\(prevSortNo)")
        favList.forEach { fav in
            //LogMng.print("favTes: fav:\(fav.nyuusyutukin_id),\(fav.sort_no)")
            try! realm.write {
                fav.sort_no = prevSortNo
                prevSortNo = fav.sort_no
            }
        }
        LogMng.print("favTes: toSortNo:\(objFrom.nyuusyutukin_id),\(toSortNo)")
        try! realm.write {
            objFrom.sort_no = toSortNo
        }
        return true
    }
    
    /* お気に入り削除 */
    static func deleteFavorite(nyuusyutukinId: Int) -> Bool {
        LogMng.print("deleteFavoriteWithNyuusyutukin id:\(nyuusyutukinId)")
        if nyuusyutukinId < 0 {
            return false
        }
        if let item = realm.objects(Favorite.self).filter("nyuusyutukin_id = \(nyuusyutukinId)").first {
            do {
                LogMng.print("deleteFavoriteWithNyuusyutukin item:\(item)")
                try realm.write({
                    realm.delete(item)
                })
            } catch {
                LogMng.print("Error delete item, \(error)")
            }
        }
        return true
    }
    
    /* お気に入り全削除 */
    static func deleteAll() -> Void {
        let realm = try! Realm()
        do {
            try realm.write {
                realm.delete(realm.objects(Favorite.self).filter("id>=0"))
            }
        } catch {
            LogMng.print("Error deleteALL Fav")
        }
    }
    
    /* 新しいIDを採番 */
    private static func createNewId() -> Int {
        let realm = try! Realm()
        return (realm.objects(Favorite.self).sorted(byKeyPath: "id", ascending: false).first?.id ?? 0) + 1
    }
    
    /* プライマリーキーの設定 */
    override static func primaryKey() -> String? {
        return "id"
    }
}
