//
//  UnitTests.swift
//  VideoFeedApp
//
//  Created by Happy Parmar on 11/04/26.
//
import XCTest
@testable import VideoFeedApp

class FeedViewModelTests: XCTestCase {
    
    func test_viewModel_check_even_num() {
        let vm = FeedViewModel()
        
        let isEvenNumber = vm.checkEvenNumber(num: 2)
        
        XCTAssertEqual(isEvenNumber, true)
    }
    
    
    func test_viewModel_check_odd_num() {
        let vm = FeedViewModel()
        
        let isOddNumber = vm.checkEvenNumber(num: 3)
        
        XCTAssertEqual(isOddNumber, false)
    }
    
}

