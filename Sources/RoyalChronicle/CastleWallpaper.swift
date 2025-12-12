import SwiftUI

// MARK: -- Internal Structures

/// Castle wallpaper с движущимися звездами
struct CastleWallpaper: View {
    
    // MARK: - Public Properties
    
    let starCount: Int
    let speed: Double
    
    // MARK: - Private Properties
    
    @State private var celestialBodies: [CelestialBody] = []
    
    // MARK: - Private Nested Structures
    
    struct CelestialBody: Identifiable {
        let id = UUID()
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
        let brightness: Double
    }
    
    // MARK: - Body
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black
                
                ForEach(celestialBodies) { celestialBody in
                    Circle()
                        .fill(Color.white)
                        .frame(width: celestialBody.size, height: celestialBody.size)
                        .opacity(celestialBody.brightness)
                        .position(x: celestialBody.x, y: celestialBody.y)
                }
            }
            .onAppear {
                summonCelestialBodies(in: geometry.size)
                animateCelestialBodies()
            }
        }
    }
    
    // MARK: - Private Functions
    
    private func summonCelestialBodies(in size: CGSize) {
        celestialBodies = (0..<starCount).map { _ in
            CelestialBody(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height),
                size: CGFloat.random(in: 1...3),
                brightness: Double.random(in: 0.3...1.0)
            )
        }
    }
    
    private func animateCelestialBodies() {
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            withAnimation(.linear(duration: 0.1)) {
                for bodyIndex in celestialBodies.indices {
                    celestialBodies[bodyIndex] = CelestialBody(
                        x: celestialBodies[bodyIndex].x + CGFloat(speed),
                        y: celestialBodies[bodyIndex].y,
                        size: celestialBodies[bodyIndex].size,
                        brightness: celestialBodies[bodyIndex].brightness
                    )
                    
                    // Перемещаем celestial bodies, которые вышли за границы
                    // Используем большое значение для кроссплатформенности
                    if celestialBodies[bodyIndex].x > 1000 {
                        celestialBodies[bodyIndex] = CelestialBody(
                            x: -10,
                            y: celestialBodies[bodyIndex].y,
                            size: celestialBodies[bodyIndex].size,
                            brightness: celestialBodies[bodyIndex].brightness
                        )
                    }
                }
            }
        }
    }
}

