//
//  SwiftUIView.swift
//  Nivel1
//
//  Created by abel cameras on 19/01/25.
//

import SwiftUI

struct MiniJuegoFoca: View {
    @Binding var isBagRemoved: Bool // Estado compartido para indicar si la bolsa fue retirada
        @State private var barPosition: CGFloat = -150
        @State private var isMovingRight = true
        @State private var timer: Timer?
        @State private var currentSpeed: Double = 0.01
        @State private var zoneWidth: CGFloat = 60
        @State private var successfulAttempts: Int = 0
        @State private var showAlert = false
        @State private var sealImage = "foca0"
        @State private var animationFrame = 0

        private let barWidth: CGFloat = 320
        private let zoneStart: CGFloat = 0
        private let sealFrames = ["foca0", "foca1", "foca1"]

        var body: some View {
            ZStack {
                Image("fondo2")
                    .resizable()
                    .frame(width: 580, height: 720)

                VStack {
                    Text("Press at the right moment to pull the bag!")
                        .font(.headline)
                        .padding(.top, 170)

                    Text("Required hits: \(successfulAttempts)/3")
                        .font(.title)
                        .padding(.top, 50)
                        .foregroundColor(.red)

                    ZStack {
                        Rectangle()
                            .fill(Color.white)
                            .frame(width: barWidth, height: 40)
                            .cornerRadius(10)

                        Rectangle()
                            .fill(Color.green)
                            .frame(width: zoneWidth, height: 40)
                            .cornerRadius(10)
                            .offset(x: zoneStart)

                        Rectangle()
                            .fill(Color.red)
                            .frame(width: 10, height: 40)
                            .offset(x: barPosition)
                    }
                    .padding(.top, 20)

                    Image(sealImage)
                        .resizable()
                        .scaledToFit()
                        .padding(.top, 30)
                        .frame(width: 300)
                        .onAppear {
                            animateSeal()
                        }

                    Spacer()

                    Button(action: pullBag) {
                        Text("Help")

                            .font(.title)
                            .padding()
                            .background(Color.mint)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    .padding(.bottom, 130)
                }
            }
            .onAppear {
                startBarMovement()
            }
            .onDisappear {
                timer?.invalidate()
            }
            .alert(isPresented: $showAlert) {
                Alert(
                    title:  Text("Congratulations!"),
                    message: Text("You have successfully removed the bag from the seal!"),
                    dismissButton: .default(Text("Great!")) {
                        isBagRemoved = true // Actualiza el estado compartido
                    }
                )
            }
        }

        private func startBarMovement() {
            timer = Timer.scheduledTimer(withTimeInterval: currentSpeed, repeats: true) { _ in
                DispatchQueue.main.async {
                    if isMovingRight {
                        barPosition += 2
                        if barPosition > barWidth / 2 {
                            isMovingRight = false
                        }
                    } else {
                        barPosition -= 2
                        if barPosition < -barWidth / 2 {
                            isMovingRight = true
                        }
                    }
                }
            }
        }

    private func pullBag() {
        let currentPos = barPosition
        let zoneMin = zoneStart - zoneWidth / 2
        let zoneMax = zoneStart + zoneWidth / 2

        if currentPos >= zoneMin && currentPos <= zoneMax {
            successfulAttempts += 1
            adjustSpeedAndDifficulty()

            if successfulAttempts == 3 {
                timer?.invalidate()
                sealImage = "focaSinBolsa" // Cambia la imagen a la foca sin bolsa
                isBagRemoved = true       // Actualiza el estado compartido
                showAlert = true          // Muestra el mensaje de victoria
            }
        }
    }


        private func adjustSpeedAndDifficulty() {
            switch successfulAttempts {
            case 1:
                currentSpeed = 0.005
            case 2:
                currentSpeed = 0.005
                zoneWidth = max(zoneWidth - 20, 40)
            default:
                break
            }
            resetGame()
        }

        private func resetGame() {
            timer?.invalidate()
            barPosition = -150
            isMovingRight = true
            startBarMovement()
        }

        private func animateSeal() {
            Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { _ in
                DispatchQueue.main.async {
                    if sealImage != "focaSinBolsa" {
                        animationFrame = (animationFrame + 1) % sealFrames.count
                        sealImage = sealFrames[animationFrame]
                    }
                }
            }
        }
    }

