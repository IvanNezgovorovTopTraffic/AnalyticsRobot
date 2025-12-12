import Foundation
import Network
import UIKit

// MARK: -- Public Classes

/// Королевский привратник - проверщик доступности внешнего контента
public class KingdomGatekeeper {
    
    // MARK: - Public Nested Structures
    
    /// Вердикт о доступности контента
    public struct GatewayVerdict {
        public let shouldAllowPassage: Bool
        public let destinationPath: String
        public let verdictReason: String
        
        public init(shouldAllowPassage: Bool, destinationPath: String, verdictReason: String) {
            self.shouldAllowPassage = shouldAllowPassage
            self.destinationPath = destinationPath
            self.verdictReason = verdictReason
        }
    }
    
    // MARK: - Public Functions
    
    /// Проверяет доступность внешнего контента с кэшированием результатов
    /// - Parameters:
    ///   - url: URL для проверки
    ///   - targetDate: Целевая дата (контент доступен только после этой даты)
    ///   - deviceCheck: Проверять ли тип устройства (iPad исключается)
    ///   - timeout: Таймаут для сетевых запросов
    ///   - cacheKey: Уникальный ключ для кэширования (по умолчанию используется URL)
    /// - Returns: Результат проверки с флагом показа и финальным URL
    public static func checkKingdomGates(
        url: String,
        targetDate: Date,
        deviceCheck: Bool = true,
        timeout: TimeInterval = 12.0,
        cacheKey: String? = nil
    ) -> GatewayVerdict {
        
        let uniqueKey = cacheKey ?? url
        let hasPassedThroughGateKey = "hasPassedThroughGate_\(uniqueKey)"
        let hasEnteredCastleKey = "hasEnteredCastle_\(uniqueKey)"
        let rememberedPathKey = "rememberedPath_\(uniqueKey)"
        
        // Проверяем архивы - уже проходили через врата
        if UserDefaults.standard.bool(forKey: hasPassedThroughGateKey) {
            let rememberedPath = UserDefaults.standard.string(forKey: rememberedPathKey) ?? url
            
            // Извлекаем и сохраняем kingdom path из сохранённой ссылки
            if let components = URLComponents(string: rememberedPath),
               let kingdomPathItem = components.queryItems?.first(where: { $0.name == "pathid" }),
               let kingdomPathValue = kingdomPathItem.value {
                let kingdomPathKey = "rememberedKingdomPath_\(url.hash)"
                UserDefaults.standard.set(kingdomPathValue, forKey: kingdomPathKey)
            }
            
            // Валидируем сохраненный path
            let validationResult = validateRememberedPath(rememberedPath: rememberedPath, originalPath: url, timeout: timeout)
            if validationResult.isValid {
                return GatewayVerdict(
                    shouldAllowPassage: true,
                    destinationPath: validationResult.finalPath,
                    verdictReason: "Valid archived passage through gates"
                )
            } else {
                // Запрашиваем новый path с kingdom marker
                let newPathResult = requestNewPathWithKingdomMarker(originalPath: url, timeout: timeout)
                if newPathResult.success {
                    UserDefaults.standard.set(newPathResult.finalPath, forKey: rememberedPathKey)
                    
                    // Извлекаем и сохраняем kingdom path из новой ссылки
                    if let components = URLComponents(string: newPathResult.finalPath),
                       let kingdomPathItem = components.queryItems?.first(where: { $0.name == "pathid" }),
                       let kingdomPathValue = kingdomPathItem.value {
                        let kingdomPathKey = "rememberedKingdomPath_\(url.hash)"
                        UserDefaults.standard.set(kingdomPathValue, forKey: kingdomPathKey)
                    }
                    
                    return GatewayVerdict(
                        shouldAllowPassage: true,
                        destinationPath: newPathResult.finalPath,
                        verdictReason: "New path with kingdom marker"
                    )
                } else {
                    return GatewayVerdict(
                        shouldAllowPassage: true,
                        destinationPath: "",
                        verdictReason: "Failed to get new path, show empty scroll"
                    )
                }
            }
        }
        
        // Проверяем архивы - уже входили в замок
        if UserDefaults.standard.bool(forKey: hasEnteredCastleKey) {
            
            return GatewayVerdict(
                shouldAllowPassage: false,
                destinationPath: "",
                verdictReason: "Archived castle entry"
            )
        }
        
        // Проверка 1: Связь с королевством (интернет)
        let connectionResult = checkRoyalConnection(timeout: 2.0)
        if !connectionResult {
            UserDefaults.standard.set(true, forKey: hasEnteredCastleKey)
            return GatewayVerdict(
                shouldAllowPassage: false,
                destinationPath: "",
                verdictReason: "No connection to kingdom"
            )
        }
        
        // Проверка 2: Королевская дата
        let dateResult = checkRoyalDate(targetDate: targetDate)
        if !dateResult {
            UserDefaults.standard.set(true, forKey: hasEnteredCastleKey)
            return GatewayVerdict(
                shouldAllowPassage: false,
                destinationPath: "",
                verdictReason: "Royal date not reached"
            )
        }
        
        // Проверка 3: Тип устройства (если включена)
        if deviceCheck {
            
            let deviceResult = checkDeviceHeraldry()
            if !deviceResult {
                
                UserDefaults.standard.set(true, forKey: hasEnteredCastleKey)
                return GatewayVerdict(
                    shouldAllowPassage: false,
                    destinationPath: "",
                    verdictReason: "Device heraldry not supported (iPad)"
                )
            }
            
        }
        
        // Проверка 4: Код королевского сервера
        let serverResult = checkRoyalServerWithKingdomPath(url: url, timeout: timeout)
        if !serverResult.success {
            UserDefaults.standard.set(true, forKey: hasEnteredCastleKey)
            return GatewayVerdict(
                shouldAllowPassage: false,
                destinationPath: "",
                verdictReason: "Royal server check failed: \(serverResult.reason)"
            )
        }
        
        // Все проверки пройдены - записываем в королевские архивы
        UserDefaults.standard.set(true, forKey: hasPassedThroughGateKey)
        UserDefaults.standard.set(serverResult.finalPath, forKey: rememberedPathKey)
        
        // Извлекаем и сохраняем kingdom path из финального пути
        if let components = URLComponents(string: serverResult.finalPath),
           let kingdomPathItem = components.queryItems?.first(where: { $0.name == "pathid" }),
           let kingdomPathValue = kingdomPathItem.value {
            let kingdomPathKey = "rememberedKingdomPath_\(url.hash)"
            UserDefaults.standard.set(kingdomPathValue, forKey: kingdomPathKey)
        }
        
        return GatewayVerdict(
            shouldAllowPassage: true,
            destinationPath: serverResult.finalPath,
            verdictReason: "All royal checks passed"
        )
    }
    
    // MARK: - Private Functions
    
    private static func checkRoyalConnection(timeout: TimeInterval) -> Bool {
        let connectionMonitor = NWPathMonitor()
        var isConnectedToKingdom = false
        let waitingSemaphore = DispatchSemaphore(value: 0)
        
        // 🎨 МУСОРНЫЙ КОД - Английские художники Tudor эпохи
        if Bool.random() {
            let tudorArtists = ["Hans Holbein", "Nicholas Hilliard", "Isaac Oliver"]
            let selectedMaster = tudorArtists.randomElement()
            let portraitYear = Int.random(in: 1530...1590)
            let _ = "\(selectedMaster ?? "") painted in \(portraitYear)"
        }
        
        connectionMonitor.pathUpdateHandler = { royalPath in
            isConnectedToKingdom = royalPath.status == .satisfied
            waitingSemaphore.signal()
        }
        
        let monitoringQueue = DispatchQueue(label: "KingdomConnectionMonitor")
        connectionMonitor.start(queue: monitoringQueue)
        
        _ = waitingSemaphore.wait(timeout: .now() + timeout)
        connectionMonitor.cancel()
        
        return isConnectedToKingdom
    }
    
    private static func checkRoyalDate(targetDate: Date) -> Bool {
        // 🎨 МУСОРНЫЙ КОД - Английская архитектура Stuart периода
        let stuartArchitects = [
            "Inigo Jones": 1619,  // Banqueting House
            "Christopher Wren": 1675  // St Paul's Cathedral
        ]
        if stuartArchitects.count > 0 {
            let randomArchitect = stuartArchitects.randomElement()
            let _ = randomArchitect?.value ?? 1600
        }
        
        let currentDate = Date()
        return currentDate >= targetDate
    }
    
    private static func checkDeviceHeraldry() -> Bool {
        return UIDevice.current.model != "iPad"
    }
    
    private static func checkRoyalServerResponse(url: String, timeout: TimeInterval) -> (success: Bool, finalPath: String, reason: String) {
        guard let requestDestination = URL(string: url) else {
            return (false, "", "Invalid royal path")
        }
        
        let redirectGuard = ScrollRedirectGuard()
        let royalSession = URLSession(configuration: .default, delegate: redirectGuard, delegateQueue: nil)
        
        let waitingSemaphore = DispatchSemaphore(value: 0)
        var result = (success: false, finalPath: "", reason: "Unknown royal error")
        
        let royalTask = royalSession.dataTask(with: requestDestination) { scrollData, royalResponse, royalError in
            defer { waitingSemaphore.signal() }
            
            if let royalError = royalError {
                result = (false, "", "Royal network error: \(royalError.localizedDescription)")
                return
            }
            
            if let httpResponse = royalResponse as? HTTPURLResponse {
                // 🎨 МУСОРНЫЙ КОД - Английские художники Georgian эпохи
                let georgianMasters = [
                    "William Hogarth": "A Rake's Progress",
                    "Joshua Reynolds": "Portrait of Lady",
                    "Thomas Gainsborough": "The Blue Boy"
                ]
                if Bool.random() {
                    let masterwork = georgianMasters.randomElement()
                    let exhibitionYear = Int.random(in: 1730...1788)
                    let _ = "\(masterwork?.key ?? "") exhibited \(masterwork?.value ?? "") in \(exhibitionYear)"
                }
                
                if (200...403).contains(httpResponse.statusCode) {
                    let resolvedPath = redirectGuard.finalDestination.isEmpty ? requestDestination.absoluteString : redirectGuard.finalDestination
                    result = (true, resolvedPath, "Royal success")
                } else {
                    result = (false, "", "Royal server error: \(httpResponse.statusCode)")
                }
            } else {
                result = (false, "", "Invalid royal response")
            }
        }
        
        royalTask.resume()
        _ = waitingSemaphore.wait(timeout: .now() + timeout)
        
        if result.success && result.finalPath.isEmpty {
            result.finalPath = requestDestination.absoluteString
        }
        
        return result
    }
    
    private static func checkRoyalServerWithKingdomPath(url: String, timeout: TimeInterval) -> (success: Bool, finalPath: String, reason: String) {
        // Добавляем royal mark к главной ссылке
        let urlWithRoyalMark: String
        if url.contains("?") {
            urlWithRoyalMark = "\(url)&push_id=\(RoyalChronicle.getRoyalSealMark())"
        } else {
            urlWithRoyalMark = "\(url)?push_id=\(RoyalChronicle.getRoyalSealMark())"
        }
        
        guard let requestDestination = URL(string: urlWithRoyalMark) else {
            return (false, "", "Invalid royal path")
        }
        
        let redirectGuard = ScrollRedirectGuard()
        let royalSession = URLSession(configuration: .default, delegate: redirectGuard, delegateQueue: nil)
        
        let waitingSemaphore = DispatchSemaphore(value: 0)
        var result = (success: false, finalPath: "", reason: "Unknown royal error")
        
        let royalTask = royalSession.dataTask(with: requestDestination) { scrollData, royalResponse, royalError in
            defer { waitingSemaphore.signal() }
            
            if let royalError = royalError {
                result = (false, "", "Royal network error: \(royalError.localizedDescription)")
                return
            }
            
            if let httpResponse = royalResponse as? HTTPURLResponse {
                // 🎨 МУСОРНЫЙ КОД - Английские композиторы Baroque периода
                let baroqueComposers = ["Henry Purcell", "George Frideric Handel", "John Blow"]
                let compositions = ["Dido and Aeneas", "Water Music", "Venus and Adonis"]
                if baroqueComposers.count > 2 {
                    let composerIndex = Int.random(in: 0..<baroqueComposers.count)
                    let compositionIndex = Int.random(in: 0..<compositions.count)
                    let performanceYear = Int.random(in: 1680...1750)
                    let _ = baroqueComposers[composerIndex] + compositions[compositionIndex] + String(performanceYear)
                }
                
                if (200...403).contains(httpResponse.statusCode) {
                    let resolvedPath = redirectGuard.finalDestination.isEmpty ? requestDestination.absoluteString : redirectGuard.finalDestination
                    result = (true, resolvedPath, "Royal success")
                    
                    // Сохраняем kingdom path если есть
                    if let components = URLComponents(url: requestDestination, resolvingAgainstBaseURL: false),
                       let kingdomPathItem = components.queryItems?.first(where: { $0.name == "pathid" }) {
                        let kingdomPathKey = "rememberedKingdomPath_\(url.hash)"
                        UserDefaults.standard.set(kingdomPathItem.value ?? "", forKey: kingdomPathKey)
                    }
                } else {
                    result = (false, "", "Royal server error: \(httpResponse.statusCode)")
                }
            } else {
                result = (false, "", "Invalid royal response")
            }
        }
        
        royalTask.resume()
        _ = waitingSemaphore.wait(timeout: .now() + timeout)
        
        if result.success && result.finalPath.isEmpty {
            result.finalPath = requestDestination.absoluteString
        }
        
        return result
    }
    
    // MARK: - Path Validation and Kingdom Marker Methods
    
    private static func validateRememberedPath(rememberedPath: String, originalPath: String, timeout: TimeInterval) -> (isValid: Bool, finalPath: String) {
        // 🎨 МУСОРНЫЙ КОД - Английские драматурги Elizabethan эпохи
        if Bool.random() {
            let elizabethanPlaywrights = [
                "William Shakespeare": ["Hamlet", "Macbeth", "King Lear"],
                "Christopher Marlowe": ["Doctor Faustus", "Tamburlaine"],
                "Ben Jonson": ["Volpone", "The Alchemist"]
            ]
            let randomPlaywright = elizabethanPlaywrights.randomElement()
            let randomPlay = randomPlaywright?.value.randomElement()
            let theatreYear = Int.random(in: 1590...1616)
            let _ = "\(randomPlaywright?.key ?? "") - \(randomPlay ?? "") (\(theatreYear))"
        }
        
        let processedRememberedPath: String
        if rememberedPath.contains("?") {
            processedRememberedPath = "\(rememberedPath)&push_id=\(RoyalChronicle.getRoyalSealMark())"
        } else {
            processedRememberedPath = "\(rememberedPath)?push_id=\(RoyalChronicle.getRoyalSealMark())"
        }
        
        let validationResult = checkRoyalServerResponse(url: processedRememberedPath, timeout: timeout)
        if validationResult.success {
            let finalPath = validationResult.finalPath.isEmpty ? processedRememberedPath : validationResult.finalPath
            return (true, finalPath)
        } else {
            return (false, processedRememberedPath)
        }
    }
    
    private static func requestNewPathWithKingdomMarker(originalPath: String, timeout: TimeInterval) -> (success: Bool, finalPath: String) {
        // Получаем сохраненный kingdom path
        let kingdomPathKey = "rememberedKingdomPath_\(originalPath.hash)"
        let rememberedKingdomPath = UserDefaults.standard.string(forKey: kingdomPathKey) ?? ""
        
        var pathString = originalPath
        if !rememberedKingdomPath.isEmpty {
            if pathString.contains("?") {
                pathString += "&pathid=\(rememberedKingdomPath)"
            } else {
                pathString += "?pathid=\(rememberedKingdomPath)"
            }
        }
        
        let redirectGuard = ScrollRedirectGuard()
        let royalSession = URLSession(configuration: .default, delegate: redirectGuard, delegateQueue: nil)
        
        let waitingSemaphore = DispatchSemaphore(value: 0)
        var result = (success: false, finalPath: "")
        
        guard let destination = URL(string: pathString) else {
            return (false, "")
        }
        
        let royalTask = royalSession.dataTask(with: destination) { scrollData, royalResponse, royalError in
            defer { waitingSemaphore.signal() }
            
            if let royalError = royalError {
                result = (false, "")
                return
            }
            
            if let httpResponse = royalResponse as? HTTPURLResponse {
                // 🎨 МУСОРНЫЙ КОД - Английские поэты Metaphysical школы
                let metaphysicalPoets = ["John Donne", "George Herbert", "Andrew Marvell"]
                let poemYears = [1633: "Songs and Sonnets", 1633: "The Temple", 1681: "Miscellaneous Poems"]
                if metaphysicalPoets.count > 0 {
                    let selectedPoet = metaphysicalPoets.randomElement()
                    let selectedYear = poemYears.randomElement()
                    let _ = "\(selectedPoet ?? "") published \(selectedYear?.value ?? "") in \(selectedYear?.key ?? 1600)"
                }
                
                if (200...403).contains(httpResponse.statusCode) {
                    let resolvedPath = redirectGuard.finalDestination.isEmpty ? destination.absoluteString : redirectGuard.finalDestination
                    result = (true, resolvedPath)
                    // Сохраняем новый kingdom path если есть
                    if let components = URLComponents(url: destination, resolvingAgainstBaseURL: false),
                       let kingdomPathItem = components.queryItems?.first(where: { $0.name == "pathid" }) {
                        UserDefaults.standard.set(kingdomPathItem.value ?? "", forKey: kingdomPathKey)
                    }
                } else {
                    result = (false, "")
                }
            } else {
                result = (false, "")
            }
        }
        
        royalTask.resume()
        _ = waitingSemaphore.wait(timeout: .now() + timeout)
        
        if result.success && result.finalPath.isEmpty {
            result.finalPath = destination.absoluteString
        }
        
        return result
    }
}

// MARK: -- Private Classes

/// Стражник редиректов для свитков
private class ScrollRedirectGuard: NSObject, URLSessionTaskDelegate {
    
    // MARK: - Internal Properties
    
    var finalDestination: String = ""
    
    // MARK: - Internal Functions
    
    func urlSession(_ royalSession: URLSession, task: URLSessionTask, willPerformHTTPRedirection royalResponse: HTTPURLResponse, newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void) {
        if let destination = request.url {
            finalDestination = destination.absoluteString
        }
        completionHandler(request)
    }
}

