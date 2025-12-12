import SwiftUI

// MARK: -- Internal Structures

/// Coat of arms с вращающимися элементами
struct CoatOfArms: View {
    
    // MARK: - Public Properties
    
    let elementCount: Int
    let size: CGFloat
    let colors: [Color]
    
    // MARK: - Private Properties
    
    @State private var heraldryRotation: Double = 0
    
    // MARK: - Body
    
    var body: some View {
        ZStack {
            ForEach(0..<elementCount, id: \.self) { shieldIndex in
                Circle()
                    .fill(colors[shieldIndex % colors.count])
                    .frame(width: 20, height: 20)
                    .offset(x: size * 0.4)
                    .rotationEffect(.degrees(Double(shieldIndex) * 360.0 / Double(elementCount)))
                    .rotationEffect(.degrees(heraldryRotation))
            }
        }
        .frame(width: size, height: size)
        .onAppear {
            withAnimation(.linear(duration: 5.0).repeatForever(autoreverses: false)) {
                heraldryRotation = 360
            }
        }
    }
}

