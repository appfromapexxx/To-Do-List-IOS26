//
//  Category.swift
//  To-Do-List-IOS26
//
//  Created by 程式猿 on 2021/3/24.
//

import Foundation
import RealmSwift

class Category: Object {
    @objc dynamic var name: String = ""
    @objc dynamic var colorHex: String = ""
    let items = List<Item>()
//    let array = Array<Int>()
}
