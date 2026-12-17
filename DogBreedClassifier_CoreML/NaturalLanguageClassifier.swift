//
//  NaturalLanguageClassifier.swift
//  DogBreedClassifier_CoreML
//
//  Created by Sanjeev Pant on 17/12/26.
//


import NaturalLanguage
import Playgrounds

class NaturalLanguageClassifier {
    
    private lazy var languageRecogniser: NLLanguageRecognizer = {
        return NLLanguageRecognizer()
    }()
    
    private func addLanguageConstraint(_ constraints: [NLLanguage]) {
        languageRecogniser.languageConstraints = constraints

    }
    
    func identifyLanguage(_ inputString: String) {
        if let language = NLLanguageRecognizer.dominantLanguage(for: inputString) {
            debugPrint("The dominant language for input string \(inputString) is \(language.rawValue.uppercased())")
        } else {
            debugPrint("No dominant language found")
        }
    }
    
    func identifyLanguageProbabilities(_ inputString: String) {
        languageRecogniser.processString(inputString)
        let probabilities = languageRecogniser.languageHypotheses(withMaximum: 3)
        
        for(language, probability) in probabilities {
            debugPrint("Detected the language: \(language.rawValue.uppercased()) whose probability is : \(probability)")
        }
        
    }
    
    func tokenize(_ inputString: String) {
//        let tagger = NLTagger(tagSchemes: [.tokenType])
//        let tagger = NLTagger(tagSchemes: [.lexicalClass, .language, .script])
        
        let tagger = NLTagger(tagSchemes: [.nameType])

        tagger.string = inputString
        
        
//        tagger.enumerateTags(in: inputString.startIndex..<inputString.endIndex, unit: .word, scheme: .lexicalClass, options: [.omitWhitespace, .omitPunctuation]) { (tag, range) -> Bool in
//            debugPrint("The token is \(inputString[range])")
//            debugPrint("The tag: \(tag?.rawValue ?? "unknown")")
//            return true
//        }
        
        tagger.enumerateTags(in: inputString.startIndex..<inputString.endIndex, unit: .word, scheme: .nameType, options: [.omitWhitespace, .omitPunctuation]) { (tag, range) -> Bool in
            debugPrint("The token is \(inputString[range])")
            debugPrint("The tag: \(tag?.rawValue ?? "unknown")")
            return true
        }
        
    }
}

#Playground {
//    NaturalLanguageClassifier().identifyLanguage("嗨")
//    NaturalLanguageClassifier().identifyLanguageProbabilities("नमस्कार")
    NaturalLanguageClassifier().tokenize("Knowledge will give you powers, so work hard Sanjeev")
}
