//
//  LionItem.swift
//  Be-The-Impact
//
//  Created by Tasneem Awad on 15/07/1448 AH.
//

import Foundation

struct LionItem: Identifiable {
    let id = UUID()
    let imageName: String

    var shadowImageName: String {
        imageName + "_shadow"
    }
}

extension LionItem {
    static let all: [LionItem] = [
        LionItem(imageName: "tree"),
        LionItem(imageName: "cake"),
        LionItem(imageName: "plates")
    ]
}
