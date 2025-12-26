import SwiftUI

struct Vivero: View {
    @State private var navigateToPrincipal = false // Estado para controlar la navegación

    var body: some View {
        ZStack {
            // Imagen de fondo con desenfoque aplicado a todo
            Image("MuseoVivero")
                .resizable()
                .frame(width: 1136, height: 750)
            
            // Botón de regresar en la esquina superior izquierda
            VStack {
                HStack {
                    Button(action: {
                        // Acción para navegar a Principal()
                        withAnimation {
                            navigateToPrincipal = true
                        }
                    }) {
                        Image(systemName: "arrow.left.circle.fill") // Icono de flecha
                            .font(.system(size: 40)) // Tamaño del ícono
                            .foregroundColor(.white) // Color del ícono
                            .padding()
                            .background(Color.black.opacity(0.6)) // Fondo semitransparente
                            .cornerRadius(20) // Bordes redondeados
                    }
                    .padding(.leading, 20) // Espaciado desde el borde izquierdo
                    .padding(.top, 20) // Espaciado desde el borde superior
                    Spacer() // Empuja el botón a la esquina
                }
                Spacer() // Empuja el contenido hacia arriba
            }
            
            // Texto con la frase
            Text("The collected seeds are a hope for life.")
            
                .font(.system(size: 30, weight: .bold, design: .rounded)) // Fuente grande y redondeada
                .foregroundColor(.white) // Color del texto
                .multilineTextAlignment(.center) // Alineación centrada
                .padding() // Espaciado interno
                .background(Color.black.opacity(0.6)) // Fondo semitransparente
                .cornerRadius(15) // Bordes redondeados
                .padding(.top, -300) // Posición vertical (ajusta según sea necesario)
        }
        .overlay(
            // Navegación a Principal() con transición
            Group {
                if navigateToPrincipal {
                    Principal()
                        .transition(.move(edge: .bottom)) // Transición desde el borde inferior
                        .animation(.easeInOut(duration: 0.5), value: navigateToPrincipal) // Animación suave
                }
            }
        )
    }
}

#Preview {
    Vivero()
}
