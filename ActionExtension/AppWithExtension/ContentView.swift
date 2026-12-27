//
//  ContentView.swift
//  AppWithExtension
//
//  Created by Janesh Suthar on 24/01/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = NetworkViewModel()
    @State private var testURL = "https://httpbin.org/get"
    @State private var messageText = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "network")
                            .font(.system(size: 50))
                            .foregroundColor(.blue)
                        Text("Network Extension Demo")
                            .font(.title2)
                            .fontWeight(.bold)
                        Text("Test network requests & data sharing")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top)
                    
                    Divider()
                    
                    // Network Test Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Network Test")
                            .font(.headline)
                        
                        HStack {
                            TextField("Enter URL", text: $testURL)
                                .textFieldStyle(.roundedBorder)
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                            
                            Button(action: {
                                Task {
                                    await viewModel.testNetworkRequest(url: testURL)
                                }
                            }) {
                                Text("Test")
                                    .fontWeight(.semibold)
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(viewModel.isLoading)
                        }
                        
                        if viewModel.isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding()
                        }
                        
                        if let response = viewModel.lastResponse {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Image(systemName: response.isSuccess ? "checkmark.circle.fill" : "xmark.circle.fill")
                                        .foregroundColor(response.isSuccess ? .green : .red)
                                    Text("Status: \(response.statusCode ?? 0)")
                                        .fontWeight(.semibold)
                                }
                                
                                if let data = response.data, let string = String(data: data, encoding: .utf8) {
                                    Text("Response:")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text(String(string.prefix(200)) + (string.count > 200 ? "..." : ""))
                                        .font(.system(.caption, design: .monospaced))
                                        .padding(8)
                                        .background(Color.gray.opacity(0.1))
                                        .cornerRadius(8)
                                }
                            }
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(12)
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(16)
                    
                    // Data Sharing Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Data Sharing with Extension")
                            .font(.headline)
                        
                        TextField("Enter message for extension", text: $messageText)
                            .textFieldStyle(.roundedBorder)
                        
                        Button(action: {
                            viewModel.sendMessageToExtension(messageText)
                            messageText = ""
                        }) {
                            Label("Send to Extension", systemImage: "arrow.right.circle.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(messageText.isEmpty)
                        
                        if !viewModel.sharedMessages.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Messages from Extension:")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                
                                ForEach(viewModel.sharedMessages.prefix(5)) { message in
                                    MessageRow(message: message)
                                }
                            }
                            .padding()
                            .background(Color.green.opacity(0.1))
                            .cornerRadius(12)
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(16)
                    
                    // Request History
                    if !viewModel.requestHistory.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Request History")
                                .font(.headline)
                            
                            ForEach(viewModel.requestHistory.prefix(5)) { request in
                                RequestRow(request: request)
                            }
                        }
                        .padding()
                        .background(Color.gray.opacity(0.05))
                        .cornerRadius(16)
                    }
                    
                    // Debug Info
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Debug Info")
                            .font(.headline)
                        
                        Text("App Group: group.com.app.AppWithExtension")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("Check Console.app for detailed logs")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(12)
                }
                .padding()
            }
            .navigationTitle("Network Extension")
            .refreshable {
                viewModel.loadSharedData()
            }
            .onAppear {
                viewModel.loadSharedData()
                viewModel.startListeningForUpdates()
            }
        }
    }
}

struct MessageRow: View {
    let message: SharedMessage
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(message.message)
                    .font(.subheadline)
                Text("From: \(message.sender) • \(message.timestamp.formatted())")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding(8)
        .background(Color.white)
        .cornerRadius(8)
    }
}

struct RequestRow: View {
    let request: NetworkRequestModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(request.method)
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(request.method == "GET" ? Color.blue.opacity(0.2) : Color.green.opacity(0.2))
                    .cornerRadius(4)
                Spacer()
                Text(request.timestamp.formatted(date: .omitted, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Text(request.url)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(1)
        }
        .padding(8)
        .background(Color.white)
        .cornerRadius(8)
    }
}

#Preview {
    ContentView()
}
