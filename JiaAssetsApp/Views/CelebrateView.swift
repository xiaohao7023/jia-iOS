import SwiftUI

struct CelebrateView: View {
    let emojis = ["🎉", "✨", "💰", "🎊", "⭐", "💵"]
    @State private var particles: [CelebrateParticle] = []

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { p in
                    Text(p.emoji)
                        .font(.system(size: p.size))
                        .position(x: p.x, y: p.y)
                        .opacity(p.opacity)
                        .rotationEffect(.degrees(p.rotation))
                }
            }
            .onAppear {
                spawnParticles(in: geo.size)
            }
        }
    }

    private func spawnParticles(in size: CGSize) {
        let count = 36
        for i in 0..<count {
            let p = CelebrateParticle(
                id: UUID(),
                emoji: emojis.randomElement()!,
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: -80...0),
                size: CGFloat.random(in: 20...34),
                endY: size.height + 60,
                delay: Double(i) * 0.03,
                duration: Double.random(in: 2.0...3.5),
                rotation: Double.random(in: -30...30)
            )
            particles.append(p)
        }

        for p in particles {
            withAnimation(.easeIn.delay(p.delay)) {
                if let idx = particles.firstIndex(where: { $0.id == p.id }) {
                    particles[idx].y = p.endY
                    particles[idx].opacity = 0
                }
            }
        }
    }
}

struct CelebrateParticle: Identifiable {
    let id: UUID
    let emoji: String
    var x: CGFloat
    var y: CGFloat
    let size: CGFloat
    let endY: CGFloat
    let delay: Double
    let duration: Double
    let rotation: Double
    var opacity: Double = 1
}
