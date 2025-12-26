import SwiftUI
import AVFoundation

struct Nivel3Parte2: View {
    @State private var currentImageIndex = 0
    @State private var isMiniGamePresented = false
    @State private var isBagRemoved = false
    @State private var navigateToNextView = false
    @StateObject private var audioManager = AudioManagerFoca()
    @State private var timer: Timer?
    @State private var navigateToContentView2 = false
    @State private var nextButtonOpacity: Double = 0.0

    private let images = ["foca0", "foca1"]

    var body: some View {
        if navigateToContentView2 {
            Nivel3Parte3()
                .transition(.move(edge: .bottom))
                .navigationBarBackButtonHidden(true)
        } else {
            ZStack {
                Image("fondoNivel3")
                    .resizable()
                    .frame(width: 1190, height: 865)
                
                VStack {
                    AnimatedImageView9(navigateToContentView: $navigateToContentView2) // Aquí la referencia correcta
                        .frame(width:1100, height: 800)
                        .padding(.bottom, -290)
                        .padding(.leading, -50)
                }
                
                VStack {
                    Text("Help the seal escape from the plastic bag.")

                        .font(.system(size: 25, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding()
                        .background(Color.black.opacity(0.7))
                        .cornerRadius(15)
    
                        .padding(.top, -100)
                    
                    
                    
                    
                    Image(isBagRemoved ? "focaSinBolsa" : images[currentImageIndex])
                        .resizable()
                        .scaledToFit()
                        .frame(width: 300)
                        .padding(.top, 380)
                        .padding(.leading, 200)
                        .onTapGesture {
                            isMiniGamePresented = true
                        }
                        .onAppear {
                            if !isBagRemoved {
                                startAnimation()
                            }
                            if timer == nil {
                                startSoundTimer()
                            }
                            audioManager.playBackgroundMusic(named: "musicaFondoTriste")
                        }

                    if isBagRemoved {
                        Image("Next")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 150)
                            .opacity(nextButtonOpacity)
                            .padding(.top, -120)
                            .padding(.leading, 860)
                            .onTapGesture {
                                stopSoundTimer()
                                audioManager.stopSound()
                                audioManager.stopBackgroundMusic()
                                withAnimation {
                                    navigateToContentView2 = true
                                }
                            }
                            .onAppear {
                                startNextButtonBlinking()
                            }
                    }
                }
            }
            .sheet(isPresented: $isMiniGamePresented) {
                MiniJuegoFoca(isBagRemoved: $isBagRemoved)
                    .cornerRadius(35)
            }
            .onDisappear {
                stopSoundTimer()
                audioManager.stopSound()
                audioManager.stopBackgroundMusic()
            }
        }
    }

    private func startAnimation() {
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            DispatchQueue.main.async {
                currentImageIndex = (currentImageIndex + 1) % images.count
            }
        }
    }

    private func startSoundTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 8.0, repeats: true) { [weak audioManager] _ in
            DispatchQueue.main.async {
                audioManager?.playSoundOnce(named: "sonidoFoca")
            }
        }
    }

    private func stopSoundTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func startNextButtonBlinking() {
        withAnimation(Animation.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
            nextButtonOpacity = 1.0
        }
    }
}

// **Mueve aquí la estructura AnimatedImageView9 fuera de AudioManagerFoca**
struct AnimatedImageView9: View {
    @State private var currentPersonajeFrame = 0
    @State private var personajeHorizontalOffset: CGFloat = -500
    @State private var personajeTargetOffset: CGFloat? = nil
    @State private var isPersonajeMoving = false
    @State private var isPersonajeMovingLeft = false
    @State private var canMove = true
    let personajeImageCount = 19
    let personajeTimer = Timer.publish(every: 0.06, on: .main, in: .common).autoconnect()
    
    @Binding var navigateToContentView: Bool

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture { location in
                        if canMove {
                            personajeTargetOffset = location.x - geometry.size.width / 2
                            isPersonajeMovingLeft = (personajeTargetOffset ?? 0) < personajeHorizontalOffset
                            isPersonajeMoving = true
                        }
                    }
                
                ZStack {
                    Group {
                        let personajeImageName = isPersonajeMovingLeft
                        ? "personajeAnimadoIzq_\(currentPersonajeFrame)"
                        : "personajeAnimado_\(currentPersonajeFrame)"
                        
                        if let image = UIImage(named: personajeImageName) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 850, height: 240)
                                .offset(x: personajeHorizontalOffset)
                        }
                    }
                }
                .onReceive(personajeTimer) { _ in
                    guard let target = personajeTargetOffset else { return }
                    if isPersonajeMoving {
                        currentPersonajeFrame = (currentPersonajeFrame + 1) % personajeImageCount
                        if currentPersonajeFrame == 0 { currentPersonajeFrame = 1 }
                        
                        if abs(personajeHorizontalOffset - target) <= 19 {
                            personajeHorizontalOffset = target
                            isPersonajeMoving = false
                            currentPersonajeFrame = 0
                        } else {
                            personajeHorizontalOffset += personajeHorizontalOffset < target ? 19 : -19
                        }
                    }
                    
                    if personajeHorizontalOffset > 800 {
                        navigateToContentView = true
                    }
                }
            }
        }
    }
}

// Clase para manejar audio
@MainActor
class AudioManagerFoca: ObservableObject {
    private var audioPlayer: AVAudioPlayer?
    private var backgroundPlayer: AVAudioPlayer?
    
    func playSoundOnce(named assetName: String) {
        guard let soundData = NSDataAsset(name: assetName) else {
            print("No se encontró el Data Asset llamado \(assetName).")
            return
        }
        
        do {
            audioPlayer = try AVAudioPlayer(data: soundData.data)
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
        } catch {
            print("Error al reproducir el audio desde Data Asset: \(error.localizedDescription)")
        }
    }
    
    func playBackgroundMusic(named assetName: String) {
        guard let musicData = NSDataAsset(name: assetName) else {
            print("No se encontró el Data Asset llamado \(assetName).")
            return
        }
        
        do {
            backgroundPlayer = try AVAudioPlayer(data: musicData.data)
            backgroundPlayer?.numberOfLoops = -1
            backgroundPlayer?.prepareToPlay()
            backgroundPlayer?.play()
        } catch {
            print("Error al reproducir la música de fondo: \(error.localizedDescription)")
        }
    }
    
    func stopBackgroundMusic() {
        backgroundPlayer?.stop()
        backgroundPlayer = nil
    }
    
    func stopSound() {
        audioPlayer?.stop()
        audioPlayer = nil
    }
}
