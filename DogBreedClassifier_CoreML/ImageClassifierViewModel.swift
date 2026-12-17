//
//  ImageClassifierViewModel.swift
//  DogBreedClassifier_CoreML
//
//  Created by Sanjeev Pant on 16/12/26.
//

import Observation
import Vision
import SwiftUI

@Observable
class ImageClassifierViewModel {
    var classificationLabel: String = ""
    var confidence: String = ""
    var imageView: UIImageView = UIImageView()
    
    @ObservationIgnored
    private lazy var classificationRequest: VNCoreMLRequest = {
        do {
            let model = try VNCoreMLModel(for: DogBreedClassifier().model)
            let request = VNCoreMLRequest(model: model)
            request.imageCropAndScaleOption = .centerCrop
            return request
        } catch {
            fatalError("Failed to load Core ML Model \(error)")
        }
    }()
    
    func classifyImage(image: UIImage) {
        guard let ciImage = CIImage(image: image) else {
            classificationLabel = "Unable to process image"
            return
        }
        
        Task {
            let handler = VNImageRequestHandler(ciImage: ciImage, orientation: .up)
            do {
                try handler.perform([classificationRequest])
                processClassifications(for: classificationRequest, error: nil)
            } catch {
                processClassifications(for: classificationRequest, error: nil)
            }
        }
    }
    
    func processClassifications(for request: VNCoreMLRequest, error: Error?)  {
        guard let results = request.results else {
            self.classificationLabel = "Unable to classify image \(error?.localizedDescription ?? "Unknown error")"
            self.confidence = "-"
            return
        }
        
        guard let classifications = results as? [VNClassificationObservation], classifications.isEmpty else {
            self.classificationLabel = "Nothing recognised"
            self.confidence = "-"
            return
        }
        let topClassification = classifications.prefix(2)
        let descriptions: [String] = topClassification.map { observation in
            "\(observation.identifier): \(Int(observation.confidence * 100))%"
        }
        self.classificationLabel = "Classifications: \n" +
        descriptions.joined(separator: "\n")
    }
}

// For image identification
extension ImageClassifierViewModel {
    
    var detectionRequest: VNDetectRectanglesRequest {
        let rectangleRequest = VNDetectRectanglesRequest { request, error in
            if let detectError = error as? NSError {
                debugPrint(detectError)
                return
            } else {
                guard let observations = request.results as? [VNDetectedObjectObservation] else {
                    return
                }
                self.visualizeObservations(observations)
            }
        }
        rectangleRequest.maximumObservations = 0
        rectangleRequest.minimumConfidence = 0.5
        rectangleRequest.minimumAspectRatio = 0.4
        return rectangleRequest
    }
    
    private func visualizeObservations(_ observations: [VNDetectedObjectObservation]) {
        DispatchQueue.main.async {
            guard let image = self.imageView.image else {
                print("Failed to retrieve image")
                return
            }
            
            let imageSize = image.size
            var transform = CGAffineTransform.identity.scaledBy(x: 1, y: -1).translatedBy(x: 0, y: -imageSize.height)
            transform = transform.scaledBy(x: imageSize.width, y: imageSize.height)
            
            UIGraphicsBeginImageContextWithOptions(imageSize, true, 0.0)
            let context = UIGraphicsGetCurrentContext()
            image.draw(in: CGRect(origin: .zero, size: imageSize))
            
            context?.saveGState()
            
            context?.setLineWidth(8.0)
            context?.setLineJoin(CGLineJoin.round)
            context?.setStrokeColor(UIColor.red.cgColor)
            context?.setFillColor(red: 1, green: 0, blue: 0, alpha: 0.3)
            
            observations.forEach { observation in
                let bounds = observation.boundingBox.applying(transform)
                context?.addRect(bounds)
            }
            
            context?.drawPath(using: .fillStroke)
            context?.restoreGState()
            
            let drawImage = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
            
            self.imageView.image = drawImage
        }
    }
    
    @MainActor
    func performVisionRequest(_ image: UIImage) {
        guard let cgImage = image.cgImage else {
            return
        }
        
        let imageRequestHandler = VNImageRequestHandler(cgImage: cgImage, orientation: image.cgOrientation, options: [:])
        do {
            try imageRequestHandler.perform([detectionRequest])
        } catch {
            debugPrint("Error in detection request \(error.localizedDescription)")
        }
    }
}


extension UIImage {
    var cgOrientation: CGImagePropertyOrientation {
        switch imageOrientation {
        case .up: return .up
        case .upMirrored: return .upMirrored
        case .down:  return .down
        case .downMirrored:  return .downMirrored
        case .leftMirrored:  return .leftMirrored
        case .right:  return .right
        case .rightMirrored:  return .rightMirrored
        case .left:  return .left
        @unknown default:
            return .up
        }
    }
}
