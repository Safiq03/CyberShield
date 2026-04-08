import SwiftUI
import PhotosUI

struct ScreenshotScannerView: View {
    @StateObject private var viewModel = ScreenshotViewModel()
    @Environment(\.presentationMode) var presentationMode
    @State private var isPickerPresented = false
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack(spacing: 20) {
                HStack {
                    Button(action: { presentationMode.wrappedValue.dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.title3)
                            .foregroundColor(.primary)
                    }
                    Spacer()
                    Text("Screenshot Scanner")
                        .font(.headline)
                    Spacer()
                    Color.clear.frame(width: 20)
                }
                .padding()
                
                ScrollView {
                    VStack(spacing: 25) {
                        if let image = viewModel.selectedImage {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 300)
                                .cornerRadius(12)
                                .padding(.horizontal)
                                .overlay(
                                    Button(action: { isPickerPresented = true }) {
                                        Image(systemName: "pencil.circle.fill")
                                            .font(.title)
                                            .foregroundColor(.blue)
                                            .background(Color.white.clipShape(Circle()))
                                    }
                                    .padding(8),
                                    alignment: .topTrailing
                                )
                        } else {
                            VStack(spacing: 15) {
                                Image(systemName: "photo.on.rectangle.angled")
                                    .font(.system(size: 60))
                                    .foregroundColor(.purple)
                                
                                Text("Upload a screenshot to scan for threats")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                
                                Button(action: { isPickerPresented = true }) {
                                    Text("Select Screenshot")
                                        .fontWeight(.bold)
                                        .padding()
                                        .frame(maxWidth: .infinity)
                                        .background(Color.purple)
                                        .foregroundColor(.white)
                                        .cornerRadius(12)
                                }
                            }
                            .padding(40)
                            .background(Color(.tertiarySystemBackground))
                            .cornerRadius(20)
                            .padding(.horizontal)
                        }
                        
                        if viewModel.isProcessing {
                            VStack(spacing: 15) {
                                ProgressView()
                                Text("Extracting text and analyzing...")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                        }
                        
                        if !viewModel.extractedText.isEmpty && !viewModel.isProcessing {
                            VStack(alignment: .leading, spacing: 15) {
                                Text("Extracted Text")
                                    .font(.headline)
                                
                                Text(viewModel.extractedText)
                                    .font(.system(size: 14, design: .monospaced))
                                    .padding()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color(.secondarySystemBackground))
                                    .cornerRadius(8)
                            }
                            .padding(.horizontal)
                        }
                        
                        if let result = viewModel.analysisResult {
                            VStack(spacing: 20) {
                                RiskIndicator(result: result.result)
                                
                                VStack(alignment: .leading, spacing: 15) {
                                    Text("Analysis Results")
                                        .font(.headline)
                                    
                                    ForEach(result.reasons, id: \.self) { reason in
                                        HStack(alignment: .top, spacing: 10) {
                                            Image(systemName: "shield.lefthalf.filled")
                                                .foregroundColor(.purple)
                                            Text(reason)
                                                .font(.subheadline)
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(Color(.tertiarySystemBackground))
                                .cornerRadius(16)
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.bottom, 30)
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $isPickerPresented) {
            ImagePicker(image: $viewModel.selectedImage) { image in
                if let image = image {
                    viewModel.processImage(image)
                }
            }
        }
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    var onSelect: (UIImage?) -> Void
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = .images
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            
            guard let provider = results.first?.itemProvider else { return }
            
            if provider.canLoadObject(ofClass: UIImage.self) {
                provider.loadObject(ofClass: UIImage.self) { image, _ in
                    let uiImage = image as? UIImage
                    self.parent.onSelect(uiImage)
                }
            }
        }
    }
}
