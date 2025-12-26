//
//  SwiftUIView.swift
//  Nivel1
//
//  Created by abel cameras on 16/01/25.
//


import SwiftUI
struct Principal: View {
    @State private var selectedLevel: Int? = nil // Para controlar el nivel seleccionado
    
    var body: some View {
        ZStack {
            // Imagen de fondo
            Image("EscenarioPrincipal")
                .resizable()
                .frame(width: 1134, height: 745)
                .ignoresSafeArea() // Cubre toda la pantalla
            
            // Botones colocados en posiciones específicas
            Group {
                // Botón del Nivel 1
                Button(action: {
                    withAnimation {
                        selectedLevel = 1
                    }
                }) {
                    Image("nivel1")
                        .resizable()
                        .frame(width: 310, height: 205)
                        .cornerRadius(15)
                }
                .position(x: 186, y: 430) // Mantiene posición específica
                
                // Botón del Nivel 2
                Button(action: {
                    withAnimation {
                        selectedLevel = 2
                    }
                }) {
                    Image("nivel2")
                        .resizable()
                        .frame(width: 312, height: 170)
                        .cornerRadius(15)
                }
                .position(x: 961, y: 320) // Mantiene posición específica
             
                // Botón del Nivel 3
                Button(action: {
                    withAnimation {
                        selectedLevel = 3
                    }
                }) {
                    Image("nivel3")
                        .resizable()
                        .frame(width: 309, height: 190)
                        .cornerRadius(15)
                }
                .position(x: 572, y: 510) // Mantiene posición específica
                
                // Botón del Nivel 4
                Button(action: {
                    withAnimation {
                        selectedLevel = 4
                    }
                }) {
                    Image("nivel4")
                        .resizable()
                        .frame(width: 300, height: 190)
                        .frame(width: 312, height: 170)
                        .cornerRadius(15)
                    
                }
                .position(x: 573, y: 210) // Mantiene posición específica
            }
            //.position(x: 961, y: 320)
            // Mostrar la vista correspondiente según el nivel seleccionado
            if let level = selectedLevel {
                Group {
                    if level == 1 {
                        Nivel1()
                          
                            .transition(.move(edge: .bottom))
                            
                    }
                        
                    else if level == 2 {
                        Nivel2()
                            .transition(.move(edge: .bottom))
                    } else if level == 3 {
                        Nivel3()
                            .transition(.move(edge: .bottom))
                    } else if level == 4 {
                        Vivero()
                    }
                }
             
            }
        }
    }
}
