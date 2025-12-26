//
//  SwiftUIView.swift
//  Nivel1
//
//  Created by abel cameras on 19/01/25.
//

import SwiftUI

struct MiniJuegoTortuga: View {
    @Binding var misionCompletada: Bool // Mantener como está

        @State private var barraNegraPosicion1: CGFloat = -180
        @State private var barraNegraPosicion2: CGFloat = -100
        @State private var barraNegraPosicion3: CGFloat = 60

        @State private var moverHaciaArriba1 = true
        @State private var moverHaciaArriba2 = true
        @State private var moverHaciaArriba3 = true

        @State private var mensaje = ""
        @State private var timer1: Timer?
        @State private var timer2: Timer?
        @State private var timer3: Timer?

        @State private var todasLasBarrasDetenidas = false
        @State private var mostrarAlerta = false

        private let intervaloMovimiento: CGFloat = 2

        var body: some View {
            ZStack {
                Image("fondo2")
                    .resizable()
                  
                    .frame(width: 720, height: 650)

                VStack {
                    Text("Let's save the turtle! \n Try to stop the bars in the correct zone.")
                        .font(.custom("Impact", size: 25))
                        .foregroundColor(.brown)
                        .padding(.top, 120)
                        .multilineTextAlignment(.center)

                    HStack(spacing: 100) {
                        barraConZonas(posicion: $barraNegraPosicion1, moverHaciaArriba: $moverHaciaArriba1, timer: $timer1)
                        barraConZonas(posicion: $barraNegraPosicion2, moverHaciaArriba: $moverHaciaArriba2, timer: $timer2)
                        barraConZonas(posicion: $barraNegraPosicion3, moverHaciaArriba: $moverHaciaArriba3, timer: $timer3)
                    }
                    
                    HStack(spacing: 20) {
                                       Button(action: {
                                           verificarZona(barra: 1, color: .red)
                                       }) {
                                           Text("Red Zone")
                                               .padding()
                                               .background(Color.red)
                                               .foregroundColor(.white)
                                               .cornerRadius(15)
                                               .font(.headline)
                                       }

                                       Button(action: {
                                           verificarZona(barra: 2, color: .green)
                                       }) {
                                           Text("Green Zone")
                                               .padding()
                                               .background(Color.green)
                                               .foregroundColor(.white)
                                               .cornerRadius(15)
                                               .font(.headline)
                                       }

                                       Button(action: {
                                           verificarZona(barra: 3, color: .yellow)
                                       }) {
                                           Text("Yellow Zone")
                                               .padding()
                                               .background(Color.yellow)
                                               .foregroundColor(.black)
                                               .cornerRadius(15)
                                               .font(.headline)
                                       }
                                   }

                    Text(mensaje)
                        .font(.custom("Impact", size: 22))
                        .foregroundColor(.blue)
                        .padding(.top, 20)

                    Image(todasLasBarrasDetenidas ? "TortugaSinBolsa" : "tortuga5")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200)
                       
                }
                .padding(.bottom, 90)
                .onAppear {
                    iniciarAnimacion()
                }
            }
            .onChange(of: todasLasBarrasDetenidas) { _ in
                if todasLasBarrasDetenidas {
                    misionCompletada = true
                }
            }
        }

    func barraConZonas(posicion: Binding<CGFloat>, moverHaciaArriba: Binding<Bool>, timer: Binding<Timer?>) -> some View {
        ZStack {
            Rectangle()
                .fill(Color.blue)
                .frame(width: 40, height: 400)

            VStack(spacing: 0) {
                Rectangle().fill(Color.red).frame(height: 80)
                Rectangle().fill(Color.orange).frame(height: 80)
                Rectangle().fill(Color.yellow).frame(height: 80)
                Rectangle().fill(Color.green).frame(height: 80)
                Rectangle().fill(Color.white).frame(height: 80)
            }
            .frame(width: 30, height: 400)

            Rectangle()
                .fill(Color.black)
                .frame(width: 30, height: 10)
                .offset(y: posicion.wrappedValue)
        }
    }

    private func iniciarAnimacion() {
        timer1 = crearTimer(posicion: $barraNegraPosicion1, moverHaciaArriba: $moverHaciaArriba1)
        timer2 = crearTimer(posicion: $barraNegraPosicion2, moverHaciaArriba: $moverHaciaArriba2)
        timer3 = crearTimer(posicion: $barraNegraPosicion3, moverHaciaArriba: $moverHaciaArriba3)
    }

    private func crearTimer(posicion: Binding<CGFloat>, moverHaciaArriba: Binding<Bool>) -> Timer {
        Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { _ in
            DispatchQueue.main.async {
                if moverHaciaArriba.wrappedValue {
                    posicion.wrappedValue -= intervaloMovimiento
                    if posicion.wrappedValue <= -180 {
                        moverHaciaArriba.wrappedValue = false
                    }
                } else {
                    posicion.wrappedValue += intervaloMovimiento
                    if posicion.wrappedValue >= 180 {
                        moverHaciaArriba.wrappedValue = true
                    }
                }
            }
        }
    }

    private func verificarZona(barra: Int, color: Color) {
        let zonas: [Color: (CGFloat, CGFloat)] = [
            .red: (-180, -100),
            .yellow: (-20, 60),
            .green: (60, 140),
            .white: (140, 180)
        ]

        guard let rango = zonas[color] else { return }

        var enZona = false

        switch barra {
        case 1:
            enZona = barraNegraPosicion1 >= rango.0 && barraNegraPosicion1 < rango.1
            if enZona {
                detenerTimer(&timer1, &moverHaciaArriba1)
            }
        case 2:
            enZona = barraNegraPosicion2 >= rango.0 && barraNegraPosicion2 < rango.1
            if enZona {
                detenerTimer(&timer2, &moverHaciaArriba2)
            }
        case 3:
            enZona = barraNegraPosicion3 >= rango.0 && barraNegraPosicion3 < rango.1
            if enZona {
                detenerTimer(&timer3, &moverHaciaArriba3)
            }
        default:
            break
        }

        if enZona {
            mensaje = "Bar \(barra) stopped in the \(color)zone!"
        } else {
            mensaje = "Bar \(barra) is not in the \(color)zone."
        }

        if barraNegraPosicion1 >= -180 && barraNegraPosicion1 < -100 &&
            barraNegraPosicion2 >= 60 && barraNegraPosicion2 < 140 &&
            barraNegraPosicion3 >= -20 && barraNegraPosicion3 < 60 {
            todasLasBarrasDetenidas = true
        } else {
            todasLasBarrasDetenidas = false
        }
    }

    private func detenerTimer(_ timer: inout Timer?, _ moverHaciaArriba: inout Bool) {
        timer?.invalidate()
        timer = nil
        moverHaciaArriba = false
    }
}

