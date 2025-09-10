//
//  ContentView.swift
//  WeekTwo
//
//  Created by Trey Jennings on 9/2/25.
//
import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            // let _ = print("view")
            // _ is an anonymous variable
            Text(myFunc()).font(.largeTitle)
        }
    }

    func myFunc() -> String {
        //print("func")
        var pet = "cat"
        var a = 3
        var b = 5
        a *= b
        return  "\(pet), \(a)"
    }
}

#Preview {
    ContentView()
}
