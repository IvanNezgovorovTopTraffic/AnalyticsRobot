import SwiftUI

// MARK: -- Internal Structures

/// Анимированный blazoning crest с пульсирующим эффектом
struct BlazoningCrest: View {
    
    // MARK: - Public Properties
    
    let size: CGFloat
    let color: Color
    let duration: Double
    
    // MARK: - Private Properties
    
    @State private var heraldryScale: CGFloat = 1.0
    @State private var heraldryRotation: Double = 0
    
    // MARK: - Body
    
    var body: some View {
        Image(systemName: "star.fill")
            .font(.system(size: size))
            .foregroundColor(color)
            .scaleEffect(heraldryScale)
            .rotationEffect(.degrees(heraldryRotation))
            .onAppear {
                withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                    heraldryScale = 1.3
                }
                withAnimation(.linear(duration: duration * 2).repeatForever(autoreverses: false)) {
                    heraldryRotation = 360
                }
            }
    }
}

