import ComposableArchitecture
import SharedResources
import SwiftUI
import UIComponents

public struct HomeView: View {
    @Bindable var store: StoreOf<HomeStore>

    public init(store: StoreOf<HomeStore>) {
        self.store = store
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                Image(systemName: "house.fill")
                    .font(.system(size: 56, weight: .bold))
                    .foregroundStyle(.tint)

                Text(store.title)
                    .font(AppFont.bold(size: 28))

                Text("Replace this skeleton with your app's home screen.")
                    .font(AppFont.regular(size: 15))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                Button {
                    store.send(.primaryButtonTapped)
                } label: {
                    Text("Get started")
                        .font(AppFont.semiBold(size: 15))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 24)
                        .frame(height: 48)
                        .background(Color.accentColor)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.top, 8)

                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle("Home")
            #if os(iOS)
                .navigationBarTitleDisplayMode(.inline)
            #endif
        }
        .onAppear { store.send(.onAppear) }
    }
}

#Preview {
    HomeView(
        store: Store(initialState: HomeStore.State()) {
            HomeStore()
        }
    )
}
