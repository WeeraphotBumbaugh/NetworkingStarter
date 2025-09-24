import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = PostsViewModel()
    @State private var userFilter = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Picker("Filter User", selection: $userFilter) {
                    Text("All").tag(0)
                    Text("User 1").tag(1)
                    Text("User 2").tag(2)
                    Text("User 3").tag(3)
                    Text("User 4").tag(4)
                    Text("User 5").tag(5)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .onChange(of: userFilter) { newValue in
                    viewModel.selectedUserId = (newValue == 0) ? nil : newValue
                }

                switch viewModel.state {
                case .idle:
                    VStack(spacing: 8) {
                        Image(systemName: "doc.text")
                            .imageScale(.large)
                        Text("Tap to load posts")
                        Button("Load") {
                            Task { await viewModel.load() }
                        }
                        .buttonStyle(.borderedProminent)
                        .padding(.top, 4)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                case .loading:
                    VStack(spacing: 8) {
                        ProgressView()
                        Text("Loading posts...")
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                case .loaded:
                    List(viewModel.posts) { post in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(post.title)
                                .font(.headline)
                                .lineLimit(1)
                            Text(post.body)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                            HStack {
                                Text("User \(post.userId)")
                                Spacer()
                                Text("ID: \(post.id)")
                            }
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                        }
                        .padding(10)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    }
                    .listStyle(.plain)
                    .refreshable {
                        await viewModel.load()
                    }

                case .failed(let error):
                    VStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                            .imageScale(.large)
                        Text("Error")
                            .font(.headline)
                        Text(error.localizedDescription)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)
                        Button("Retry") {
                            Task { await viewModel.load() }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle("Posts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {   // <- modern placement
                    Button {
                        Task { await viewModel.load() }
                    } label: {
                        Label("Load", systemImage: "arrow.clockwise")
                    }
                    .accessibilityLabel("Reload posts")
                }
            }
            .task(id: viewModel.selectedUserId) {
                await viewModel.load()
            }
            .task {
                if case .idle = viewModel.state {
                    await viewModel.load()
                }
            }
            .background(Color(.systemGroupedBackground))
        }
    }
}

#Preview {
    ContentView()
}
