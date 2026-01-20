//
//  RandomEvent.swift
//  PracticalTest
//
//  Created by RonakJani on 20/01/26.
//


import Foundation
import Combine
import SwiftUI

struct RandomEvent {
    let id:String;
    let userId:String;
    let value:Int;
    let timestamp:TimeInterval;
    let syncStatus: SyncStatus
}
