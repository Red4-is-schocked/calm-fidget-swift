import SwiftUI

enum Toy: Int, CaseIterable, Identifiable {
    case spin, zipper, ball, shatter, buddy, bubbles, breathe, maze, spinner, gravity, cradle, pool, snake

    var id: Int { rawValue }

    var name: String {
        ["Spin Dial", "Zipper", "Glow Ball", "Shatter", "Buddy", "Bubble Wrap", "Breathe", "Tilt Maze", "Fidget Spinner", "Gravity Ball", "Newton's Cradle", "Mini Pool", "Snake"][rawValue]
    }
    var hint: String {
        ["Spin it with your finger and let it fly",
         "Drag the slider down to unzip",
         "Drag the ball around, tap for ripples",
         "Tap anywhere to crack the ice",
         "Hold your finger on Buddy to make him happy",
         "Pop every bubble, slide to pop many",
         "Follow the circle, tap to pause",
         "Tilt your phone to roll the ball into the glowing centre",
         "Flick the three arms and watch it spin",
         "Tilt your phone, or hold the ball with your finger",
         "Pull a ball sideways, let go, and listen",
         "Drag back from the orange ball and let go to shoot",
         "Swipe to steer, eat the red dots"][rawValue]
    }
    var color: Color {
        [Color(hex: 0x8FD8FF), Color(hex: 0xFFB86B), Color(hex: 0xB58CFF), Color(hex: 0x7FF0D0),
         Color(hex: 0xFF8FC8), Color(hex: 0x9DFF7A), Color(hex: 0x7AA8FF), Color(hex: 0xFF7A6B), Color(hex: 0xC9B8FF), Color(hex: 0xE6E0F5), Color(hex: 0xFFD166), Color(hex: 0xDCE4FF), Color(hex: 0xD7FF5A)][rawValue]
    }
    func makeSim() -> ToySim {
        switch self {
        case .spin: return SpinSim(color: color)
        case .zipper: return ZipperSim(color: color)
        case .ball: return BallSim(color: color)
        case .shatter: return ShatterSim(color: color)
        case .buddy: return BuddySim(color: color)
        case .bubbles: return BubbleSim(color: color)
        case .breathe: return BreatheSim(color: color)
        case .maze: return MazeSim(color: color)
        case .spinner: return SpinnerSim(color: color)
        case .gravity: return GravityBallSim(color: color)
        case .cradle: return CradleSim(color: color)
        case .pool: return PoolSim(color: color)
        case .snake: return SnakeSim(color: color)
        }
    }
}

struct ContentView: View {
    @State private var index = 0
    @AppStorage("sound") private var sound = true
    @AppStorage("haptics") private var haptics = true

    private var toy: Toy { Toy.allCases[index] }

    var body: some View {
        ZStack {
            RadialGradient(colors: [toy.color.opacity(0.3), Color(hex: 0x0E0D0B)],
                           center: .center, startRadius: 0, endRadius: 520)
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.5), value: index)

            VStack(spacing: 24) {
                Text("CALM FIDGET")
                    .font(.caption.weight(.bold))
                    .tracking(5)
                    .foregroundColor(.white.opacity(0.55))

                DeviceView(toy: toy)
                    .padding(.horizontal, 26)

                HStack(spacing: 12) {
                    roundButton("chevron.left") { go(-1) }
                    VStack(spacing: 7) {
                        Text(toy.name)
                            .font(.system(.headline, design: .rounded))
                            .foregroundColor(.white)
                        HStack(spacing: 6) {
                            ForEach(Toy.allCases) { t in
                                Capsule()
                                    .fill(t == toy ? toy.color : Color.white.opacity(0.3))
                                    .frame(width: t == toy ? 16 : 6, height: 6)
                            }
                        }
                        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: index)
                    }
                    .frame(minWidth: 130)
                    roundButton("chevron.right") { go(1) }
                }
                .padding(8)
                .background(.ultraThinMaterial, in: Capsule())

                Text(toy.hint)
                    .font(.footnote)
                    .foregroundColor(.white.opacity(0.5))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)

                HStack(spacing: 16) {
                    toggle(sound ? "speaker.wave.2.fill" : "speaker.slash.fill", on: sound) { sound.toggle() }
                    toggle(haptics ? "iphone.radiowaves.left.and.right" : "iphone.slash", on: haptics) {
                        haptics.toggle()
                        Haptics.shared.tap()
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func go(_ d: Int) {
        index = (index + d + Toy.allCases.count) % Toy.allCases.count
        Haptics.shared.select()
        Synth.shared.tone(700, 0.04, .square, 0.05)
    }

    private func roundButton(_ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title3.weight(.semibold))
                .foregroundColor(.black)
                .frame(width: 46, height: 46)
                .background(Circle().fill(Color.white))
        }
        .buttonStyle(PressStyle())
    }

    private func toggle(_ icon: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.body.weight(.semibold))
                .foregroundColor(on ? toy.color : .white.opacity(0.5))
                .frame(width: 44, height: 44)
                .background(.ultraThinMaterial, in: Circle())
        }
        .buttonStyle(PressStyle())
    }
}

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.88 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct DeviceView: View {
    let toy: Toy

    private let gold = AngularGradient(colors: [
        Color(hex: 0x7A5A12), Color(hex: 0xFFE9A3), Color(hex: 0xC99A2E), Color(hex: 0xFFF3C4),
        Color(hex: 0x8A6418), Color(hex: 0xE8C25A), Color(hex: 0x7A5A12)
    ], center: .center, angle: .degrees(210))

    var body: some View {
        ZStack {
            Circle()
                .fill(gold)
                .shadow(color: .black.opacity(0.6), radius: 20, x: 0, y: 14)
                .shadow(color: toy.color.opacity(0.45), radius: 40)
            Circle()
                .strokeBorder(Color.white.opacity(0.35), lineWidth: 1.5)
            Circle()
                .fill(Color.black)
                .padding(13)
            ToyCanvas(make: toy.makeSim)
                .id(toy)
                .clipShape(Circle())
                .padding(16)
            Circle()
                .fill(LinearGradient(colors: [Color.white.opacity(0.13), .clear], startPoint: .topLeading, endPoint: .center))
                .padding(16)
                .allowsHitTesting(false)
        }
        .overlay(alignment: .trailing) {
            Circle()
                .fill(toy.color)
                .frame(width: 7, height: 7)
                .shadow(color: toy.color, radius: 5)
                .padding(.trailing, 3)
                .allowsHitTesting(false)
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: 380)
    }
}
