import SwiftUI

// MARK: -- Internal Structures

/// Красивый tapestry screen с градиентом и анимированным лоадером
struct TapestryView: View {
    
    // MARK: - Public Properties
    
    let gradientColors: [Color]
    let textColor: Color
    let loaderColor: Color
    let loadingText: String
    
    // MARK: - Private Properties
    
    @State private var spinningWheel: Double = 0
    @State private var pulseEffect: CGFloat = 1.0
    @State private var flickeringCandle: Double = 0.8
    
    // MARK: - Body
    
    var body: some View {
        ZStack {
            // Градиентный фон гобелена
            LinearGradient(
                gradient: Gradient(colors: gradientColors),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Анимированное королевское колесо
                ZStack {
                    // Внешний круг
                    Circle()
                        .stroke(loaderColor.opacity(0.3), lineWidth: 8)
                        .frame(width: 80, height: 80)
                    
                    // Внутренний круг с анимацией
                    Circle()
                        .trim(from: 0, to: 0.7)
                        .stroke(
                            loaderColor,
                            style: StrokeStyle(
                                lineWidth: 8,
                                lineCap: .round
                            )
                        )
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(spinningWheel))
                        .scaleEffect(pulseEffect)
                }
                
                // Текст загрузки
                Text(loadingText)
                    .font(.system(size: 24, weight: .medium, design: .rounded))
                    .foregroundColor(textColor)
                    .opacity(flickeringCandle)
                
                Spacer()
            }
        }
        .onAppear {
            beginMedievalAnimations()
        }
    }
    
    // MARK: - Private Functions
    
    private func beginMedievalAnimations() {
        // Анимация вращения колеса
        withAnimation(.linear(duration: 1.0).repeatForever(autoreverses: false)) {
            spinningWheel = 360
        }
        
        // Анимация пульсации
        withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
            pulseEffect = 1.2
        }
        
        // Анимация мерцания свечи
        withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
            flickeringCandle = 0.3
        }
    }
}

