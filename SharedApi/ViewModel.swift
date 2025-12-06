//
//  ViewModel.swift
//  huuhunokakeibo
//
//  Created by 高橋洸 on 2022/02/10.
//

import SwiftUI
import Purchases
 
/* View関連 主に課金API用 プログレスバーはRefreshフラグ等は共通で使用 */
class ViewModel: ObservableObject {
    /* 課金確認中のプログレス表示フラグ */
    @Published var isShowProgress = false
    /* 家計簿、カスタム家計簿等データのリフレッシュフラグ */
    @Published var isDataRefresh = true
    /* 広告除去の課金のID */
    @Published var productId:String = "info.ktplan.huuhunokakeibo.noads"
    /* 課金フラグ */
    @Published var userPurchases = false
        
    /* 課金画面へ */
    func makePurchase(){
        ViewModel.purchase(productId: productId){
            self.userPurchases = true
            self.isShowProgress = false
            print(self.userPurchases)
        }
        cancelPurchase:{self.isShowProgress = false}
    }
    
    /* 課金してるか確認 */
    func makeRestore(){
        ViewModel.restore(productId: productId){
            self.userPurchases = true
            self.isShowProgress = false
        }
        cancelRestore: {self.isShowProgress = false}
    }
    
    /* プログレスを隠す */
    func offShowProgress(){
            self.isShowProgress = false
    }
    
    /* 課金処理 */
    static func purchase(productId:String, successfulPurchase:@escaping() -> Void, cancelPurchase:@escaping() -> Void){
 
        Purchases.shared.products([productId]) { (products) in
            if !products.isEmpty {
                let skProduct = products[0]
 
                Purchases.shared.purchaseProduct(skProduct) { (transaction, purchaserInfo, error, userCancelled) in
                    if error == nil && !userCancelled {
                        // successful purchase
                        successfulPurchase()
                    }
                    if userCancelled{
                        cancelPurchase()
                    }
                }
            }
        }
    }
    
    /* 課金確認処理 */
    static func restore(productId:String, successfulrestore:@escaping() -> Void, cancelRestore:@escaping() -> Void){
 
        Purchases.shared.products([productId]) { (products) in
            if !products.isEmpty {
                Purchases.shared.restoreTransactions { (purchaserInfo, _) in
                    print("purchaserInfo ↓")
                    if purchaserInfo!.entitlements.all["noAds"]?.isActive == true {
                        successfulrestore()
                        print("Active")
                    }else{
                        cancelRestore()
                        print("InActive")
                    }
                }
            }
        }
    }
}
