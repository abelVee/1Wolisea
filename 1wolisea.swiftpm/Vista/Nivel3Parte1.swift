import SwiftUI
import AVFoundation

struct Nivel3: View {
    @State private var navigateToContentView = false
    @State private var opacity: Double = 1.0
    @State private var fraseOpacity: Double = 1.0
    @State private var canCharacterMove = false
    @State private var showDialog = false // Controla la visibilidad del diálogo
    @StateObject private var audioManager = AudioManagerBallena()

    var body: some View {
        ZStack {
            if navigateToContentView {
                Nivel3Parte2()
                    .transition(.move(edge: .bottom))
                    .navigationBarBackButtonHidden(true)
            } else {
                ZStack {
                    Image("nivel3")
                        .resizable()
                        .frame(width: 1134, height: 745)
                        .ignoresSafeArea()
                    
                    VStack {
                        Text("The sea is not a garbage dump, Every action counts.")
                            .font(.system(size: 25, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding()
                            .background(Color.black.opacity(0.7))
                            .cornerRadius(15)
                            .opacity(fraseOpacity)
                            .padding(.top, 50)
                            .onAppear {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                    withAnimation(.easeInOut(duration: 1)) {
                                        fraseOpacity = 0
                                    }
                                    // Activar el diálogo después de que el texto desaparezca
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                                        showDialog = true
                                    }
                                }
                            }
                        Spacer()
                    }
                    
                    VStack {
                        AnimatedImageView2(navigateToContentView: $navigateToContentView, canMove: $canCharacterMove, showDialog: $showDialog)
                            .frame(width: 1100, height: 1090)
                            .padding(.bottom, -450)
                            .padding(.leading, 270)
                    }
                    
                    VStack {
                        Spacer()
                        Button(action: {
                            withAnimation {
                                navigateToContentView = true
                            }
                        }) {
                            Image("Next")
                                .resizable()
                                .frame(width: 120, height: 80)
                                .opacity(opacity)
                        }
                        .padding(.leading, 1000)
                        .padding(.top, -110)
                        .onAppear {
                            withAnimation(Animation.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
                                opacity = 0.3
                            }
                        }
                    }
                }
                .onAppear {
                    audioManager.playBackgroundMusic(named: "musicaFondoTriste")
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 7) { // Esperar hasta que desaparezca el texto
                        canCharacterMove = true
                    }
                }
                .onDisappear {
                    audioManager.stopBackgroundMusic()
                }
            }
        }
    }
}

struct AnimatedImageView2: View {
    @Binding var navigateToContentView: Bool
    @Binding var canMove: Bool
    @Binding var showDialog: Bool // Controla la visibilidad del diálogo

    @State private var currentPersonajeFrame = 0
    @State private var personajeHorizontalOffset: CGFloat = -500
    @State private var personajeTargetOffset: CGFloat? = nil
    @State private var isPersonajeMoving = false
    @State private var isPersonajeMovingLeft = false
    @State private var dialogText = "The silence of the animals is a cry for help."
    let personajeImageCount = 19
    let personajeTimer = Timer.publish(every: 0.06, on: .main, in: .common).autoconnect()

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
                                .frame(width: 230, height: 250)
                                .offset(x: personajeHorizontalOffset)
                        }
                    }
                    
                    if showDialog { // Mostrar el diálogo solo si showDialog es true
                        DialogView(text: dialogText)
                            .offset(x: personajeHorizontalOffset + (isPersonajeMovingLeft ? -200 : 139), y: -125)
                            .onAppear {
                                // Ocultar el diálogo después de 5 segundos
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                    withAnimation {
                                        showDialog = false
                                    }
                                }
                            }
                    }
                }
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        withAnimation {
                            dialogText = "Let's act before it’s too late!"
                        }
                    }
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        if canMove { // Solo permitir moverse si canMove ya es true
                            canMove = true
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
                            
                            if personajeHorizontalOffset > 200 {
                                navigateToContentView = true
                            }
                        } else {
                            personajeHorizontalOffset += personajeHorizontalOffset < target ? 19 : -19
                        }
                    }
                }
            }
        }
    }
}

@MainActor
class AudioManagerBallena: ObservableObject {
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

struct DialogView1: View {
    let text: String

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white)
                .frame(width: 180, height: 80)

            Triangle1()
                .fill(Color.white)
                .frame(width: 18, height: 20)
                .offset(x: -6, y: 60)

            Text(text)
                .font(.footnote)
                .foregroundColor(.black)
                .padding(10)
                .frame(width: 200, height: 80, alignment: .leading)
        }
    }
}

struct Triangle1: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.midY), control: CGPoint(x: rect.midX, y: rect.minY - 4))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY), control: CGPoint(x: rect.minX - 10, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY), control: CGPoint(x: rect.maxX + 10, y: rect.midY))
        
        path.closeSubpath()
        return path
    }
}
