//
//  ContentView.swift
//  DontLetMeFallApp
//
//  Created by Trey Jennings on 9/4/25.
//

import SwiftUI

struct ContentView: View {
    // Game state
    @State private var tapCount = 0
    @State private var offsetY: CGFloat = 0
    @State private var isGameOver = false
    @State private var isRunning = false
    
    // Tuning
    private let spriteSize: CGFloat = 150
    private let gravityPerTick: CGFloat = 5        // rise speed
    private let pushUpAmount: CGFloat = 40         // button boost
    private let tick: TimeInterval = 0.05          // timer interval
    private let fadeHalfWidth: CGFloat = 120       // transition zone around center
    
    // Timer “game loop”
    @State private var timer = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geo in
            // --- Blend factor based on position ---
            let linear = ((-offsetY) + fadeHalfWidth) / (2 * fadeHalfWidth)
            let clamped = min(1, max(0, linear))
            let blend = clamped * clamped * (3 - 2 * clamped) // smoothstep
            
            ZStack {
                // --- Backgrounds ---
                skyBackground
                    .opacity(blend)
                    .ignoresSafeArea()
                spaceBackground
                    .opacity(1-blend)
                    .ignoresSafeArea()
                
                VStack(spacing: 32) {
                    ZStack {
                        Image(systemName: "figure.fall")
                            .resizable()
                            .frame(width: spriteSize, height: spriteSize)
                            .foregroundStyle(.purple)
                            .offset(y: offsetY)
                            .animation(.easeInOut(duration: 0.1), value: offsetY)
                            .rotationEffect(.degrees(180), anchor: .bottom)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    // Score + awards
                    VStack(spacing: 8) {
                        Text("Gravity Taps: \(tapCount)")
                            .font(.title).bold()
                            .foregroundColor(.white)
                        if tapCount >= 75 {
                            Text("You might as well let me go at this point")
                                .foregroundColor(.red)
                                .bold()
                        } else if tapCount >= 50 {
                            Text("Look, I know it's a alot but... help!")
                                .foregroundColor(.red)
                                .bold()
                        } else if tapCount >= 25 {
                            Text("Keep going, I'm gonna die!")
                                .foregroundColor(.red)
                                .bold()
                        } else if tapCount >= 10 {
                            Text("I'm not stopping!")
                                .foregroundColor(.red)
                                .bold()
                        } else if tapCount >= 1 {
                            Text("Help meeee!")
                                .foregroundColor(.red)
                                .bold()
                        }
                        if isGameOver {
                            Text("💀 They went into space...")
                                .foregroundColor(.red)
                                .fontWeight(.semibold)
                        }
                    }

                    // Button toggles between push + restart
                    Button(isGameOver ? "Try Again" : "Tap to pull down!") {
                        if isGameOver {
                            startGame(geo: geo)
                        } else {
                            tapCount += 1
                            withAnimation(.easeOut(duration: 0.15)) {
                                offsetY -= pushUpAmount
                            }
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.bottom, 24)
                }
            }
            .onAppear {
                startGame(geo: geo)
            }
            .onReceive(timer) { _ in
                guard isRunning else { return }
                withAnimation(.linear(duration: tick)) {
                    offsetY += gravityPerTick
                }
                let bottomThreshold = geo.size.height / 2 + (spriteSize / 2)
                if offsetY > bottomThreshold {
                    endGame()
                }
            }
        }
    }

    // MARK: - Backgrounds
    private var skyBackground: some View {
        Image("skyBackground")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }

    private var spaceBackground: some View {
        Image("spaceBackground")
            .resizable()
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }

    // MARK: - Game control
    private func startGame(geo: GeometryProxy) {
        // Spawn near top: just inside the visible area
        let topStart = -(geo.size.height / 2) + (spriteSize / 2) + 12
        tapCount = 0
        offsetY = topStart
        isGameOver = false
        isRunning = true
    }

    private func endGame() {
        isRunning = false
        isGameOver = true
    }
}

#Preview {
    ContentView()
}
