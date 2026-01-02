//
//  YearThemeEditorView.swift
//  YearTracker
//
//  Created by Sharath Chenna on 02/01/26.
//

import SwiftUI

struct YearThemeEditorView: View {
    @ObservedObject var store: GoalStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var theme: String = ""
    @FocusState private var isFocused: Bool
    
    // Suggested themes for inspiration
    private let suggestions = [
        "Growth", "Balance", "Focus", "Joy", "Freedom",
        "Courage", "Peace", "Adventure", "Simplicity", "Impact",
        "Health", "Abundance", "Creativity", "Connection", "Discipline"
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black
                    .ignoresSafeArea()
                
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 12) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 36, weight: .ultraLight))
                            .foregroundColor(.white.opacity(0.6))
                        
                        Text("Choose Your Word")
                            .font(.system(size: 24, weight: .light))
                            .foregroundColor(.white.opacity(0.9))
                        
                        Text("One word to guide your entire year.\nLet it inspire every decision you make.")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.white.opacity(0.4))
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                    }
                    .padding(.top, 20)
                    
                    // Theme input
                    VStack(spacing: 8) {
                        TextField("", text: $theme)
                            .font(.system(size: 32, weight: .light, design: .serif))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .focused($isFocused)
                            .textInputAutocapitalization(.words)
                        
                        Rectangle()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 200, height: 1)
                        
                        Text("Your 2026 Theme")
                            .font(.system(size: 10, weight: .medium, design: .monospaced))
                            .tracking(2)
                            .foregroundColor(.white.opacity(0.4))
                    }
                    .padding(.vertical, 20)
                    
                    // Suggestions
                    VStack(spacing: 16) {
                        Text("NEED INSPIRATION?")
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .tracking(2)
                            .foregroundColor(.white.opacity(0.4))
                        
                        FlowLayout(spacing: 10) {
                            ForEach(suggestions, id: \.self) { suggestion in
                                SuggestionChip(text: suggestion, isSelected: theme.lowercased() == suggestion.lowercased()) {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        theme = suggestion
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    Spacer()
                    
                    // Save button
                    Button(action: saveTheme) {
                        Text("SET AS MY THEME")
                            .font(.system(size: 13, weight: .semibold, design: .monospaced))
                            .tracking(2)
                            .foregroundColor(.black)
                            .padding(.horizontal, 40)
                            .padding(.vertical, 18)
                            .background(
                                Capsule()
                                    .fill(theme.isEmpty ? Color.white.opacity(0.3) : Color.white.opacity(0.95))
                            )
                    }
                    .disabled(theme.isEmpty)
                    .padding(.bottom, 40)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
            }
            .onAppear {
                theme = store.yearTheme
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    isFocused = true
                }
            }
        }
    }
    
    private func saveTheme() {
        store.setYearTheme(theme.trimmingCharacters(in: .whitespaces))
        dismiss()
    }
}

// MARK: - Suggestion Chip
struct SuggestionChip: View {
    let text: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(isSelected ? .black : .white.opacity(0.7))
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.white.opacity(0.9) : Color.white.opacity(0.08))
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Flow Layout (for wrapping chips)
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.width ?? 0, subviews: subviews, spacing: spacing)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x,
                                      y: bounds.minY + result.positions[index].y),
                         proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if currentX + size.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }
                
                positions.append(CGPoint(x: currentX, y: currentY))
                lineHeight = max(lineHeight, size.height)
                currentX += size.width + spacing
                
                self.size.width = max(self.size.width, currentX)
            }
            
            self.size.height = currentY + lineHeight
        }
    }
}

#Preview {
    YearThemeEditorView(store: GoalStore())
}
