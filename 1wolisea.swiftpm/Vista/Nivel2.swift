import SwiftUI
import AVFoundation

struct Nivel2: View {
    @State private var rotationAngle: Double = 0
    @State private var currentText: String = ""
    @StateObject private var audioManagerFinal = AudioManagerFinal()
    let frases = [
        "The water that was once clear is now dark and murky.",
        "The fish have disappeared, leaving a lifeless river.",
        "The air is thick with smoke, every breath is a battle.",
        "The fields that were once fertile are now dry and barren lands.",
        "The voices of children playing have been replaced by coughing and silence.",
        "This is the price of ignoring nature..."
    ]
    @State private var currentIndex: Int = 0
    @State private var blurEffect: Bool = false // Para desenfoque de fondo y hélices
    @State private var fadeOutText: Bool = false // Para desvanecer las frases
    @State private var showGameName: Bool = false // Para mostrar "1wolisea"
    @State private var showSubtitle: Bool = false // Para mostrar "A world, A life, A sea"
    @State private var timer: Timer?

    var body: some View {
        ZStack {
            // Imagen de fondo con desenfoque progresivo
            Image("escenarioPrueba")
                .resizable()
                .frame(width: 1136, height: 800)
                .blur(radius: blurEffect ? 10 : 0)
                .animation(.easeInOut(duration: 2), value: blurEffect)

            VStack(spacing: 30) {
                ZStack {
                    Image("base")
                        .resizable()
                        .frame(width: 45, height: 150)
                        .offset(x: -380, y: -150)
                        .blur(radius: blurEffect ? 10 : 0)
                    
                    Image("elice1")
                        .resizable()
                        .frame(width: 170, height: 170)
                        .offset(y: -15)
                        .rotationEffect(.degrees(rotationAngle))
                        .animation(.linear(duration: 9.0).repeatForever(autoreverses: false), value: rotationAngle)
                        .padding(.bottom, 450)
                        .padding(.horizontal, -486)
                        .blur(radius: blurEffect ? 10 : 0)

                    Image("base")
                        .resizable()
                        .frame(width: 35, height: 120)
                        .offset(x: -10, y: -185)
                        .blur(radius: blurEffect ? 10 : 0)
                    
                    Image("elice1")
                        .resizable()
                        .frame(width: 120, height: 120)
                        .offset(y: -15)
                        .rotationEffect(.degrees(rotationAngle))
                        .animation(.linear(duration: 9.0).repeatForever(autoreverses: false), value: rotationAngle)
                        .padding(.bottom, 485)
                        .padding(.horizontal, -90)
                        .blur(radius: blurEffect ? 10 : 0)

                    Image("base")
                        .resizable()
                        .frame(width: 28, height: 100)
                        .offset(x: 250, y: -160)
                        .blur(radius: blurEffect ? 10 : 0)
                    
                    Image("elice1")
                        .resizable()
                        .frame(width: 100, height: 100)
                        .offset(y: -15)
                        .rotationEffect(.degrees(rotationAngle))
                        .animation(.linear(duration: 9.0).repeatForever(autoreverses: false), value: rotationAngle)
                        .padding(.bottom, 420)
                        .padding(.leading, 475)
                        .blur(radius: blurEffect ? 10 : 0)
                }
                
                // Mostrar frases con desvanecimiento al final
                Text(currentText)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.black.opacity(0.6).cornerRadius(10))
                    .opacity(fadeOutText ? 0 : 0.8)
                    .animation(.easeOut(duration: 2), value: fadeOutText)
                    .onAppear {
                        showNextPhrase()
                    }
                    .offset(y: -600)
            }
            
            if showGameName {
                VStack {
                    Text("1wolisea")
                        .font(.custom("Impact", size: 100))
                        .foregroundColor(.white)
                        .transition(.opacity)
                        .animation(.easeIn(duration: 1.5), value: showGameName)
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                                withAnimation {
                                    showGameName = false
                                    showSubtitle = true
                                }
                            }
                        }
                }
            }
            
            if showSubtitle {
                Text("A world, A life, A sea")
                    .font(.custom("Impact", size: 100))
                    .foregroundColor(.white)
                    .transition(.opacity)
                    .animation(.easeIn(duration: 2), value: showSubtitle)
            }
        }
        .onAppear {
            startAnimation()
            audioManagerFinal.playBackgroundMusic(named: "musicaFondoTriste") // Iniciar música de inmediato
        }
    }
    
    
    
    
    func startAnimation() {
        rotationAngle = 360
    }
    
    func showNextPhrase() {
        if currentIndex < frases.count {
            currentText = frases[currentIndex]
            currentIndex += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                showNextPhrase()
            }
        } else {
            // Iniciar desenfoque y desvanecer frases cuando termine la última frase
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                withAnimation {
                    fadeOutText = true
                    blurEffect = true
                }
            }
            // Mostrar "1wolisea" después de un pequeño retraso
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                withAnimation {
                    showGameName = true
                }
            }
        }
    }
    
    @MainActor
    class AudioManagerFinal: ObservableObject {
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
    
    private func startSoundTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 8.0, repeats: true) { [weak audioManagerFinal] _ in
            DispatchQueue.main.async {
                audioManagerFinal?.playSoundOnce(named: "musicaFondoTriste")
            }
        }
    }

    private func stopSoundTimer() {
        timer?.invalidate()
        timer = nil
    }
}
