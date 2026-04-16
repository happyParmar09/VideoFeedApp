//
//  Utility.swift
//  VideoFeedApp
//
//  Created by Happy Parmar on 14/03/26.
//
import Foundation
import UIKit

final class Utility {
    static let shared = Utility()
    
    private init() {}
    
    func setNavBarColor() {
        let appearance = UINavigationBarAppearance()
        
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
    }
    
    func fetchImageFrom(url: String) async {
        
    }
}
