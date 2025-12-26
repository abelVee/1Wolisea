//
//  SwiftUIView.swift
//  Nivel1
//
//  Created by abel cameras on 18/01/25.
//

import SwiftUI
import AVFoundation



struct Presentacion: View {
    let imageNames = ["playa0", "playa1", "playa2", "playa3", "playa4", "playa5", "playa6", "playa7", "playa8"]
    
    @State private var barcoHorizontalOffset: CGFloat = 0
    @State private var currentImageIndex = 0
    @State private var isReversing = false
    @State private var timer: Timer? = nil
    @State private var barcoOffset: CGFloat = -140
    @State private var barcoVerticalOffset: CGFloat = 0
    @State private var isFloatingUp = true
    @State private var barcoSideOffset: CGFloat = 0
    @State private var isMovingRight = true
    @State private var gaviotasOffset: [CGFloat] = Array(repeating: 0, count: 4)
    @State private var gaviotaGrupoOffset: CGFloat = 0
    @State private var isGaviotasMovingUp = true
    @StateObject private var audioManager = AudioManager()
    @State private var titleOpacity: Double = 0
    @State private var bottomTitleOpacity: Double = 0
    @State private var titleFloatOffset: CGFloat = 0
    @State private var bottomTitleFloatOffset: CGFloat = 0
    
    let titleText1 = "One Act   at a Time"
    let titleText2 = "Caring   for the world"
    
    @State private var navigateToNivel1 = false // Controlar la navegación
    
    var body: some View {
        if navigateToNivel1 {
            Nivel1() // Mostrar Nivel1 si el estado es verdadero
        } else {
            ZStack {
                // Fondo dividido en dos colores
                LinearGradient(
                    gradient: Gradient(colors: [Color("gris"), Color("arena")]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .edgesIgnoringSafeArea(.all)
                
                // Imagen animada con transición suave
                Image(imageNames[currentImageIndex])
                    .resizable()
                    .frame(width: 1169, height: 760)
                    .transition(.opacity)
                    .animation(.easeInOut(duration: 2.9), value: currentImageIndex)
                    .onAppear {
                        startImageAnimation()
                        startFloatingAnimation()
                        startGaviotasAnimation()
                        audioManager.playBackgroundSound(named: "musicaPlaya")
                        withAnimation(.easeInOut(duration: 2.0)) {
                            titleOpacity = 1
                        }
                        withAnimation(.easeInOut(duration: 2.0).delay(2.5)) {
                            bottomTitleOpacity = 1
                        }
                        withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                            titleFloatOffset = -15
                        }
                    }
                    .onDisappear {
                        stopImageAnimation()
                        audioManager.stopBackgroundSound()
                    }
                    .onTapGesture {
                        // Navegar al Nivel1 al hacer clic
                        withAnimation {
                            navigateToNivel1 = true
                        }
                    }
                
                // Animación de flotación de las letras
                VStack {
                    HStack(spacing: 2) {
                        ForEach(0..<titleText1.count, id: \.self) { index in
                            Text(String(titleText1[titleText1.index(titleText1.startIndex, offsetBy: index)]))
                                .font(.system(size: 45, weight: .bold))
                                .foregroundColor(.white)
                                .opacity(titleOpacity)
                                .offset(x: getBreezeOffset(index: index), y: titleFloatOffset)
                                .animation(
                                    Animation.easeInOut(duration: 2)
                                        .repeatForever(autoreverses: true)
                                        .delay(Double(index) * 0.1),
                                    value: titleFloatOffset
                                )
                        }
                    }
                }
                .offset(y: -200)
                .offset(x: -340)
                
                VStack {
                    HStack(spacing: 2) {
                        ForEach(0..<titleText2.count, id: \.self) { index in
                            Text(String(titleText2[titleText2.index(titleText2.startIndex, offsetBy: index)]))
                                .font(.system(size: 45, weight: .bold))
                                .foregroundColor(.white)
                                .opacity(bottomTitleOpacity)
                                .offset(x: getBreezeOffset(index: index), y: titleFloatOffset)
                                .animation(
                                    Animation.easeInOut(duration: 2)
                                        .repeatForever(autoreverses: true)
                                        .delay(Double(index) * 0.1),
                                    value: titleFloatOffset
                                )
                        }
                    }
                }
                .offset(x: -320)
                .offset(y: -130)
                
                // Barco con animación
                ZStack {
                    Image("barcoPlaya")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 180, height: 130)
                        .offset(x: barcoSideOffset, y: barcoOffset)
                        .padding(.leading, 600)
                        .onAppear {
                            startBarcoFloatAnimation()
                        }
                }
            }
        }
    }

    
    private func getBreezeOffset(index: Int) -> CGFloat {
        let breezeAmplitude: CGFloat = 15 // Amplitud del movimiento de la brisa
        let breezeFrequency: CGFloat = 0.5 // Frecuencia del movimiento
        return sin(CGFloat(index) * breezeFrequency) * breezeAmplitude
    }
    
    private func startImageAnimation() {
        timer = Timer.scheduledTimer(withTimeInterval: 2.9, repeats: true) { _ in
            DispatchQueue.main.async {
                updateImageIndex()
            }
        }
    }
    
    private func stopImageAnimation() {
        timer?.invalidate()
        timer = nil
    }
    
    @MainActor
    private func updateImageIndex() {
        if isReversing {
            currentImageIndex -= 1
            if currentImageIndex == 0 {
                isReversing = false
            }
        } else {
            currentImageIndex += 1
            if currentImageIndex == imageNames.count - 1 {
                isReversing = true
            }
        }
    }
    
    private func startFloatingAnimation() {
        withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
            titleFloatOffset = -15 // Flotación hacia arriba
        }
    }
    
    private func startGaviotasAnimation() {
        withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
            gaviotasOffset = gaviotasOffset.map { _ in CGFloat.random(in: -15...15) }
        }
    }
    
    private func startBarcoFloatAnimation() {
        // Movimiento vertical con un ligero componente aleatorio
        withAnimation(
            Animation.easeInOut(duration: Double.random(in: 3.5...4.5))
                .repeatForever(autoreverses: true)
        ) {
            barcoOffset = -120 + CGFloat.random(in: -10...10)
        }

        // Movimiento lateral sincronizado
        withAnimation(
            Animation.easeInOut(duration: Double.random(in: 5.5...6.5))
                .repeatForever(autoreverses: true)
        ) {
            barcoSideOffset = CGFloat.random(in: -20...20)
        }
    }
    
}
