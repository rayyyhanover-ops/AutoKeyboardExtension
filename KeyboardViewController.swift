import UIKit
import SwiftUI

// MARK: - Keyboard View Controller
class KeyboardViewController: UIInputViewController {
    
    // Configuration Keys
    private let autoAlphaKey = "autoAlpha"
    private let autoNumberKey = "autoNumber"
    private let alphaLimitKey = "alphaLimit"
    private let numberLimitKey = "numberLimit"
    
    // State Variables
    var isAutoAlpha: Bool = true {
        didSet { UserDefaults.standard.set(isAutoAlpha, forKey: autoAlphaKey) }
    }
    var isAutoNumber: Bool = false {
        didSet { UserDefaults.standard.set(isAutoNumber, forKey: autoNumberKey) }
    }
    
    var alphaLimit: Int = 26 {
        didSet { UserDefaults.standard.set(alphaLimit, forKey: alphaLimitKey) }
    }
    var numberLimit: Int = 9 {
        didSet { UserDefaults.standard.set(numberLimit, forKey: numberLimitKey) }
    }
    
    // Current Mode State
    private var currentMode: InputMode = .alpha
    
    enum InputMode {
        case alpha
        case number
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Load saved settings
        isAutoAlpha = UserDefaults.standard.bool(forKey: autoAlphaKey)
        isAutoNumber = UserDefaults.standard.bool(forKey: autoNumberKey)
        alphaLimit = UserDefaults.standard.integer(forKey: alphaLimitKey)
        numberLimit = UserDefaults.standard.integer(forKey: numberLimitKey)
        
        // Initialize UI with SwiftUI
        let hostView = KeyboardHostingController(rootView: KeyboardRootView(viewModel: self))
        addChild(hostView)
        view.addSubview(hostView.view)
        hostView.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            hostView.view.topAnchor.constraint(equalTo: view.topAnchor),
            hostView.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            hostView.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hostView.view.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        hostView.didMove(toParent: self)
    }

    override func textWillChange(_ textInput: UITextInput?) {
        let textView = textInput as? UITextView
        let currentText = textView?.text ?? ""
        // Logic to limit characters can go here if needed, 
        // but for auto-send, we send immediately.
    }

    override func textDidChange(_ textInput: UITextInput?) {
        // Optional: Debug or future expansion
    }
    
    // MARK: - Helper Functions
    
    func pressReturnKey() {
        let dictionary = getDictionary()
        inputMode = .default
        updateTextWith(dictionary: dictionary)
    }
    
    func insertText(_ text: String) {
        let dictionary = getDictionary()
        if (inputView as? UIInputViewController) != nil {
            // If showing custom view, just insert
        } else {
            // Standard insertion
        }
        
        // We handle insertion via the SwiftUI view calling this function
    }
    
    private func getDictionary() -> [AnyHashable : Any] {
        return [UIInputViewController.InputModeDictionaryKey: inputMode.rawValue]
    }

    // MARK: - Settings Action
    func toggleSettings() {
        // In a real app, you might present a settings sheet.
        // For this "3-dot" requirement, we will use a simple alert or switch modes internally.
        // However, to keep it strictly within the keyboard bounds without opening external apps:
        // We will cycle through modes based on the toggles.
    }
}

// MARK: - SwiftUI View
struct KeyboardRootView: View {
    @ObservedObject var viewModel: KeyboardViewController
    
    // Grid Layout
    let alphaGrid = [
        ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P"],
        ["A", "S", "D", "F", "G", "H", "J", "K", "L"],
        ["Z", "X", "C", "V", "B", "N", "M"]
    ]
    
    let numGrid = [
        ["1", "2", "3"],
        ["4", "5", "6"],
        ["7", "8", "9"],
        [".", "0", "⌫"]
    ]

    var body: some View {
        VStack(spacing: 0) {
            
            // --- Top Toolbar (3-Dot Menu Area) ---
            HStack {
                Button(action: {
                    // Simulate 3-dot menu action
                    toggleModes()
                }) {
                    Image(systemName: "ellipsis.circle")
                        .font(.title2)
                        .foregroundColor(.blue)
                        .padding(8)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(10)
                }
                
                Spacer()
                
                // Show current status
                Text(viewModel.currentMode == .alpha ? "Alpha Mode" : "Number Mode")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)
            .background(Color(UIColor.systemBackground))
            
            // --- Main Keyboard Area ---
            if viewModel.currentMode == .alpha {
                VStack(spacing: 5) {
                    ForEach(alphaGrid, id: \.self) { row in
                        HStack(spacing: 5) {
                            ForEach(row, id: \.self) { key in
                                Button(action: { handleAlphaInput(key) }) {
                                    Text(key)
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .frame(width: 30, height: 45)
                                        .background(Color.gray.opacity(0.3))
                                        .cornerRadius(5)
                                }
                            }
                        }
                    }
                    
                    // Return Key
                    Button(action: { viewModel.pressReturnKey() }) {
                        Text("↵")
                            .font(.title2)
                            .frame(maxWidth: .infinity, minHeight: 45)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(5)
                    }
                }
            } else {
                // Number Mode
                VStack(spacing: 5) {
                    ForEach(numGrid, id: \.self) { row in
                        HStack(spacing: 5) {
                            ForEach(row, id: \.self) { key in
                                Button(action: { handleNumberInput(key) }) {
                                    Text(key)
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .frame(width: 30, height: 45)
                                        .background(Color.gray.opacity(0.3))
                                        .cornerRadius(5)
                                }
                            }
                        }
                    }
                    
                    // Return Key
                    Button(action: { viewModel.pressReturnKey() }) {
                        Text("↵")
                            .font(.title2)
                            .frame(maxWidth: .infinity, minHeight: 45)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(5)
                    }
                }
            }
        }
        .onAppear {
            // Restore mode based on last usage or default
            if viewModel.isAutoNumber && !viewModel.isAutoAlpha {
                viewModel.currentMode = .number
            } else {
                viewModel.currentMode = .alpha
            }
        }
    }
    
    // MARK: - Logic Handlers
    
    func toggleModes() {
        // This simulates the "3-dot menu" options
        if viewModel.currentMode == .alpha {
            // If in Alpha, check if Auto Number is ON
            if viewModel.isAutoNumber {
                viewModel.currentMode = .number
            }
        } else {
            // If in Number, check if Auto Alpha is ON
            if viewModel.isAutoAlpha {
                viewModel.currentMode = .alpha
            }
        }
    }
    
    func handleAlphaInput(_ key: String) {
        var charToSend = key
        
        // Limit Logic for Alpha
        if key.count > 1 {
            // Handle multi-char like "Z" or special cases if needed
        } else {
             // Simple limit check (e.g., if you want to restrict specific letters)
             // For now, we send immediately.
        }
        
        insertCharacter(charToSend)
        
        // Auto Switch Logic
        if viewModel.isAutoAlpha && !viewModel.isAutoNumber {
            // Stay in alpha or switch? Usually auto implies switching TO it.
            // Let's keep it simple: If clicked, send and stay.
        }
    }
    
    func handleNumberInput(_ key: String) {
        insertCharacter(key)
    }
    
    private func insertCharacter(_ character: String) {
        let dictionary = getDictionary()
        
        // Reset any active input context if needed
        if let textDocumentProxy = self.textDocumentProxy {
            textDocumentProxy.insertText(character)
            
            // If Auto modes are enabled, we might want to switch AFTER sending
            if viewModel.isAutoAlpha && viewModel.currentMode == .number {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.viewModel.currentMode = .alpha
                }
            } else if viewModel.isAutoNumber && viewModel.currentMode == .alpha {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.viewModel.currentMode = .number
                }
            }
        }
    }
}
