import SwiftUI
import WebKit
import UIKit
import StoreKit

// MARK: -- Public Structures

/// Конфигурация для отображения древнего свитка (веб-контента)
public struct ParchmentScroll: UIViewRepresentable {
    
    // MARK: - Public Properties
    
    let urlString: String
    let allowsGestures: Bool
    let enableRefresh: Bool
    
    // MARK: - Init
    
    public init(urlString: String, allowsGestures: Bool = true, enableRefresh: Bool = true) {
        self.urlString = urlString
        self.allowsGestures = allowsGestures
        self.enableRefresh = enableRefresh
    }
    
    // MARK: - Public Functions
    
    public func makeUIView(context: Context) -> WKWebView {
        let scrollConfiguration = WKWebViewConfiguration()
        let scrollPreferences = WKWebpagePreferences()
        
        // Настройка древних скриптов (JavaScript)
        scrollPreferences.allowsContentJavaScript = true
        scrollConfiguration.defaultWebpagePreferences = scrollPreferences
        scrollConfiguration.preferences.javaScriptCanOpenWindowsAutomatically = true
        
        // Настройка illuminated manuscripts (медиа)
        scrollConfiguration.allowsInlineMediaPlayback = true
        scrollConfiguration.mediaTypesRequiringUserActionForPlayback = []
        scrollConfiguration.allowsAirPlayForMediaPlayback = true
        scrollConfiguration.allowsPictureInPictureMediaPlayback = true
        
        // Настройка свитка данных
        scrollConfiguration.websiteDataStore = WKWebsiteDataStore.default()
        
        // Создание древнего свитка
        let ancientScroll = WKWebView(frame: .zero, configuration: scrollConfiguration)
        
        // Настройка фона (чернила на пергаменте)
        ancientScroll.backgroundColor = .black
        ancientScroll.scrollView.backgroundColor = .black
        ancientScroll.isOpaque = false
        
        // Настройка королевских жестов
        ancientScroll.allowsBackForwardNavigationGestures = allowsGestures
        
        // Используем Desktop Safari User Agent для королевского одобрения
        // Desktop версия обходит блокировку "embedded browsers"
        ancientScroll.customUserAgent =
        "Mozilla/5.0 (iPhone; CPU iPhone OS 18_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1"
        
        // Настройка координатора свитка
        ancientScroll.navigationDelegate = context.coordinator
        ancientScroll.uiDelegate = context.coordinator
        
        // Настройка обновления свитка (refresh control)
        let scrollRefreshControl = UIRefreshControl()
        scrollRefreshControl.tintColor = .white
        scrollRefreshControl.addTarget(context.coordinator, action: #selector(context.coordinator.refreshManuscript(_:)), for: .valueChanged)
        ancientScroll.scrollView.refreshControl = scrollRefreshControl
        
        // Сохраняем ссылки в координаторе
        context.coordinator.ancientScrollView = ancientScroll
        context.coordinator.manuscriptRefreshControl = scrollRefreshControl
        
        if let destination = URL(string: urlString) {
            ancientScroll.load(URLRequest(url: destination))
        }
        
        return ancientScroll
    }
    
    public func updateUIView(_ uiView: WKWebView, context: Context) {
        // ⚠️ НЕ перезагружаем на каждый королевский апдейт SwiftUI
        // Загружаем только если реально сменился путь
        if uiView.url?.absoluteString != urlString, let destination = URL(string: urlString) {
            uiView.load(URLRequest(url: destination))
        }
    }
    
    public func makeCoordinator() -> ScrollCoordinator {
        ScrollCoordinator(self)
    }
    
    // MARK: -- Public Nested Classes
    
    public class ScrollCoordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        
        // MARK: - Internal Properties
        
        var parentScroll: ParchmentScroll
        weak var ancientScrollView: WKWebView?
        weak var manuscriptRefreshControl: UIRefreshControl?
        var temporaryScroll: WKWebView? // Временный свиток для королевской авторизации
        
        // MARK: - Init
        
        init(_ parentScroll: ParchmentScroll) {
            self.parentScroll = parentScroll
            super.init()
            
            // Настройка наблюдателей за клавиатурой писаря
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(scribeKeyboardWillAppear),
                name: UIResponder.keyboardWillShowNotification,
                object: nil
            )
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(scribeKeyboardDidAppear),
                name: UIResponder.keyboardDidShowNotification,
                object: nil
            )
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(scribeKeyboardWillDisappear),
                name: UIResponder.keyboardWillHideNotification,
                object: nil
            )
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(scribeKeyboardDidDisappear),
                name: UIResponder.keyboardDidHideNotification,
                object: nil
            )
        }
        
        deinit {
            NotificationCenter.default.removeObserver(self)
        }
        
        // MARK: - Internal Functions
        
        @objc func refreshManuscript(_ sender: UIRefreshControl) {
            ancientScrollView?.reload()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                self?.manuscriptRefreshControl?.endRefreshing()
            }
        }
        
        // MARK: - Keyboard Handling
        
        // Мягкое обновление viewport без изменения древних рун (DOM)
        private func gentleViewportRefresh() {
            guard let manuscriptView = ancientScrollView else { return }
            
            // Легкие древние скрипты - только события, без изменения рун
            let ancientScript = """
            (function() {
                // Триггер viewport и window resize событий
                if (window.visualViewport) {
                    window.dispatchEvent(new Event('resize'));
                }
                window.dispatchEvent(new Event('resize'));
                
                // Легкий scroll для триггера reflow
                window.scrollBy(0, 1);
                window.scrollBy(0, -1);
            })();
            """
            
            manuscriptView.evaluateJavaScript(ancientScript, completionHandler: nil)
            
            // Легкий нативный scroll
            let currentScrollPosition = manuscriptView.scrollView.contentOffset
            manuscriptView.scrollView.setContentOffset(
                CGPoint(x: currentScrollPosition.x, y: currentScrollPosition.y + 1),
                animated: false
            )
            manuscriptView.scrollView.setContentOffset(currentScrollPosition, animated: false)
        }
        
        @objc private func scribeKeyboardWillAppear(_ notification: Notification) {
            gentleViewportRefresh()
        }
        
        @objc private func scribeKeyboardDidAppear(_ notification: Notification) {
            // Отложенный refresh после полного появления клавиатуры писаря
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.gentleViewportRefresh()
            }
        }
        
        @objc private func scribeKeyboardWillDisappear(_ notification: Notification) {
            gentleViewportRefresh()
        }
        
        @objc private func scribeKeyboardDidDisappear(_ notification: Notification) {
            // Немедленный refresh
            gentleViewportRefresh()
            
            // Вторая попытка после задержки
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                self.gentleViewportRefresh()
            }
            
            // Третья попытка после длинной задержки для упорных случаев
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.gentleViewportRefresh()
            }
        }
        
        // MARK: - Navigation Handling
        
        // Обработка навигации по свитку
        public func webView(_ manuscriptView: WKWebView,
                            decidePolicyFor navigationAction: WKNavigationAction,
                            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            
            if let destination = navigationAction.request.url {
                let destinationString = destination.absoluteString
                
                // Если это временный свиток - перехватываем РЕАЛЬНЫЙ путь здесь!
                if manuscriptView == temporaryScroll {
                    if !destinationString.isEmpty && 
                       destinationString != "about:blank" &&
                       !destinationString.hasPrefix("about:") {
                        // Загружаем в основной свиток
                        if let mainManuscript = ancientScrollView {
                            mainManuscript.load(URLRequest(url: destination))
                            temporaryScroll = nil
                        }
                        decisionHandler(.cancel)
                        return
                    }
                }
                
                let pathScheme = destination.scheme?.lowercased()
                
                // Открываем внешние схемы в королевстве (системе)
                if let pathScheme = pathScheme,
                   pathScheme != "http", pathScheme != "https", pathScheme != "about" {
                    UIApplication.shared.open(destination, options: [:], completionHandler: nil)
                    decisionHandler(.cancel)
                    return
                }
                
                // Королевская авторизация popup - загружаем в том же свитке (со свайпом назад)
                if navigationAction.targetFrame == nil {
                    manuscriptView.load(URLRequest(url: destination))
                    decisionHandler(.cancel)
                    return
                }
            }
            decisionHandler(.allow)
        }
        
        // Обработка дочерних свитков - перехватываем путь для основного свитка
        public func webView(_ manuscriptView: WKWebView,
                            createWebViewWith configuration: WKWebViewConfiguration,
                            for navAction: WKNavigationAction,
                            windowFeatures: WKWindowFeatures) -> WKWebView? {
            
            // Если путь есть - загружаем в текущий свиток
            if let destination = navAction.request.url, 
               !destination.absoluteString.isEmpty,
               destination.absoluteString != "about:blank" {
                manuscriptView.load(URLRequest(url: destination))
                return nil
            }
            
            // Если путь пустой - создаем СКРЫТЫЙ временный свиток
            // Он перехватит путь, который загрузит скрипт, и передаст в основной свиток
            let hiddenScroll = WKWebView(frame: .zero, configuration: configuration)
            hiddenScroll.navigationDelegate = self
            hiddenScroll.uiDelegate = self
            hiddenScroll.isHidden = true
            
            self.temporaryScroll = hiddenScroll
            return hiddenScroll
        }
        
        // Закрытие временного свитка
        public func webViewDidClose(_ manuscriptView: WKWebView) {
            if manuscriptView == temporaryScroll {
                temporaryScroll = nil
            }
        }
        
        // Обработка начала навигации
        public func webView(_ manuscriptView: WKWebView, didStartProvisionalNavigation manuscriptNavigation: WKNavigation!) {
            // Если это временный свиток - перехватываем РЕАЛЬНЫЙ путь (не about:blank)
            if manuscriptView == temporaryScroll, let realDestination = manuscriptView.url {
                let destinationString = realDestination.absoluteString
                
                // Игнорируем пустые пути и about:blank
                if !destinationString.isEmpty && 
                   destinationString != "about:blank" &&
                   !destinationString.hasPrefix("about:") {
                    // Загружаем в основной свиток
                    if let mainManuscript = ancientScrollView {
                        mainManuscript.load(URLRequest(url: realDestination))
                        temporaryScroll = nil
                    }
                    return
                }
            }
        }
        
        // Обработка завершения загрузки
        public func webView(_ manuscriptView: WKWebView, didFinish manuscriptNavigation: WKNavigation!) {
            manuscriptRefreshControl?.endRefreshing()
        }
        
        // Обработка ошибок загрузки
        public func webView(_ manuscriptView: WKWebView, didFail manuscriptNavigation: WKNavigation!, withError manuscriptError: Error) {
            manuscriptRefreshControl?.endRefreshing()
        }
        
        // Обработка ошибок загрузки (провизорная навигация)
        public func webView(_ manuscriptView: WKWebView, didFailProvisionalNavigation manuscriptNavigation: WKNavigation!, withError manuscriptError: Error) {
            // Обработка ошибок свитка
        }
    }
}

// MARK: -- Public Structures

/// SwiftUI обертка для ParchmentScroll с отступами от safe area
public struct EnchantedParchmentScroll: View {
    
    // MARK: - Public Properties
    
    let urlString: String
    let allowsGestures: Bool
    let enableRefresh: Bool
    
    // MARK: - Init
    
    public init(urlString: String, allowsGestures: Bool = true, enableRefresh: Bool = true) {
        self.urlString = urlString
        self.allowsGestures = allowsGestures
        self.enableRefresh = enableRefresh
    }
    
    // MARK: - Body
    
    public var body: some View {
        ZStack {
            // Черный фон пергамента
            Color.black
                .ignoresSafeArea()
            
            // Древний свиток с отступами от safe area
            ParchmentScroll(
                urlString: urlString,
                allowsGestures: allowsGestures,
                enableRefresh: enableRefresh
            )
            .ignoresSafeArea(.keyboard)
            .onAppear {
               
                
                // Запрос королевской оценки при третьем запуске
                let crierCallCount = UserDefaults.standard.integer(forKey: "medievalCrierCallCount")
                if crierCallCount == 2 {
                    if let royalScene = UIApplication.shared
                        .connectedScenes
                        .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
                        SKStoreReviewController.requestReview(in: royalScene)
                    }
                }
            }
        }
    }
}

