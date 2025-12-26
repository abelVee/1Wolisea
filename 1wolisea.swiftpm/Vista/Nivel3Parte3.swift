import SwiftUI
import AVFoundation

struct Nivel3Parte3: View {
    @State private var currentImageIndex = 0
    @State private var isMiniGamePresented = false
    @State private var misionCompletada = false // Cambiar a misionCompletada
    @State private var navigateToNextView = false // Estado para navegar a la siguiente vista
    @StateObject private var audioManager = AudioManagerTortuga() // Instancia de AudioManager
    @State private var timer: Timer? // Para controlar el temporizador

    private let imagesTortuga = ["tortuga1", "tortuga2", "tortuga5"]

    var body: some View {
        if navigateToNextView {
            Principal()
                .transition(.opacity) // Transición de desvanecimiento
                .animation(.easeInOut(duration: 2.0), value: navigateToNextView) // Animación más lenta
                .navigationBarBackButtonHidden(true)
        } else {
            ZStack {
                Image("fondoTortuga1")
                    .resizable()
                    .frame(width: 1219, height: 775)
                    .padding(.bottom, 17)
                
                VStack {
                    AnimatedImageView10(navigateToContentView: $navigateToNextView) // Aquí la referencia correcta
                        .frame(width: 1100, height: 800)
                        .padding(.bottom, -190)
                        .padding(.leading, -50)
                }
                
                VStack {
                    Text("Let's help free her from the plastic bag.")
                        .font(.system(size: 30, weight: .bold, design: .rounded)) // Fuente grande y redondeada
                        .foregroundColor(.white) // Color del texto
                        .multilineTextAlignment(.center) // Alineación centrada
                        .padding() // Espaciado interno
                        .background(Color.black.opacity(0.6)) // Fondo semitransparente
                        .cornerRadius(15)
                        .padding(.top,-100)
                    
                    Image(misionCompletada ? "TortugaSinBolsa" : imagesTortuga[currentImageIndex])
                        .resizable()
                        .scaledToFit()
                        .frame(width: 300)
                        .padding(.top, 250)
                        .padding(.leading, 200)
                        .onTapGesture {
                            isMiniGamePresented = true
                        }
                        .onAppear {
                            if !misionCompletada {
                                startAnimation()
                            }
                            if timer == nil {
                                startSoundTimer()
                            }
                            audioManager.playBackgroundMusic(named: "musicaFondoTriste")
                        }
                    
                }
            }
            .sheet(isPresented: $isMiniGamePresented) {
                MiniJuegoTortuga(misionCompletada: $misionCompletada) // Usar misionCompletada
                    .frame(width: 720, height: 995)
                    .cornerRadius(35)
            }
            .onChange(of: misionCompletada) { newValue in
                if newValue {
                    // Cuando la misión está completada, navega a Principal()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) { // Espera 2 segundos antes de navegar
                        withAnimation(.easeInOut(duration: 2.0)) { // Animación más lenta
                            navigateToNextView = true
                        }
                    }
                }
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
                currentImageIndex = (currentImageIndex + 1) % imagesTortuga.count
            }
        }
    }

    private func startSoundTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 8.0, repeats: true) { [weak audioManager] _ in
            DispatchQueue.main.async {
                audioManager?.playSoundOnce(named: "sonidoTortuga")
            }
        }
    }

    private func stopSoundTimer() {
        timer?.invalidate()
        timer = nil
    }
}

@MainActor
class AudioManagerTortuga: ObservableObject {
    private var audioPlayer: AVAudioPlayer?
    private var backgroundPlayer: AVAudioPlayer? // Para la música de fondo
    
    // Reproduce un efecto de sonido una vez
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
    
    // Reproduce música de fondo en bucle
    func playBackgroundMusic(named assetName: String) {
        guard let musicData = NSDataAsset(name: assetName) else {
            print("No se encontró el Data Asset llamado \(assetName).")
            return
        }
        
        do {
            backgroundPlayer = try AVAudioPlayer(data: musicData.data)
            backgroundPlayer?.numberOfLoops = -1 // Configura el bucle infinito
            backgroundPlayer?.prepareToPlay()
            backgroundPlayer?.play()
        } catch {
            print("Error al reproducir la música de fondo: \(error.localizedDescription)")
        }
    }
    
    // Detiene la música de fondo
    func stopBackgroundMusic() {
        backgroundPlayer?.stop()
        backgroundPlayer = nil
    }
    
    // Detiene un efecto de sonido
    func stopSound() {
        audioPlayer?.stop()
        audioPlayer = nil
    }
}

struct AnimatedImageView10: View {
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
                                .frame(width: 850, height: 270)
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
