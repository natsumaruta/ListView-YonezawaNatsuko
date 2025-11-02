//
//  TaskList.swift
//  ListView
//
//  Created by yonezawanatsuko on 2025/11/02.
//

import Foundation

struct ExampleTask {
    let taskList = [
        "掃除",
        "洗濯",
        "料理",
        "買い物",
        "読書",
        "運動"
    ]
}

//カスタマイズされた構造体taskを定義
//Codable= Encodable ＋ Decodable「データを保存したり、読み戻したりできる構造体（やクラス）」にするための印
//Identifiable 「そのデータが他と区別できるIDを持っている」ことを示すプロトコル
struct Task:Codable, Identifiable {
    var id = UUID()
    var taskItem:String
}
