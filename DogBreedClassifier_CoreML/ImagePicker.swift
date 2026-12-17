//
//  ImagePicker.swift
//  DogBreedClassifier_CoreML
//
//  Created by Sanjeev Pant on 16/12/26.
//

import SwiftUI

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedPhoto: UIImage?
    @Environment(\.dismiss) private var closeSheet
    var source: UIImagePickerController.SourceType = .photoLibrary

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let controller = UIImagePickerController()
        controller.sourceType = source
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> PickerCoordinator { PickerCoordinator(self) }

    final class PickerCoordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        init(_ parent: ImagePicker) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            parent.selectedPhoto = info[.originalImage] as? UIImage
            parent.closeSheet()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.closeSheet()
        }
    }
}
