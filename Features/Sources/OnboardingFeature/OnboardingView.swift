import ComposableArchitecture
import SharedResources
import SwiftUI

public struct OnboardingView: View {
    let store: StoreOf<OnboardingStore>

    public init(store: StoreOf<OnboardingStore>) {
        self.store = store
    }

    public var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            VStack(spacing: 0) {
                pageContent
                    .id(store.currentPage)
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        )
                    )

                Spacer()

                OnboardingFooter(
                    currentPage: store.currentPage,
                    totalPages: OnboardingStore.State.totalPages,
                    buttonTitle: store.currentPage == OnboardingStore.State.totalPages - 1
                        ? "Start creating  →" : "Continue  →",
                    onPageTap: { page in
                        store.send(.pageSelected(page), animation: .spring(response: 0.38, dampingFraction: 0.88))
                    },
                    onPrimaryTap: {
                        store.send(.getStartedTapped, animation: .spring(response: 0.38, dampingFraction: 0.88))
                    }
                )
                .padding(.horizontal, 24)
            }
        }
        .animation(.spring(response: 0.38, dampingFraction: 0.88), value: store.currentPage)
        .onAppear { store.send(.onAppear) }
    }

    @ViewBuilder
    private var pageContent: some View {
        switch store.currentPage {
        case 1:
            OnboardingPage(
                imageName: "onboardingHero2",
                title: headlineJustAsk,
                subtitle: "Type, upload — get instant results."
            )
        case 2:
            OnboardingPage(
                imageName: "onboardingHero3",
                title: headlineTools,
                subtitle: "Writing, social, coding, and more."
            )
        case 3:
            OnboardingPage(
                imageName: "onboardingHero4",
                title: headlineSanctuary,
                subtitle: "A quiet space to think, imagine, and create."
            )
        default:
            OnboardingPage(
                imageName: "onboardingHero1",
                title: headlineOneAI,
                subtitle: "Write, create, study, and design."
            )
        }
    }

    // MARK: - Headlines with italic accent
    // Use Text concatenation instead of AttributedString: SwiftUI resolves
    // `.font(Font.custom(...))` reliably per-run only via the `+` operator.

    private var headlineOneAI: Text {
        Text("One AI.\nAnything you ").font(AppFont.serif(size: 30))
            + Text("need.").font(AppFont.serifItalic(size: 30))
    }

    private var headlineJustAsk: Text {
        Text("Just ask. AI handles\nthe ").font(AppFont.serif(size: 30))
            + Text("rest.").font(AppFont.serifItalic(size: 30))
    }

    private var headlineTools: Text {
        Text("Tools for every\n").font(AppFont.serif(size: 30))
            + Text("craft.").font(AppFont.serifItalic(size: 30))
    }

    private var headlineSanctuary: Text {
        Text("Your creative\n").font(AppFont.serif(size: 30))
            + Text("sanctuary.").font(AppFont.serifItalic(size: 30))
    }
}

private struct OnboardingPage: View {
    let imageName: String
    let title: Text
    let subtitle: String

    var body: some View {
        VStack(spacing: 0) {
            Image(imageName, bundle: .module)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(maxWidth: .infinity)
                .frame(height: 420)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .padding(.horizontal, 24)
                .padding(.top, 28)

            Spacer(minLength: 28)

            title
                .foregroundStyle(Color(red: 0.039, green: 0.039, blue: 0.039))
                .multilineTextAlignment(.center)
                .tracking(-0.8)
                .lineSpacing(6)
                .padding(.horizontal, 32)
                .padding(.bottom, 14)

            Text(subtitle)
                .font(AppFont.regular(size: 14))
                .foregroundStyle(Color(red: 0.541, green: 0.541, blue: 0.541))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Spacer(minLength: 0)
        }
    }
}

private struct OnboardingFooter: View {
    let currentPage: Int
    let totalPages: Int
    let buttonTitle: String
    let onPageTap: (Int) -> Void
    let onPrimaryTap: () -> Void

    var body: some View {
        VStack(spacing: 30) {
            DashPageIndicator(
                pageCount: totalPages,
                selectedPage: currentPage,
                onTap: onPageTap
            )

            Button(action: onPrimaryTap) {
                Text(buttonTitle)
                    .font(AppFont.medium(size: 17))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color(red: 0.039, green: 0.039, blue: 0.039))
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }
}

private struct DashPageIndicator: View {
    let pageCount: Int
    let selectedPage: Int
    let onTap: (Int) -> Void

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<pageCount, id: \.self) { index in
                Button {
                    onTap(index)
                } label: {
                    RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                        .fill(
                            index == selectedPage
                                ? Color(red: 0.039, green: 0.039, blue: 0.039)
                                : Color(red: 0.894, green: 0.894, blue: 0.894)
                        )
                        .frame(width: 32, height: 3)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    OnboardingView(
        store: Store(initialState: OnboardingStore.State()) {
            OnboardingStore()
        }
    )
}
