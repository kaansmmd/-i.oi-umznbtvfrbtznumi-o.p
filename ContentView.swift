import SwiftUI
import WebKit
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var serverAddress: String = ""
    @State private var showPicker = false
    @State private var showWebView = false
    @State private var webURL: URL?
    @State private var status = "Ready to upload APK files"
    @State private var isLoading = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    // Sample server addresses for quick access
    private let sampleServers = [
        "http://localhost:3000",
        "http://192.168.1.100:3000",
        "http://10.0.0.100:3000"
    ]

    var body: some View {
        NavigationView {
            ZStack {
                // Background
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                if showWebView, let webURL = webURL {
                    FullScreenWebView(
                        url: webURL,
                        onClose: {
                            showWebView = false
                            self.webURL = nil
                            status = "Web view closed"
                        }
                    )
                    .edgesIgnoringSafeArea(.all)
                    .navigationBarHidden(true)
                } else {
                    ScrollView {
                        VStack(spacing: 24) {
                            // Header
                            VStack(spacing: 12) {
                                Image(systemName: "app.iphone")
                                    .font(.system(size: 60))
                                    .foregroundColor(.blue)
                                
                                Text("APK Runner")
                                    .font(.largeTitle)
                                    .fontWeight(.bold)
                                
                                Text("Upload and run Android apps on iOS")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.top, 20)
                            
                            // Server Configuration Card
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Server Configuration")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Server Address")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                    
                                    TextField("http://192.168.1.100:3000", text: $serverAddress)
                                        .textFieldStyle(RoundedBorderTextFieldStyle())
                                        .autocapitalization(.none)
                                        .disableAutocorrection(true)
                                        .keyboardType(.URL)
                                        .textContentType(.URL)
                                }
                                
                                // Quick server buttons
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(sampleServers, id: \.self) { server in
                                            Button(server) {
                                                serverAddress = server
                                            }
                                            .font(.caption)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(Color.blue.opacity(0.1))
                                            .foregroundColor(.blue)
                                            .cornerRadius(8)
                                        }
                                    }
                                }
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                            
                            // APK Upload Card
                            VStack(alignment: .leading, spacing: 16) {
                                Text("APK File")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                VStack(spacing: 12) {
                                    Button(action: {
                                        validateAndShowPicker()
                                    }) {
                                        HStack {
                                            Image(systemName: "square.and.arrow.up")
                                            Text("Select APK File")
                                                .fontWeight(.semibold)
                                        }
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.blue)
                                        .cornerRadius(12)
                                    }
                                    .disabled(isLoading)
                                    
                                    Text("Choose an Android application package file (.apk) to upload and run in the emulator")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .multilineTextAlignment(.center)
                                }
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                            
                            // Status Card
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Status")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                HStack {
                                    if isLoading {
                                        ProgressView()
                                            .scaleEffect(1.0)
                                            .padding(.trailing, 8)
                                    } else {
                                        Image(systemName: status.contains("Error") ? "exclamationmark.triangle" : "checkmark.circle")
                                            .foregroundColor(status.contains("Error") ? .red : .green)
                                            .padding(.trailing, 8)
                                    }
                                    
                                    Text(status)
                                        .font(.body)
                                        .foregroundColor(status.contains("Error") ? .red : .primary)
                                }
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(status.contains("Error") ? Color.red.opacity(0.1) : Color.green.opacity(0.1))
                                )
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                            
                            Spacer()
                        }
                        .padding(.horizontal)
                    }
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button(action: {
                                showAlert(title: "About APK Runner", message: "This app allows you to upload APK files to a server and run them in a web-based Android emulator.")
                            }) {
                                Image(systemName: "info.circle")
                            }
                        }
                    }
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .fileImporter(
            isPresented: $showPicker,
            allowedContentTypes: [UTType(filenameExtension: "apk")!],
            allowsMultipleSelection: false
        ) { result in
            handleFileSelection(result)
        }
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("Information"),
                message: Text(alertMessage),
                dismissButton: .default(Text("OK"))
            )
        }
    }
    
    private func validateAndShowPicker() {
        guard !serverAddress.isEmpty else {
            showAlert(title: "Server Address Required", message: "Please enter a server address before selecting an APK file.")
            return
        }
        
        guard let _ = URL(string: serverAddress) else {
            showAlert(title: "Invalid Server Address", message: "Please enter a valid server address (e.g., http://192.168.1.100:3000)")
            return
        }
        
        showPicker = true
    }
    
    private func handleFileSelection(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else {
                status = "No file selected"
                return
            }
            
            // Check file size (optional)
            if let fileSize = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize,
               fileSize > 500_000_000 { // 500MB limit
                showAlert(title: "File Too Large", message: "Please select an APK file smaller than 500MB.")
                return
            }
            
            Task {
                await upload(apkURL: url)
            }
            
        case .failure(let error):
            status = "File selection failed: \(error.localizedDescription)"
        }
    }
    
    private func showAlert(title: String, message: String) {
        alertMessage = message
        showAlert = true
    }

    func upload(apkURL: URL) async {
        let cleanedAddress = serverAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        
        await MainActor.run {
            isLoading = true
            status = "Starting upload..."
        }
        
        // Ensure URL has proper scheme
        let finalServerAddress = cleanedAddress.hasPrefix("http") ? cleanedAddress : "http://\(cleanedAddress)"
        
        guard let uploadURL = URL(string: "\(finalServerAddress)/upload") else {
            await MainActor.run {
                isLoading = false
                status = "Error: Invalid server address format"
            }
            return
        }

        let boundary = "Boundary-\(UUID().uuidString)"
        var request = URLRequest(url: uploadURL)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 300 // 5 minutes timeout for large files

        do {
            // Start file access
            _ = apkURL.startAccessingSecurityScopedResource()
            defer { apkURL.stopAccessingSecurityScopedResource() }
            
            guard let fileData = try? Data(contentsOf: apkURL) else {
                throw UploadError.fileReadFailed
            }
            
            await MainActor.run {
                status = "Uploading \(apkURL.lastPathComponent)..."
            }

            var body = Data()
            let filename = apkURL.lastPathComponent
            
            // Add file data to multipart form
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"apk\"; filename=\"\(filename)\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: application/vnd.android.package-archive\r\n\r\n".data(using: .utf8)!)
            body.append(fileData)
            body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
            
            // Upload the file
            let (data, response) = try await URLSession.shared.upload(for: request, from: body)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw UploadError.invalidResponse
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                throw UploadError.serverError(statusCode: httpResponse.statusCode, message: errorMessage)
            }
            
            await MainActor.run {
                status = "Upload successful! Launching emulator..."
                // Construct the emulator URL
                if let baseURL = URL(string: finalServerAddress) {
                    webURL = URL(string: "\(baseURL.absoluteString):6080/")
                    showWebView = true
                }
                isLoading = false
            }
            
        } catch {
            await MainActor.run {
                isLoading = false
                status = "Upload failed: \(error.localizedDescription)"
            }
        }
    }
}

// MARK: - Web View
struct FullScreenWebView: UIViewRepresentable {
    let url: URL
    let onClose: () -> Void
    
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.preferences.javaScriptEnabled = true
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.scrollView.isScrollEnabled = true
        webView.allowsBackForwardNavigationGestures = true
        webView.navigationDelegate = context.coordinator
        
        // Add close button to web view
        let closeButton = UIButton(type: .system)
        closeButton.setTitle("Close", for: .normal)
        closeButton.backgroundColor = .systemRed
        closeButton.setTitleColor(.white, for: .normal)
        closeButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        closeButton.layer.cornerRadius = 8
        closeButton.addTarget(context.coordinator, action: #selector(Coordinator.closeTapped), for: .touchUpInside)
        
        webView.addSubview(closeButton)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: webView.safeAreaLayoutGuide.topAnchor, constant: 16),
            closeButton.trailingAnchor.constraint(equalTo: webView.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            closeButton.widthAnchor.constraint(equalToConstant: 80),
            closeButton.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        webView.load(URLRequest(url: url))
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onClose: onClose)
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        let onClose: () -> Void
        
        init(onClose: @escaping () -> Void) {
            self.onClose = onClose
        }
        
        @objc func closeTapped() {
            onClose()
        }
    }
}

// MARK: - Error Handling
enum UploadError: LocalizedError {
    case fileReadFailed
    case invalidResponse
    case serverError(statusCode: Int, message: String)
    
    var errorDescription: String? {
        switch self {
        case .fileReadFailed:
            return "Could not read the APK file"
        case .invalidResponse:
            return "Invalid response from server"
        case .serverError(let statusCode, let message):
            return "Server error (\(statusCode)): \(message)"
        }
    }
}

// MARK: - Preview
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}