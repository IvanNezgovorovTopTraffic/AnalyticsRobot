import Foundation
import UIKit

// MARK: -- Public Classes

/// Замковый герольд - менеджер для показа королевских указов (alert'ов)
public final class CastleHerald {
    
    // MARK: - Public Properties
    
    public static let shared = CastleHerald()
    
    // MARK: - Init
    
    private init() {}
    
    // MARK: - Public Functions
    
    /// Показывает proclamation глашатая для уведомлений с переходом в настройки
    public func showTownCrierProclamation() {
        let royalDecree = UIAlertController(
            title: "Notification are disabled",
            message: "To receive notifications, please enable them in sttings.",
            preferredStyle: .alert
        )
        
        guard
            let royalWindowScene = UIApplication.shared.connectedScenes
                .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
            let throneRoomController = royalWindowScene.windows
                .first(where: { $0.isKeyWindow })?.rootViewController
        else {
            return
        }
        
        royalDecree.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
            if let settingsPath = URL(string: UIApplication.openSettingsURLString),
               UIApplication.shared.canOpenURL(settingsPath) {
                UIApplication.shared.open(settingsPath)
            }
        })
        
        royalDecree.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        throneRoomController.present(royalDecree, animated: true)
    }
    
    /// Показывает королевский указ с настраиваемыми параметрами
    /// - Parameters:
    ///   - title: Заголовок указа
    ///   - message: Сообщение указа
    ///   - primaryButtonTitle: Текст основной кнопки
    ///   - secondaryButtonTitle: Текст вторичной кнопки (опционально)
    ///   - primaryAction: Действие при нажатии на основную кнопку
    ///   - secondaryAction: Действие при нажатии на вторичную кнопку (опционально)
    public func showCastleDecree(
        title: String,
        message: String,
        primaryButtonTitle: String,
        secondaryButtonTitle: String? = nil,
        primaryAction: (() -> Void)? = nil,
        secondaryAction: (() -> Void)? = nil
    ) {
        let royalDecree = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        
        guard
            let royalWindowScene = UIApplication.shared.connectedScenes
                .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
            let throneRoomController = royalWindowScene.windows.first?.rootViewController
        else {
            
            return
        }
        
        // Основная кнопка королевского указа
        royalDecree.addAction(UIAlertAction(title: primaryButtonTitle, style: .default) { _ in
            primaryAction?()
            
        })
        
        // Вторичная кнопка (если указана)
        if let secondaryTitle = secondaryButtonTitle {
            royalDecree.addAction(UIAlertAction(title: secondaryTitle, style: .cancel) { _ in
                secondaryAction?()
                
            })
        }
        
        throneRoomController.present(royalDecree, animated: true)
        
    }
    
    /// Показывает королевское подтверждение действия
    /// - Parameters:
    ///   - title: Заголовок указа
    ///   - message: Сообщение указа
    ///   - confirmTitle: Текст кнопки подтверждения (по умолчанию "OK")
    ///   - cancelTitle: Текст кнопки отмены (по умолчанию "Cancel")
    ///   - onConfirm: Действие при подтверждении
    ///   - onCancel: Действие при отмене (опционально)
    public func showRoyalConfirmation(
        title: String,
        message: String,
        confirmTitle: String = "OK",
        cancelTitle: String = "Cancel",
        onConfirm: @escaping () -> Void,
        onCancel: (() -> Void)? = nil
    ) {
        showCastleDecree(
            title: title,
            message: message,
            primaryButtonTitle: confirmTitle,
            secondaryButtonTitle: cancelTitle,
            primaryAction: onConfirm,
            secondaryAction: onCancel
        )
    }
}

