//
//  HomeView.swift
//  JustCallMeThis
//
//  Created by justcallmelightt on 6/26/26.
//


import SwiftUI

struct HomeView: View {
    @StateObject var store = CardStore()
    @State private var showNewCard = false
    @State private var showCardList = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("JustCallMeThis")
                            .font(.system(size: 13, weight: .semibold, design: .monospaced))
                            .foregroundColor(.secondary)
                        
                        if let card = store.activeCard, !card.name.isEmpty {
                            Text(card.name)
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.primary)
                        } else {
                            Text("No card yet")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.primary)
                        }
                    }
                    
                    Spacer()
                    
                    Button {
                        showCardList = true
                    } label: {
                        ZStack {
                            Circle()
                                .fill(Color(.systemBackground))
                                .frame(width: 40, height: 40)
                                .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
                            
                            Image(systemName: "square.stack.3d.up")
                                .font(.system(size: 15, weight: .regular))
                                .foregroundColor(.primary)
                        }
                    }
                    .overlay(alignment: .topTrailing) {
                        if store.cards.count > 1 {
                            Text("\(store.cards.count)")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.white)
                                .padding(3)
                                .background(Color.primary)
                                .clipShape(Circle())
                                .offset(x: 3, y: -3)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 16)
                
                ScrollView {
                    if let card = store.activeCard {
                        NavigationLink {
                            CardDetailView(store: store, card: card)
                        } label: {
                            CardView(card: card)
                                .padding(.horizontal, 24)
                        }
                        .buttonStyle(.plain)
                        
                        // Active card hint
                        Text("Tap to open · Swipe down to share")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                            .padding(.top, 10)
                        
                        // Mini other cards
                        if store.cards.count > 1 {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("OTHER CARDS")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 24)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(store.cards.filter { $0.id != store.activeCardID }) { c in
                                            Button {
                                                withAnimation(.easeInOut(duration: 0.2)) {
                                                    store.setActive(c)
                                                }
                                            } label: {
                                                CardView(card: c, compact: true)
                                                    .frame(width: 160)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                    .padding(.horizontal, 24)
                                }
                            }
                            .padding(.top, 28)
                        }
                    } else {
                        EmptyStateView {
                            showNewCard = true
                        }
                        .padding(.top, 60)
                    }
                    
                    Spacer(minLength: 100)
                }
                
                // Bottom Bar
                VStack(spacing: 0) {
                    Divider()
                    HStack(spacing: 16) {
                        if let card = store.activeCard {
                            // Quick share
                            QuickShareButton(card: card)
                        }
                        
                        Spacer()
                        
                        // New card
                        Button {
                            showNewCard = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "plus")
                                    .font(.system(size: 13, weight: .semibold))
                                Text("New Card")
                                    .font(.system(size: 14, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 20)
                            .background(Color.primary)
                            .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color(.systemBackground))
                }
            }
            .background(Color(.systemGroupedBackground))
            .sheet(isPresented: $showNewCard) {
                CardEditorView(store: store, card: BusinessCard(), isNew: true)
            }
            .sheet(isPresented: $showCardList) {
                CardListView(store: store)
            }
        }
    }
}

// MARK: - Quick Share Button
struct QuickShareButton: View {
    let card: BusinessCard
    @State private var showShare = false
    @State private var shareItems: [Any] = []
    
    var body: some View {
        Button {
            var items: [Any] = [card.vCardString]
            if let qr = QRGenerator.generate(from: card.vCardString, size: 512) {
                items.append(qr)
            }
            shareItems = items
            showShare = true
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 13, weight: .regular))
                Text("Share")
                    .font(.system(size: 14, weight: .medium))
            }
            .foregroundColor(.primary)
            .padding(.vertical, 12)
            .padding(.horizontal, 18)
            .background(Color(.secondarySystemBackground))
            .clipShape(Capsule())
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: shareItems)
        }
    }
}

// MARK: - Empty State
struct EmptyStateView: View {
    let onCreate: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "rectangle.portrait")
                .font(.system(size: 44, weight: .ultraLight))
                .foregroundColor(.secondary)
            
            VStack(spacing: 4) {
                Text("No card yet")
                    .font(.system(size: 17, weight: .semibold))
                Text("Create your first digital business card.")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: onCreate) {
                Text("Create Card")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 28)
                    .background(Color.primary)
                    .clipShape(Capsule())
            }
            .padding(.top, 4)
        }
        .padding(32)
    }
}

#Preview {
    HomeView()
}
