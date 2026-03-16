import SwiftUI
import Combine
import AVFoundation
import PhotosUI

// 🎵 사운드 재생 매니저
class SoundManager {
    static let shared = SoundManager()
    var player: AVAudioPlayer?
    
    func playSound(soundFileName: String) {
        guard let url = Bundle.main.url(forResource: soundFileName, withExtension: "mp3") else {
            return
        }
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.play()
        } catch {
            print("🚨 사운드 재생 실패")
        }
    }
}

// 원숭이 데이터 모델
struct Monkey: Identifiable {
    let id = UUID()
    let soundText: String
    let soundFileName: String
    let emoji: String = "🐒"
}

// 🚦 앱의 현재 화면 상태
enum AppScreen {
    case start
    case game
    case profile
}

// 🚦 전체 화면 라우터
struct ContentView: View {
    @State private var currentScreen: AppScreen = .start
    
    @State private var playerName: String = ""
    @State private var profileImageData: Data? = nil
    
    var body: some View {
        switch currentScreen {
        case .start:
            StartScreenView(currentScreen: $currentScreen)
        case .game:
            GameScreenView(currentScreen: $currentScreen)
        case .profile:
            ProfileScreenView(
                currentScreen: $currentScreen,
                playerName: $playerName,
                profileImageData: $profileImageData
            )
        }
    }
}

// 🎨 1. 시작 화면
struct StartScreenView: View {
    @Binding var currentScreen: AppScreen
    let beigeColor = Color(red: 0.96, green: 0.94, blue: 0.86)
    
    var body: some View {
        ZStack {
            Color(red: 0.2, green: 0.85, blue: 0.85).opacity(0.8)
                .edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 50) {
                Image("start_monkey")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 250, height: 250)
                    .clipShape(RoundedRectangle(cornerRadius: 30))
                    .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        currentScreen = .game
                    }
                }) {
                    Text("PLAY!")
                        .font(.system(size: 35, weight: .black, design: .rounded))
                        .foregroundColor(.brown)
                        .padding(.horizontal, 50)
                        .padding(.vertical, 20)
                        .background(
                            RoundedRectangle(cornerRadius: 40)
                                .fill(.ultraThinMaterial)
                                .opacity(0.9)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 40)
                                .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
                        )
                        .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 8)
                }
            }
        }
    }
}

// 🕹️ 2. 본 게임 화면 (텍스트 위치 & 원숭이 활동 반경 수정!)
struct GameScreenView: View {
    @Binding var currentScreen: AppScreen
    
    let monkeys = [
        Monkey(soundText: "띠용~", soundFileName: "sound_ddiyong"),
        Monkey(soundText: "우왓~", soundFileName: "sound_uwat"),
        Monkey(soundText: "뿌웅~", soundFileName: "sound_bbuung"),
        Monkey(soundText: "대앰~", soundFileName: "sound_daaaam"),
        Monkey(soundText: "슥헐~", soundFileName: "sound_skrr")
    ]
    
    @State private var activeMonkeyID: UUID? = nil
    @State private var positions: [UUID: CGPoint] = [:]
    
    @State private var score: Int = 0
    
    let timer = Timer.publish(every: 2.0, on: .main, in: .common).autoconnect()
    let beigeColor = Color(red: 0.96, green: 0.94, blue: 0.86)
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                beigeColor.edgesIgnoringSafeArea(.all)
                
                // 🛠️ 텍스트 위치를 140에서 100으로 위로 올렸습니다!
                Text("도망가는 킹숭이를 포획해라!")
                    .font(.title2)
                    .fontWeight(.black)
                    .foregroundColor(.brown)
                    .position(x: geometry.size.width / 2, y: 100)
                
                // 원숭이들 배치
                ForEach(monkeys) { monkey in
                    MonkeyView(
                        monkey: monkey,
                        isActive: activeMonkeyID == monkey.id,
                        onTap: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                activeMonkeyID = monkey.id
                            }
                            SoundManager.shared.playSound(soundFileName: monkey.soundFileName)
                            score += 1
                        }
                    )
                    .position(
                        x: (positions[monkey.id]?.x ?? 0.5) * geometry.size.width,
                        y: (positions[monkey.id]?.y ?? 0.5) * geometry.size.height
                    )
                    .animation(.easeInOut(duration: 2.5), value: positions[monkey.id])
                }
                
                // UI 오버레이
                VStack {
                    HStack {
                        // 뒤로가기 버튼
                        Button(action: {
                            withAnimation { currentScreen = .start }
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.title2.bold())
                                .foregroundColor(.brown)
                                .frame(width: 50, height: 50)
                        }
                        .background(GlassBackground())
                        
                        Spacer()
                        
                        // 스코어보드
                        HStack(spacing: 8) {
                            Text("포획:")
                                .font(.headline)
                                .foregroundColor(.brown.opacity(0.8))
                            Text("\(score)")
                                .font(.title3)
                                .fontWeight(.black)
                                .foregroundColor(.brown)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(GlassBackground(cornerRadius: 20))
                    }
                    .padding()
                    
                    Spacer()
                    
                    HStack {
                        Spacer()
                        // 프로필 버튼
                        Button(action: {
                            withAnimation { currentScreen = .profile }
                        }) {
                            Image(systemName: "person.fill")
                                .font(.title2)
                                .foregroundColor(.brown)
                                .frame(width: 60, height: 60)
                        }
                        .background(GlassBackground(cornerRadius: 30))
                    }
                    .padding()
                }
            }
            .onAppear { setRandomPositions() }
            .onReceive(timer) { _ in setRandomPositions() }
        }
    }
    
    // 🛠️ 원숭이들이 텍스트를 가리지 않도록 Y축 좌표를 조절했습니다.
    private func setRandomPositions() {
        for monkey in monkeys {
            let randomX = CGFloat.random(in: 0.15...0.85)
            // 기존 0.15에서 0.30으로 수정하여 무조건 텍스트 아래쪽에서만 놀게 만듭니다!
            let randomY = CGFloat.random(in: 0.30...0.85)
            positions[monkey.id] = CGPoint(x: randomX, y: randomY)
        }
    }
}

// 👤 3. 프로필 설정 화면
struct ProfileScreenView: View {
    @Binding var currentScreen: AppScreen
    @Binding var playerName: String
    @Binding var profileImageData: Data?
    
    @State private var selectedItem: PhotosPickerItem? = nil
    let beigeColor = Color(red: 0.96, green: 0.94, blue: 0.86)
    
    var body: some View {
        ZStack {
            beigeColor.edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 40) {
                Text("내 프로필 설정")
                    .font(.largeTitle)
                    .fontWeight(.black)
                    .foregroundColor(.brown)
                
                PhotosPicker(selection: $selectedItem, matching: .images, photoLibrary: .shared()) {
                    ZStack {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: 150, height: 150)
                            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                        
                        if let profileImageData, let uiImage = UIImage(data: profileImageData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 150, height: 150)
                                .clipShape(Circle())
                        } else {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.brown.opacity(0.5))
                        }
                    }
                }
                .onChange(of: selectedItem) { newItem in
                    Task {
                        if let data = try? await newItem?.loadTransferable(type: Data.self) {
                            profileImageData = data
                        }
                    }
                }
                
                TextField("킹숭이 사냥꾼 닉네임 입력", text: $playerName)
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .padding()
                    .background(Color.white.opacity(0.7))
                    .cornerRadius(15)
                    .padding(.horizontal, 40)
                    .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 5)
                
                Spacer().frame(height: 20)
                
                Button(action: {
                    withAnimation { currentScreen = .game }
                }) {
                    Text("완료 및 돌아가기")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 15)
                        .background(Color.brown)
                        .cornerRadius(25)
                        .shadow(color: .brown.opacity(0.4), radius: 8, x: 0, y: 4)
                }
            }
            .padding()
        }
    }
}

// ---------------------------------------------------------
// 🛠️ 재사용 가능한 컴포넌트들
// ---------------------------------------------------------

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

struct GlassBackground: View {
    var cornerRadius: CGFloat = 15
    
    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(.ultraThinMaterial)
            .opacity(0.9)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white.opacity(0.4), lineWidth: 1.5)
            )
            .shadow(color: .black.opacity(0.15), radius: 5, x: 0, y: 5)
    }
}

#Preview {
    ContentView()
}
