//
//  PurchaseService.swift
//  huuhunokakeibo
//
//  Created by 高橋洸 on 2022/02/10.
//

import SwiftUI
import Purchases
import Foundation

/* 課金API用クラス */
class PurchaseService{
    
    static func purchase(productId:String?, successfulPurchase:@escaping() -> Void){
 
        guard  productId != nil else {
            return
        }
    }
    
    static func restore(productId:String?, successfulPurchase:@escaping() -> Void){
 
        guard  productId != nil else {
            return
        }
    }
}
