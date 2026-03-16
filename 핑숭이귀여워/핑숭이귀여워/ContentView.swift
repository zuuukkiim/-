import SwiftUI
import Combine
import AVFoundation // 👈 소리 재생을 담당하는 필수 도구입니다.

// 🎵 사운드 재생을 관리하는 매니저 클래스
class SoundManager {
    static let shared = SoundManager()
    var player: AVAudioPlayer?
    
    func playSound(soundFileName: String) {
        // 프로젝트에 추가된 mp3 파일을 찾습니다. (확장자가 wav라면 "wav"로 변경하세요)
        guard let url = Bundle.main.url(forResource: soundFileName, withExtension: "mp3") else {
            print("🚨 에러: \(soundFileName).mp3 파일을 찾을 수 없습니다!")
            return
        }
        
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.play()
        } catch {
            print("🚨 사운드 재생 실패: \(error.localizedDescription)")
        }
    }
}

// 원숭이 데이터 모델
struct Monkey: Identifiable {
    let id = UUID()
    let soundText: String       // 화면에 띄울 말풍선 텍스트
    let soundFileName: String   // 재생할 실제 소리 파일 이름
    let emoji: String = "🐒"
}

struct ContentView: View {
    // 5마리의 원숭이 데이터 (말풍선 텍스트와 각각의 파일 이름 매칭)
    let monkeys = [
        Monkey(soundText: "띠용~", soundFileName: "sound_ddiyong"),
        Monkey(soundText: "우왓~", soundFileName: "sound_uwat"),
        Monkey(soundText: "뿌웅~", soundFileName: "sound_bbuung"),
        Monkey(soundText: "대앰~", soundFileName: "sound_daaaam"),
        Monkey(soundText: "슥헐~", soundFileName: "sound_skrr")
    ]
    
    @State private var activeMonkeyID: UUID? = nil
    @State private var positions: [UUID: CGPoint] = [:]
    
    let timer = Timer.publish(every: 2.0, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.green.opacity(0.15)
                    .edgesIgnoringSafeArea(.all)
                
                Text("도망가는 원숭이를 터치해보세요!")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                    .position(x: geometry.size.width / 2, y: 60)
                
                ForEach(monkeys) { monkey in
                    MonkeyView(
                        monkey: monkey,
                        isActive: activeMonkeyID == monkey.id,
                        onTap: {
                            // 1. 말풍선 띄우기 애니메이션
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                activeMonkeyID = monkey.id
                            }
                            // 2. 해당 원숭이에 맞는 실제 소리 재생하기 🔊
                            SoundManager.shared.playSound(soundFileName: monkey.soundFileName)
                        }
                    )
                    .position(
                        x: (positions[monkey.id]?.x ?? 0.5) * geometry.size.width,
                        y: (positions[monkey.id]?.y ?? 0.5) * geometry.size.height
                    )
                    .animation(.easeInOut(duration: 2.5), value: positions[monkey.id])
                }
            }
            .onAppear {
                setRandomPositions()
            }
            .onReceive(timer) { _ in
                setRandomPositions()
            }
        }
    }
    
    private func setRandomPositions() {
        for monkey in monkeys {
            let randomX = CGFloat.random(in: 0.15...0.85)
            let randomY = CGFloat.random(in: 0.15...0.85)
            positions[monkey.id] = CGPoint(x: randomX, y: randomY)
        }
    }
}

// 원숭이 1마리의 뷰
struct MonkeyView: View {
    let monkey: Monkey
    let isActive: Bool
    let onTap: () -> Void
    
    var body: some View {
        VStack(spacing: 5) {
            ZStack {
                if isActive {
                    Text(monkey.soundText)
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 2)
                        .transition(.scale(scale: 0.5, anchor: .bottom).combined(with: .opacity))
                } else {
                    Text(" ")
                        .padding(.vertical, 8)
                }
            }
            .frame(height: 40)
            
            Button(action: onTap) {
                Text(monkey.emoji)
                    .font(.system(size: 60))
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
}

#Preview {
    ContentView()
}
