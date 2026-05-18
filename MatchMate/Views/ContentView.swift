import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel: MatchListViewModel

    init(viewModel: MatchListViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.displayState {
                case .loading:
                    LoadingStateView()
                case .empty(let message):
                    EmptyStateView(
                        title: "No matches yet",
                        message: message
                    )
                case .filteredEmpty(let message):
                    filteredEmptyContent(message: message)
                case .content:
                    matchList
                }
            }
            .navigationTitle("Matches")
            .safeAreaInset(edge: .top) {
                FilterBarView(selection: $viewModel.selectedFilter)
                    .background(Color.matchBackground)
            }
            .searchable(text: $viewModel.searchText, prompt: "Search by name, city, or company")
            .task {
                await viewModel.load()
            }
        }
    }

    private var matchList: some View {
        List {
            if viewModel.isOffline {
                OfflineBannerView()
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
            }

            if let errorMessage = viewModel.errorMessage {
                InlineMessageView(message: errorMessage, isError: true)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
            }

            ForEach(viewModel.visibleProfiles) { profile in
                MatchCardView(profile: profile) { decision in
                    viewModel.decide(decision, for: profile)
                }
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                .listRowBackground(Color.clear)
                .onAppear {
                    Task { await viewModel.loadMoreIfNeeded(currentProfile: profile) }
                }
            }

            if viewModel.isLoadingMore {
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .accessibilityLabel("Loading more matches")
            } else if !viewModel.hasMorePages, !viewModel.profiles.isEmpty, !viewModel.isOffline {
                Text("You've seen all available matches")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color.matchBackground)
        .refreshable {
            await viewModel.refresh()
        }
    }

    @ViewBuilder
    private func filteredEmptyContent(message: String) -> some View {
        if viewModel.isOffline {
            List {
                OfflineBannerView()
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)

                EmptyStateView(
                    title: "No results",
                    message: message,
                    systemImage: "magnifyingglass"
                )
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color.matchBackground)
        } else {
            EmptyStateView(
                title: "No results",
                message: message,
                systemImage: "magnifyingglass"
            )
        }
    }
}
