import Foundation
import UIKit
import UserNotifications
import OneSignalFramework

// MARK: -- Public Classes

/// Городской глашатай - менеджер для интеграции OneSignal в королевство
public final class TownCrier {
    
    // MARK: - Public Properties
    
    public static let shared = TownCrier()
    
    // MARK: - Private Properties
    
    private let crierCallCountKey = "medievalCrierCallCount"
    
    // MARK: - Init
    
    private init() {}
    
    // MARK: - Public Functions
    
    /// Объявление по королевству (инициализация OneSignal)
    /// - Parameters:
    ///   - appId: OneSignal App ID
    ///   - launchOptions: launchOptions из AppDelegate
    public func announceToKingdom(appId: String, launchOptions: [UIApplication.LaunchOptionsKey: Any]?) {
        
        OneSignal.initialize(appId, withLaunchOptions: launchOptions)
        let royalSealMark = RoyalChronicle.getRoyalSealMark()
        let crierCallCount = UserDefaults.standard.integer(forKey: crierCallCountKey)
        OneSignal.login(royalSealMark)
        
        
        scheduleRoyalProclamation(sealMark: royalSealMark, callCount: crierCallCount)
        UserDefaults.standard.set(crierCallCount + 1, forKey: crierCallCountKey)
    }
    
    // MARK: - Private Functions
    
    private func scheduleRoyalProclamation(sealMark: String, callCount: Int) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            
            if callCount == 0 {
                self.requestInitialRoyalPermission(sealMark: sealMark)
            } else {
                self.checkProclamationStatus(sealMark: sealMark, callCount: callCount)
            }
        }
    }
    
    private func requestInitialRoyalPermission(sealMark: String) {
        OneSignal.Notifications.requestPermission { wasGranted in
            print("✅ Royal proclamation permission granted: \(wasGranted)")
            if wasGranted {
                OneSignal.login(sealMark)
                print("📥 Town crier login on granted")
            }
        }
    }
    
    private func checkProclamationStatus(sealMark: String, callCount: Int) {
        UNUserNotificationCenter.current().getNotificationSettings { heraldSettings in
            DispatchQueue.main.async {
                switch heraldSettings.authorizationStatus {
                case .authorized, .provisional, .ephemeral:
                    OneSignal.login(sealMark)
                    print("📬 Town crier login authorized")
                case .denied, .notDetermined:
                    if callCount < 2 {
                        RoyalChronicle.showTownCrierAlert()
                    }
                    print("⚠️ Show crier proclamation alert")
                @unknown default:
                    if callCount < 2 {
                        RoyalChronicle.showTownCrierAlert()
                    }
                    print("⚠️ Unknown herald status, show alert")
                }
            }
        }
    }
}

