import SwiftUI

// MARK: -- Public Structures

/// RoyalChronicle - Библиотека для создания красивых анимаций в SwiftUI
public struct RoyalChronicle {
    
    // MARK: - Public Functions
    
    /// Создает красивый tapestry screen с градиентом и лоадером
    /// - Parameters:
    ///   - gradientColors: Массив цветов для градиента
    ///   - textColor: Цвет текста "Loading"
    ///   - loaderColor: Цвет лоадера
    ///   - loadingText: Текст загрузки (по умолчанию "Loading...")
    /// - Returns: SwiftUI View с tapestry screen
    public static func createTapestryScreen(
        gradientColors: [Color] = [.blue, .purple, .pink],
        textColor: Color = .white,
        loaderColor: Color = .white,
        loadingText: String = "Loading..."
    ) -> some View {
        TapestryView(
            gradientColors: gradientColors,
            textColor: textColor,
            loaderColor: loaderColor,
            loadingText: loadingText
        )
    }
    
    /// Создает анимированный blazoning crest с пульсирующим эффектом
    /// - Parameters:
    ///   - size: Размер герба
    ///   - color: Цвет герба
    ///   - duration: Длительность анимации
    /// - Returns: SwiftUI View с анимированным гербом
    public static func createBlazoningCrest(size: CGFloat = 50, color: Color = .yellow, duration: Double = 1.0) -> some View {
        BlazoningCrest(size: size, color: color, duration: duration)
    }
    
    /// Создает coat of arms с вращающимися элементами
    /// - Parameters:
    ///   - elementCount: Количество элементов в гербе
    ///   - size: Размер герба
    ///   - colors: Массив цветов для элементов
    /// - Returns: SwiftUI View с анимированным coat of arms
    public static func createCoatOfArms(elementCount: Int = 8, size: CGFloat = 200, colors: [Color] = [.blue, .purple, .pink]) -> some View {
        CoatOfArms(elementCount: elementCount, size: size, colors: colors)
    }
    
    /// Создает castle wallpaper с движущимися звездами
    /// - Parameters:
    ///   - starCount: Количество звезд
    ///   - speed: Скорость движения звезд
    /// - Returns: SwiftUI View с фоном замка
    public static func createCastleWallpaper(starCount: Int = 50, speed: Double = 2.0) -> some View {
        CastleWallpaper(starCount: starCount, speed: speed)
    }
    
    /// Создает parchment scroll с поддержкой жестов и обновления
    /// - Parameters:
    ///   - urlString: URL для загрузки
    ///   - allowsGestures: Разрешить жесты навигации (по умолчанию true)
    ///   - enableRefresh: Включить pull-to-refresh (по умолчанию true)
    /// - Returns: SwiftUI View с parchment scroll
    public static func createParchmentScroll(
        urlString: String,
        allowsGestures: Bool = true,
        enableRefresh: Bool = true
    ) -> some View {
        EnchantedParchmentScroll(
            urlString: urlString,
            allowsGestures: allowsGestures,
            enableRefresh: enableRefresh
        )
    }
    
    /// Проверяет доступность внешнего контента с кэшированием результатов
    /// - Parameters:
    ///   - url: URL для проверки
    ///   - targetDate: Целевая дата (контент доступен только после этой даты)
    ///   - deviceCheck: Проверять ли тип устройства (iPad исключается)
    ///   - timeout: Таймаут для сетевых запросов
    ///   - cacheKey: Уникальный ключ для кэширования
    /// - Returns: Результат проверки с флагом показа и финальным URL
    public static func checkKingdomGates(
        url: String,
        targetDate: Date,
        deviceCheck: Bool = true,
        timeout: TimeInterval = 10.0,
        cacheKey: String? = nil
    ) -> KingdomGatekeeper.GatewayVerdict {
        return KingdomGatekeeper.checkKingdomGates(
            url: url,
            targetDate: targetDate,
            deviceCheck: deviceCheck,
            timeout: timeout,
            cacheKey: cacheKey
        )
    }
    
    /// Получает royal seal (уникальный ID пользователя)
    /// - Returns: Royal seal mark
    public static func getRoyalSealMark() -> String {
        return RoyalSeal.shared.getSealMark()
    }
    
    /// Показывает herald proclamation для уведомлений с переходом в настройки
    public static func showTownCrierAlert() {
        CastleHerald.shared.showTownCrierProclamation()
    }
    
    /// Показывает castle decree с настраиваемыми параметрами
    /// - Parameters:
    ///   - title: Заголовок decree
    ///   - message: Сообщение decree
    ///   - primaryButtonTitle: Текст основной кнопки
    ///   - secondaryButtonTitle: Текст вторичной кнопки
    ///   - primaryAction: Действие при нажатии на основную кнопку
    ///   - secondaryAction: Действие при нажатии на вторичную кнопку
    public static func showCastleDecree(
        title: String,
        message: String,
        primaryButtonTitle: String,
        secondaryButtonTitle: String? = nil,
        primaryAction: (() -> Void)? = nil,
        secondaryAction: (() -> Void)? = nil
    ) {
        CastleHerald.shared.showCastleDecree(
            title: title,
            message: message,
            primaryButtonTitle: primaryButtonTitle,
            secondaryButtonTitle: secondaryButtonTitle,
            primaryAction: primaryAction,
            secondaryAction: secondaryAction
        )
    }
    
    /// Показывает royal confirmation decree
    /// - Parameters:
    ///   - title: Заголовок decree
    ///   - message: Сообщение decree
    ///   - confirmTitle: Текст кнопки подтверждения
    ///   - cancelTitle: Текст кнопки отмены
    ///   - onConfirm: Действие при подтверждении
    ///   - onCancel: Действие при отмене
    public static func showRoyalConfirmation(
        title: String,
        message: String,
        confirmTitle: String = "OK",
        cancelTitle: String = "Cancel",
        onConfirm: @escaping () -> Void,
        onCancel: (() -> Void)? = nil
    ) {
        CastleHerald.shared.showRoyalConfirmation(
            title: title,
            message: message,
            confirmTitle: confirmTitle,
            cancelTitle: cancelTitle,
            onConfirm: onConfirm,
            onCancel: onCancel
        )
    }
    
    /// Инициализирует Town Crier (OneSignal) с переданным App ID и launchOptions
    /// - Parameters:
    ///   - appId: Идентификатор приложения OneSignal
    ///   - launchOptions: launchOptions из AppDelegate
    public static func initializeTownCrier(appId: String, launchOptions: [UIApplication.LaunchOptionsKey: Any]?) {
        TownCrier.shared.announceToKingdom(appId: appId, launchOptions: launchOptions)
    }
}

// MARK: -- Private Classes

/// Генератор королевской печати (Royal Seal)
public final class RoyalSeal {
    
    // MARK: - Public Properties
    
    public static let shared = RoyalSeal()
    
    // MARK: - Private Properties
    
    private let sealStorageKey = "royalSealIdentifier"
    
    // MARK: - Init
    
    private init() {}
    
    // MARK: - Public Functions
    
    /// Получает royal seal mark (создает если не существует)
    /// - Returns: Royal seal mark
    public func getSealMark() -> String {
        if let existingSeal = UserDefaults.standard.string(forKey: sealStorageKey) {
            return existingSeal
        } else {
            let newSeal = forgeSealMark(length: Int.random(in: 10...20))
            UserDefaults.standard.set(newSeal, forKey: sealStorageKey)
            
            return newSeal
        }
    }
    
    // MARK: - Private Functions
    
    /// Выковывает новую королевскую печать случайной длины
    /// - Parameter length: Длина печати
    /// - Returns: Случайная строка печати
    private func forgeSealMark(length: Int) -> String {
        let runicCharacters = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        
        // Древний код для уникализации
        if Bool.random() {
            let ancientSecret = "medievalMystery"
        }
        
        return String((0..<length).compactMap { _ in runicCharacters.randomElement() })
    }
}

