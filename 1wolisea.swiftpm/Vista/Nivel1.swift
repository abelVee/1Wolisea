import SwiftUI
import AVFoundation



struct Nivel1: View {
    let imageNames = ["primerNivel0", "primerNivel1", "primerNivel2", "primerNivel3", "primerNivel4", "primerNivel5", "primerNivel6", "primerNivel7", "primerNivel8", "primerNivel9"]

        @State private var currentImageIndex = 0
        @State private var previousImageIndex = 0
        @State private var isTransitioning = false
        @State private var timer: Timer? = nil
        @StateObject private var audioManager = AudioManager()

        @State private var showTodosLosNiveles = false
        @State private var score = 0 // Puntos del jugador
        @State private var collectedItems = Set<String>() // Objetos recolectados
        var maxScore = 60 // Puntuación máxima para llenar el círculo
        @State private var showAlert = false // Estado para mostrar el mensaje de felicitaciones
        @State private var showCongratulations = false
    @State private var missionText = "Mission: Clean the beach by collecting the trash! \nClick on each piece to help restore the beauty of this coastal paradise."


        @State private var isNivel1Active = false // Estado para controlar la navegación a Nivel1
        @State private var showAnimatedViewAndMission = true // Estado para mostrar/ocultar AnimatedImageView y el texto de misión

        @State private var showSemilla = true // Estado para controlar la visibilidad de la imagen de la semilla
        @State private var navigateToContentView = false

        var body: some View {
            if navigateToContentView {
                Principal()
                    .transition(.move(edge: .top)) // Transición desde arriba hacia abajo
                    .navigationBarBackButtonHidden(true) // Oculta el botón de regreso
            } else {
                ZStack {
                    GeometryReader { geometry in
                        ZStack {
                            // Fondo degradado
                            LinearGradient(
                                gradient: Gradient(colors: [Color("gris"), Color("arena")]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            .edgesIgnoringSafeArea(.all)
                            
                            // Imágenes de transición
                            Image(imageNames[previousImageIndex])
                                .resizable()
                                .frame(width: 1175, height: 860)
                                .offset(x: -40, y: -62)
                                .opacity(isTransitioning ? 0 : 3)
                                .animation(.easeInOut(duration: 1.5), value: isTransitioning)
                            
                            Image(imageNames[currentImageIndex])
                                .resizable()
                                .frame(width: 1175, height: 860)
                                .offset(x: -40, y: -62)
                                .opacity(isTransitioning ? 3 : 0)
                                .animation(.easeInOut(duration: 1.5), value: isTransitioning)
                        }
                    }
                    
                    VStack {
                        if score >= maxScore {
                            // Fondo oscuro detrás del círculo
                            ZStack {
                                Color.black.opacity(0.8)
                                    .edgesIgnoringSafeArea(.all)
                                
                                VStack(spacing: 20) {
                                   
                                    
                                    // Botón para finalizar la misión
                                    Button(action: {
                                        withAnimation {
                                            navigateToContentView = true
                                        }
                                    }) {
                                        Text("Go")
                                            .font(.headline)
                                            .foregroundColor(.white)
                                            .frame(width: 90, height: 90) // Dimensiones del botón
                                            .background(
                                                Circle()
                                                    .fill(Color.green)
                                                    .shadow(color: Color.green.opacity(0.9), radius: 45, x: 0, y:0) // Luz alrededor del botón
                                            )
                                    }
                                    .padding(.leading,1000)
                                    .padding(.top,20)
                                }
                            }
                        }
                        
                        if isNivel1Active {
                            Principal()
                                .transition(.move(edge: .bottom))
                                .animation(.easeInOut, value: isNivel1Active)
                                .position(x: 567, y: -20)
                        }
                    }
                    
                    // AnimatedImageView y texto de misión
                    if showAnimatedViewAndMission {
                        VStack {
                            AnimatedImageView()
                                .frame(width: 710, height: 190)
                                .padding(.bottom, 250)
                                .padding(.leading, 320)
                        }
                        
                        VStack {
                            Text(missionText)
                                .font(.headline)
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .padding()
                                .background(Color.black.opacity(0.25))
                                .cornerRadius(10)
                                .padding(.top, -10)
                            Spacer()
                        }
                        .padding(.horizontal)
                    }
                
                Group {
                    CollectibleImage(imageName: "bolsaPlastico", position: CGPoint(x: 700, y: 700), score: $score, collectedItems: $collectedItems)
                    CollectibleImage(imageName: "bolsaPlastico", position: CGPoint(x: 900, y: 660), score: $score, collectedItems: $collectedItems)
                    CollectibleImage(imageName: "botella", position: CGPoint(x: 1100, y: 610), score: $score, collectedItems: $collectedItems)
                    CollectibleImage(imageName: "lataNaranja", position: CGPoint(x: 810, y: 650), score: $score, collectedItems: $collectedItems)
                    CollectibleImage(imageName: "lataNaranja", position: CGPoint(x: 960, y: 620), score: $score, collectedItems: $collectedItems)
                    CollectibleImage(imageName: "botella", position: CGPoint(x: 890, y: 590), score: $score, collectedItems: $collectedItems)
                    CollectibleImage(imageName: "vidrio", position: CGPoint(x: 970, y: 700), score: $score, collectedItems: $collectedItems)
                    CollectibleImage(imageName: "botella", position: CGPoint(x: 680, y: 590), score: $score, collectedItems: $collectedItems)
                    CollectibleImage(imageName: "lataNaranja", position: CGPoint(x: 1060, y: 650), score: $score, collectedItems: $collectedItems)
                    CollectibleImage(imageName: "lataNaranja", position: CGPoint(x: 820, y: 700), score: $score, collectedItems: $collectedItems)
                    CollectibleImage(imageName: "bolsaPlastico", position: CGPoint(x: 1100, y: 700), score: $score, collectedItems: $collectedItems)
                    CollectibleImage(imageName: "termo", position: CGPoint(x: 990, y: 650), score: $score, collectedItems: $collectedItems)
                    CollectibleImage(imageName: "termo", position: CGPoint(x: 750, y: 640), score: $score, collectedItems: $collectedItems)
                    CollectibleImage(imageName: "vidrio", position: CGPoint(x: 750, y: 580), score: $score, collectedItems: $collectedItems)
                    CollectibleImage(imageName: "peine", position: CGPoint(x: 1030, y: 580), score: $score, collectedItems: $collectedItems)
                    CollectibleImage(imageName: "peine", position: CGPoint(x: 810, y: 580), score: $score, collectedItems: $collectedItems)
                }
                
                   VStack {
                                       HStack {
                                           Spacer()
                                           ZStack {
                                               if showSemilla {
                                                   Circle()
                                                       .stroke(lineWidth: 10)
                                                       .foregroundColor(Color.gray.opacity(0.3))
                                                       .frame(width: 120, height: 120)

                                                   Circle()
                                                       .trim(from: 0, to: CGFloat(min(Double(score) / Double(maxScore), 1.0)))
                                                       .stroke(
                                                           AngularGradient(gradient: Gradient(colors: [.green, .blue]), center: .center),
                                                           style: StrokeStyle(lineWidth: 10, lineCap: .round)
                                                       )
                                                       .rotationEffect(.degrees(-90))
                                                       .frame(width: 120, height: 120)
                                                       .animation(.easeInOut, value: score)
                                               }

                                               if showSemilla {
                                                   Image("semilla")
                                                       .resizable()
                                                       .scaledToFit()
                                                       .frame(width: 80, height: 80)
                                                       .transition(.opacity)
                                                       .animation(.easeInOut, value: showSemilla)
                                               }
                                           }
                                           .padding(.trailing, 50)
                                       }
                                       Spacer()
                                   }
                                   .onAppear {
                                       audioManager.playBackgroundSound(named: "musicaPlaya")
                                       startImageAnimation()
                                   }
                                   .onDisappear {
                                       audioManager.stopBackgroundSound()
                                       stopImageAnimation()
                                   }
                                   .onChange(of: score) { newScore in
                                       if newScore >= maxScore {
                                           missionText = "Congratulations! You have cleaned the beach, now walk towards the green zone."
                                           showCongratulations = true
                                           showSemilla = false
                                       }
                                   }
                               }
                           }
                       }
                   
                    

    
    private func startImageAnimation() {
        timer = Timer.scheduledTimer(withTimeInterval: 4, repeats: true) { _ in
            DispatchQueue.main.async {
                previousImageIndex = currentImageIndex
                currentImageIndex = (currentImageIndex + 1) % imageNames.count
                isTransitioning = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    isTransitioning = false
                }
            }
        }
    }
    
    private func stopImageAnimation() {
        timer?.invalidate()
        timer = nil
    }
    
    
    
    
    struct CollectibleImage: View {
        let imageName: String
        let position: CGPoint
        @Binding var score: Int
        @Binding var collectedItems: Set<String>
        @State private var showAlert = false
        @State private var alertMessage = ""
        @State private var showSheet = false
          
        
        var body: some View {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 55)
                .position(position)
                .opacity(collectedItems.contains(imageName) ? 0 : 1) // Ocultar si ya fue recolectado
                .onTapGesture {
                    if !collectedItems.contains(imageName) {
                        collectedItems.insert(imageName)
                        score += 10 // Incrementar puntos por recolectar el objeto
                        
                        // Configurar el mensaje dependiendo del tipo de basura
                        switch imageName {
                        case "bolsaPlastico":
                            alertMessage = "Plastic bags take years to decompose and can harm marine life."
                        case "botella":
                            alertMessage = "Plastic bottles pollute the oceans and can kill marine animals."
                        case "vidrio":
                            alertMessage = "Glass takes thousands of years to decompose. Recycle it to reduce environmental impact."
                        case "peine":
                            alertMessage = "Items like plastic combs can end up in landfills and pollute nature."
                        case "telefono":
                            alertMessage = "Discarded phones contain toxic materials that can pollute the soil."
                        case "termo":
                            alertMessage = "Plastic thermoses, if not recycled, affect wildlife and ecosystems."
                        case "lataGris":
                            alertMessage = "Metal cans should be properly recycled to prevent soil and water contamination."
                        case "lataNaranja":
                            alertMessage = "Aluminum cans can take centuries to decompose. Recycle them!"
                        default:
                            alertMessage = "Picking up trash helps protect the environment and prevent pollution."
                        }
                        
                        showSheet = true // Mostrar la hoja con el mensaje y la imagen
                    }
                }
                .sheet(isPresented: $showSheet) {
                    VStack {
                        // Título en negrita para destacar la información
                        Text("You have collected an item!")
                            .font(.title2)
                            .frame(width: 300,height: 100)
                            .fontWeight(.bold)
                            .padding(.top, 20)
                        
                        // Mensaje de la alerta
                        Text(alertMessage)
                            .font(.body)
                            .frame(width: 400, height: 100)
                            .padding()
                            .multilineTextAlignment(.center)
                        
                        // Imagen asociada al tipo de basura
                        Image(imageName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120, height: 120) // Tamaño mejorado de la imagen
                            .padding()
                        
                        // Botón atractivo con efectos visuales
                        Button("Aceptar") {
                            showSheet = false
                        }
                        .font(.title2)
                        .padding()
                        .frame(width: 200, height: 50)
                        .background(LinearGradient(gradient: Gradient(colors: [.green, .blue]), startPoint: .topLeading, endPoint: .bottomTrailing))
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .shadow(radius: 10)
                        .scaleEffect(showSheet ? 1.1 : 1)
                        .animation(.easeInOut(duration: 0.3), value: showSheet)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(20)
                    .shadow(radius: 20)
                    .frame(width: 200, height:400)
                    .transition(.move(edge: .bottom))
                    .animation(.spring(), value: showSheet)
                }
        }
    }
}




struct AnimatedImageView: View {
    @State private var currentPersonajeFrame = 0
    @State private var personajeHorizontalOffset: CGFloat = -400
    @State private var personajeTargetOffset: CGFloat? = nil
    @State private var isPersonajeMoving = false
    @State private var isPersonajeMovingLeft = false
    @State private var showInitialMessage = true
    @State private var canMove = false // Nueva variable para controlar el movimiento
    let personajeImageCount = 19
    let personajeTimer = Timer.publish(every: 0.06, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture { location in
                        if canMove { // Solo permite mover el personaje si canMove es true
                            personajeTargetOffset = location.x - geometry.size.width / 2
                            isPersonajeMovingLeft = (personajeTargetOffset ?? 0) < personajeHorizontalOffset
                            isPersonajeMoving = true
                        }
                    }

                ZStack {
                    // Personaje
                    Group {
                        let personajeImageName = isPersonajeMovingLeft
                        ? "personajeAnimadoIzq_\(currentPersonajeFrame)"
                        : "personajeAnimado_\(currentPersonajeFrame)"
                        
                        if let image = UIImage(named: personajeImageName) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 250, height: 250)
                                .offset(x: personajeHorizontalOffset)
                        }
                    }
                    
                    // Cuadro de diálogo
                    if showInitialMessage {
                        DialogView(text: "Let's get to work, we \nneed to pick up the trash!")
                           
                            .offset(x: personajeHorizontalOffset + (isPersonajeMovingLeft ? -200 : 139), y: -125)
                    }
                }
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                        withAnimation {
                            showInitialMessage = false
                        }
                    }
                    
                    // Espera 8 segundos antes de permitir el movimiento
                    DispatchQueue.main.asyncAfter(deadline: .now() + 8) {
                        canMove = true
                    }
                }
                .onReceive(personajeTimer) { _ in
                    guard let target = personajeTargetOffset else { return }
                    if isPersonajeMoving {
                        currentPersonajeFrame = (currentPersonajeFrame + 1) % personajeImageCount
                        if currentPersonajeFrame == 0 { currentPersonajeFrame = 1 }

                        // Movimiento hacia el objetivo
                        if abs(personajeHorizontalOffset - target) <= 19 {
                            personajeHorizontalOffset = target
                            isPersonajeMoving = false
                            currentPersonajeFrame = 0
                        } else {
                            personajeHorizontalOffset += personajeHorizontalOffset < target ? 19 : -19
                        }
                    }
                }
            }
        }
    }
}


// MARK: - Vista del cuadro de diálogo
struct DialogView: View {
    let text: String

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Fondo del cuadro
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white)
                .frame(width: 180, height: 80)

            // Triángulo que apunta a la izquierda
            Triangle()
                .fill(Color.white)
                .frame(width: 18, height: 20)
                .offset(x: -6, y: 60)

            // Texto
            Text(text)
                .font(.footnote)
                .foregroundColor(.black)
                .padding(10)
                .frame(width: 200, height: 80, alignment: .leading)
        }
    }
}

// MARK: - Vista personalizada para el triángulo con bordes curvados
struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        // Punto inicial (vértice superior derecho)
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        
        // Línea curva hacia el punto izquierdo medio
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.midY),
            control: CGPoint(x: rect.midX, y: rect.minY - 4)
        )
        
        // Línea curva hacia el vértice inferior derecho
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY),
            control: CGPoint(x: rect.minX - 10, y: rect.maxY)
        )
        
        // Línea curva hacia el vértice inicial
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.maxX + 10, y: rect.midY)
        )
        
        path.closeSubpath()
        return path
    }
}

struct ShowTodosLosNiveles: View {
    var body: some View {
        VStack {
            Text("¡Todos los niveles!")
                .font(.largeTitle)
                .padding()
            Spacer()
        }
        .background(Color.blue) // Puedes agregar un color o imagen de fondo
        .edgesIgnoringSafeArea(.all) // Asegura que ocupe toda la pantalla
    }
}

