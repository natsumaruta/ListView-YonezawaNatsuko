//
//  ContentView.swift
//  ListView
//
//  Created by yonezawanatsuko on 2025/11/02.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        FirstView()
    }
}

struct FirstView: View {
    //"TasksData"というキーでUserDefaultsに保存されたものを監視
    @AppStorage("TasksData") private var tasksData = Data()
    
    @State var tasksArray: [Task] = []
    
    //イニシャライザ（初期化処理）で、
    //tasksData をJSONとして読み取り、
    //うまく読み取れたら tasksArray にセットする。
    //その内容をコンソールに表示する。
    //_tasksArray は、 @State の「本体（ラッパー構造体）」。
    //普段は使わないけれど、init() のように「最初の値を手動で設定したい」場合だけ登場する。
    init(){
        if let decordedTasks = try? JSONDecoder().decode([Task].self, from: tasksData){
            _tasksArray = State(initialValue: decordedTasks)
            print(tasksArray)
        }
    }
    
    var body: some View {
        //NavigationStack:画面遷移のためのView
        NavigationStack{
            NavigationLink{
//                $tasksArrayというように＄がつくのは、SecondViewではBindingの変数だから。
                SecondView(tasksArray: $tasksArray).navigationTitle(Text("Add Task"))
            }label: {
                Text("Add New Task")
                    .font(.system(size:20,weight:.heavy))
                    .padding()
            }
            List{
                //ExampleTaskの中のtaskListをList内にForEachを使って全て表示
                //id: \.self:各要素を一意に識別するためのIDとして、その要素自体（つまりその.self）を使用する

                ForEach(tasksArray){task in
                    Text(task.taskItem)
                }
                //リストの並び替え時の処理を設定
                .onMove(perform: {from, to in
                    //リストを並び替えたときに実行する処理
                    replaceRow(from,to)
                })
                //行の削除処理を設定
                .onDelete(perform: deleteRow)
            }
            //ナビゲーションバーに編集ボタンを追加
            .toolbar(content: {
                EditButton()
            })
            .navigationTitle("Task List")
            .navigationBarTitleDisplayMode(.large)//見た目を変える
            .listStyle(.plain)
            
            
        }
        .padding()
    }
    
    //並び替え処理と並び替え後の保存
    func replaceRow(_ from: IndexSet, _ to: Int) {
        tasksArray.move(fromOffsets: from, toOffset: to)//配列内での並び替え
        if let encodedArray = try? JSONEncoder().encode(tasksArray){
            tasksData = encodedArray //エンコードできたらAppStorageに渡す（保存・更新）
        }
    }
    
    //削除と削除後の保存
    func deleteRow(offsets: IndexSet) {
        tasksArray.remove(atOffsets: offsets)//行削除
        if let encodedArray = try? JSONEncoder().encode(tasksArray){
            tasksData = encodedArray //エンコードできたらAppStorageに渡す（保存・更新）
        }
    }
    
    
}

//タスク追加画面用の構造体
struct SecondView: View {
    //前の画面に戻るための変数dismissを定義
    //Environment:アプリ全体で 共通して使いたい情報や設定をViewに自動で渡すための仕組み
    //\.〇〇 は「その構造体やクラスのプロパティ名」を指す
    @Environment(\.dismiss) private var dismiss
    
    //privateは外部からの書き換えをできないようにするための明示。
    @State private var task: String = ""
    
    //親Viewが @State で持っている変数を、
    //子Viewでも 読み書き（＝変更）できるようにして、
    //その変更を 親View側にもリアルタイムで反映するのが @Binding。
    @Binding var tasksArray:[Task]
    
    @FocusState var isFocused: Bool
    
    var body: some View {
        HStack{
            //$taskに＄がついているのは、・・・
            TextField("タスクを入力してください", text: $task)
                .textFieldStyle(.roundedBorder)
                .padding()
                .focused($isFocused)
            Button{
                addTask(newTask: task) //入力されたタスクの保存
                task = "" //テキストフィールドを初期化
                print(tasksArray) //tasksArrayの中身をコンソールに出力
                isFocused = false
            }label: {
                Text("Add")
            }
            .buttonStyle(.bordered)
            .tint(.blue)
            .padding()
        }
        Spacer()
    }
    
    
    func addTask(newTask:String){
        //!:「〜ではない（否定）」を意味する記号（not）
        //isEmpty:「空文字（何も入力されていない）」かどうかを調べるプロパティ
        if !newTask.isEmpty{
            let task = Task(taskItem: newTask)
            var array = tasksArray
            array.append(task)
            
            //一回、仮の配列に入れて、保存ができたら正式な配列に入れる。
            //そうしないと、保存できてないのに正式なデータに反映されてしまい、次開いた時に見れなくなってしまう。
            //「もし array をJSONデータに変換できたら、
            //そのデータを UserDefaults に "tasksData"という名前で保存し、
            //tasksArray に array を代入する。」
            
            if let endodedData = try? JSONEncoder().encode(array){
                UserDefaults.standard.setValue(endodedData, forKey: "TasksData")
                tasksArray = array
                dismiss()
            }
        }
    }
}



#Preview {
    ContentView()
}

#Preview("First View") {
    FirstView()
}

//#Preview("Second View") {
//    SecondView()
//}
