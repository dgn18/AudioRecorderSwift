//
//  WaveformView.swift
//  SwiftChallenge
//

import SwiftUI

/// Real-time waveform visualization using SwiftUI Canvas.
/// Renders vertical bars whose height corresponds to audio amplitude samples.
struct WaveformView: View {
    
    let samples: [Float]
    var barColor: Color = Color.App.waveformBlue
    var fillColor: Color = Color.App.waveformFill
    var barWidth: CGFloat = 3
    var spacing: CGFloat = 2
    var cornerRadius: CGFloat = 1.5
    
    var body: some View {
        Canvas { context, size in
            let totalBarWidth = barWidth + spacing
            let maxBars = Int(size.width / totalBarWidth)
            let displaySamples = paddedSamples(maxBars: maxBars)
            let midY = size.height / 2
            
            for (index, sample) in displaySamples.enumerated() {
                let amplitude = CGFloat(sample)
                let barHeight = max(4, amplitude * size.height * 0.9)
                let x = CGFloat(index) * totalBarWidth
                let y = midY - barHeight / 2
                
                let rect = CGRect(x: x, y: y, width: barWidth, height: barHeight)
                let path = Path(roundedRect: rect, cornerRadius: cornerRadius)
                
                // Fill with gradient
                context.fill(path, with: .color(fillColor))
                // Stroke outline
                context.stroke(path, with: .color(barColor), lineWidth: 0.5)
            }
        }
        .animation(.linear(duration: 0.05), value: samples.count)
    }
    
    /// Pads or trims the samples array to fit the available width.
    private func paddedSamples(maxBars: Int) -> [Float] {
        if samples.count >= maxBars {
            return Array(samples.suffix(maxBars))
        }
        // Pad with zeros on the left for initial fill
        let padding = Array(repeating: Float(0.05), count: maxBars - samples.count)
        return padding + samples
    }
}

// MARK: - Playback Progress Waveform

/// A static waveform with a progress overlay for playback visualization.
struct PlaybackWaveformView: View {
    
    let progress: Double
    var barColor: Color = Color.App.waveformBlue.opacity(0.3)
    var activeBarColor: Color = Color.App.waveformBlue
    var barWidth: CGFloat = 2.5
    var spacing: CGFloat = 1.5
    
    /// Pre-generated static waveform pattern.
    private let staticSamples: [Float]
    
    init(progress: Double, sampleCount: Int = 80,
         barColor: Color = Color.App.waveformBlue.opacity(0.3),
         activeBarColor: Color = Color.App.waveformBlue) {
        self.progress = progress
        self.barColor = barColor
        self.activeBarColor = activeBarColor
        
        // Generate a repeatable pseudo-random waveform
        var samples: [Float] = []
        for i in 0..<sampleCount {
            let base = sin(Float(i) * 0.3) * 0.3 + 0.4
            let variation = sin(Float(i) * 0.7 + 2.0) * 0.2
            samples.append(max(0.1, min(1.0, base + variation)))
        }
        self.staticSamples = samples
    }
    
    var body: some View {
        Canvas { context, size in
            let totalBarWidth = barWidth + spacing
            let barCount = min(staticSamples.count, Int(size.width / totalBarWidth))
            let activeCount = Int(Double(barCount) * progress)
            let midY = size.height / 2
            
            for index in 0..<barCount {
                let sample = staticSamples[index % staticSamples.count]
                let barHeight = max(3, CGFloat(sample) * size.height * 0.85)
                let x = CGFloat(index) * totalBarWidth
                let y = midY - barHeight / 2
                
                let rect = CGRect(x: x, y: y, width: barWidth, height: barHeight)
                let path = Path(roundedRect: rect, cornerRadius: 1.5)
                
                let color = index < activeCount ? activeBarColor : barColor
                context.fill(path, with: .color(color))
            }
        }
    }
}

// MARK: - Smooth Liquid Waveform

/// A continuous filled waveform that looks like a liquid wave.
struct SmoothWaveformView: View {
    let samples: [Float]
    var color: Color = Color.App.waveformBlue.opacity(0.6)
    
    var body: some View {
        Canvas { context, size in
            var path = Path()
            path.move(to: CGPoint(x: 0, y: size.height))
            
            let maxPoints = 50
            let displaySamples: [Float]
            if samples.count >= maxPoints {
                displaySamples = Array(samples.suffix(maxPoints))
            } else {
                let padding = Array(repeating: Float(0.05), count: maxPoints - samples.count)
                displaySamples = padding + samples
            }
            
            let stepX = size.width / CGFloat(maxPoints - 1)
            
            for (index, sample) in displaySamples.enumerated() {
                let x = CGFloat(index) * stepX
                
                // Add a gentle sine wave effect combined with the amplitude
                let phase = Double(samples.count) * 0.2
                let sineWave = Float(sin(Double(index) * 0.4 - phase) * 0.1)
                
                let combinedAmplitude = max(0.05, min(1.0, sample + sineWave))
                
                // Height of the wave
                let y = size.height - (CGFloat(combinedAmplitude) * size.height * 0.8)
                
                if index == 0 {
                    path.addLine(to: CGPoint(x: x, y: y))
                } else {
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }
            
            path.addLine(to: CGPoint(x: size.width, y: size.height))
            path.closeSubpath()
            
            context.fill(path, with: .color(color))
        }
        .animation(.linear(duration: 0.05), value: samples.count)
    }
}
