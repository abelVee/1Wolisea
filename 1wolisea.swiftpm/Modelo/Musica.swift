//
//  File.swift
//  Nivel1
//
//  Created by abel cameras on 18/01/25.
//

import Foundation
import AVFoundation
import UIKit

class AudioManager: ObservableObject {
    private var audioPlayer: AVAudioPlayer?

    func playBackgroundSound(named assetName: String) {
        guard let soundData = NSDataAsset(name: assetName) else {
            print("No se encontró el Data Asset llamado \(assetName).")
            return
        }

        do {
            audioPlayer = try AVAudioPlayer(data: soundData.data)
            audioPlayer?.numberOfLoops = -1 // Repetir infinito
            audioPlayer?.play()
        } catch {
            print("Error al reproducir el audio desde Data Asset: \(error.localizedDescription)")
       
        }
    }

    func stopBackgroundSound() {
        audioPlayer?.stop()
        audioPlayer = nil
    }
}
