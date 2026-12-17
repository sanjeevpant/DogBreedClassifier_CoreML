//
//  ImageAnalyser.swift
//  DogBreedClassifier_CoreML
//
//  Created by Sanjeev Pant on 17/12/26.
//

import SwiftUI
import Playgrounds

struct ImageAnalyser: View {
    
    @State var viewModel: ImageClassifierViewModel = ImageClassifierViewModel()
    @State var selectedImage: UIImage?
    @State var showImagePicker: Bool = false
    @State var showCamera: Bool = false
    @State var sourceType: UIImagePickerController.SourceType = .photoLibrary
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                if let image = selectedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 400)
                        .cornerRadius(12)
                        .shadow(radius: 5)
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 400)
                        
                        VStack(spacing: 10) {
                            Image(systemName: "photo")
                                .font(.system(size: 60))
                                .foregroundColor(.gray)
                            
                            Text("Select or capture an image")
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                if !viewModel.classificationLabel.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(viewModel.classificationLabel)
                            .font(.system(.body, design: .monospaced))
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.blue.opacity(0.2))
                            .cornerRadius(8)
                    }
                    .padding(.horizontal)
                }
                
                Spacer()
                
                
                HStack(spacing: 20) {
                    Button {
                        showCamera = true
                    } label: {
                        Label("Camera", systemImage: "camera.fill")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(Color.white)
                            .cornerRadius(10)
                    }
                    
                    
                    Button {
                        showImagePicker = true
                    } label: {
                        Label("Photo library", systemImage: "photo.on.rectangle")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(Color.white)
                            .cornerRadius(10)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .navigationTitle("Image Classifier")
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(selectedPhoto: $selectedImage, source: .photoLibrary)
            }
            .sheet(isPresented: $showCamera) {
                ImagePicker(selectedPhoto: $selectedImage, source: .camera)
            }
            .onChange(of: self.selectedImage) { oldValue, newValue in
                if let image = newValue {
                    viewModel.imageView.image = image
                    viewModel.performVisionRequest(image)
                }
            }
        }
    }
}

#Preview {
    ImageAnalyser()
}
