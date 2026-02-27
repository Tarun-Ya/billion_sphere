import SwiftUI

struct SignUpView: View {
    @EnvironmentObject var router: AppIntentRouter
    @State private var keyboardHeight: CGFloat = 0
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var mobile = ""
    @State private var email = ""
    @State private var address = ""
    @State private var city = ""
    @State private var pinCode = ""
    @State private var sponsor = ""
    @State private var selectedState = ""
    @State private var selectedCategory = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        ZStack {
            
            // MARK: Background
            Image("Bg1")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack {
                    Spacer(minLength: 40)
                    
                    signupCard
                        .offset(y: -keyboardHeight / 2)
                        .animation(.easeOut(duration: 0.25), value: keyboardHeight)
                    
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 20)
            }
        }
        .ignoresSafeArea(.keyboard)
        .onAppear {
            addKeyboardObservers()
        }
    }
    
    // MARK: Signup Card
    var signupCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            
            Image("singupText")
                .resizable()
                .scaledToFit()
                .frame(width: 280)
                .padding(.top, 10)
            
            // MARK: Form
            VStack(spacing: 14) {
                
                HStack(spacing: 14) {
                    GlassTextField(title: "First Name", required: true, text: $firstName)
                    GlassTextField(title: "Last Name", required: true, text: $lastName)
                }
                
                HStack(spacing: 14) {
                    GlassTextField(
                        title: "Mobile No.",
                        required: true,
                        placeholder: "9876543210",
                        isNumeric: true,
                        maxLength: 10,
                        text: $mobile
                    )
                    GlassTextField(title: "Email Id", required: true, placeholder: "example@gmail.com", text: $email)
                }
                
                GlassTextField(title: "Address", required: true, placeholder: "D.no", text: $address)
                
                HStack(spacing: 14) {
                    GlassTextField(title: "City", required: true, text: $city)
                    GlassTextField(
                        title: "Pin code",
                        required: true,
                        isNumeric: true,
                        maxLength: 6,
                        text: $pinCode
                    )
                }
                
                GlassDropdown(title: "State", required: true,
                              options: ["Andhra Pradesh","Telangana"],
                              selectedValue: $selectedState)

                GlassDropdown(title: "Category", required: true,
                              options: ["Gold","Silver"],
                              selectedValue: $selectedCategory)
                
                GlassTextField(title: "Sponsor Name", text: $sponsor)
                
                // MARK: Reference Code
                VStack(alignment: .leading, spacing: 10) {
                    Text("Reference Code")
                        .foregroundColor(.white.opacity(0.85))
                        .font(.system(size: 13))
                    
                    HStack(spacing: 14) {
                        ForEach(0..<6) { _ in
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.white.opacity(0.08))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.white.opacity(0.4), lineWidth: 1)
                                )
                                .frame(width: 45, height: 50)
                        }
                    }
                }
                
                // MARK: Next Button
                Button(action: {
                    dismissKeyboard()
//                    validateForm()
                    router.navigate(to: .createPasswordView)
                }) {
                    Text("Next")
                        .font(.appSemiBold(16))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 55)
                        .background(
                            LinearGradient(
                                colors: [.nextButtonColor1, .nextButtonColor2],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(20)
                }
                .padding(.top, 10)
                .alert(alertMessage, isPresented: $showAlert) {
                    Button("OK", role: .cancel) {}
                }
                // MARK: Terms
                VStack(spacing: 2) {
                    Text("By using Billion sphere, you agree to the")
                        .foregroundColor(.white)
                        .font(.appRegular(14))
                    
                    HStack(spacing: 4) {
                        Text("Terms")
                            .font(.appSemiBold(14))
                            .foregroundColor(.white)
                            .onTapGesture { print("terms") }
                        
                        Text("and")
                            .foregroundColor(.white)
                            .font(.appRegular(14))
                        
                        Text("Privacy Policy")
                            .font(.appSemiBold(14))
                            .foregroundColor(.white)
                            .onTapGesture { print("privacy") }
                    }
                }
                .padding(.top, 10)
            }
        }
        .padding(25)
        .background(
            Image("SingupFeildsBg")
                .resizable()
                .scaledToFill()
        )
        .clipShape(RoundedRectangle(cornerRadius: 30))
        .overlay(
            RoundedRectangle(cornerRadius: 30)
                .stroke(Color.white.opacity(0.3), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.4), radius: 20, x: 0, y: 10)
    }
    func validateForm() {
        
        if firstName.trimmingCharacters(in: .whitespaces).isEmpty {
            showError("First Name is required")
            return
        }
        
        if lastName.trimmingCharacters(in: .whitespaces).isEmpty {
            showError("Last Name is required")
            return
        }
        
        if !isValidIndianPhone(mobile) {
            showError("Enter valid Indian mobile number")
            return
        }
        
        if !isValidEmail(email) {
            showError("Enter valid email address")
            return
        }
        
        if address.trimmingCharacters(in: .whitespaces).isEmpty {
            showError("Address is required")
            return
        }
        
        if city.trimmingCharacters(in: .whitespaces).isEmpty {
            showError("City is required")
            return
        }
        
        if pinCode.count != 6 {
            showError("Enter valid 6-digit pin code")
            return
        }
        
        if selectedState.isEmpty {
            showError("Please select State")
            return
        }
        
        if selectedCategory.isEmpty {
            showError("Please select Category")
            return
        }
        
        print("Form Valid ✅")
//        router.navigate(to: .createPasswordView)
    }
    func dismissKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }
    func showError(_ message: String) {
        alertMessage = message
        showAlert = true
    }

    func isValidEmail(_ email: String) -> Bool {
        let regex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: email)
    }

    func isValidIndianPhone(_ phone: String) -> Bool {
        let cleaned = phone.filter { $0.isNumber }
        let regex = "^[6-9]\\d{9}$"
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: cleaned)
    }
}

struct GlassTextField: View {
    
    var title: String
    var required: Bool = false
    var placeholder: String = ""
    var isNumeric: Bool = false
    var maxLength: Int? = nil
    
    @Binding var text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            
            HStack(spacing: 2) {
                Text(title)
                    .foregroundColor(.white.opacity(0.85))
                    .font(.system(size: 13))
                
                if required {
                    Text("*")
                        .foregroundColor(.red)
                }
            }
            
            TextField(placeholder, text: $text)
                .keyboardType(isNumeric ? .numberPad : .default)
                .onChange(of: text) { newValue in
                    
                    var filtered = newValue
                    
                    // Allow only digits if numeric
                    if isNumeric {
                        filtered = newValue.filter { $0.isNumber }
                    }
                    
                    // Limit length
                    if let maxLength = maxLength, filtered.count > maxLength {
                        filtered = String(filtered.prefix(maxLength))
                    }
                    
                    text = filtered
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.08))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.35), lineWidth: 1)
                )
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
    }
}
struct GlassDropdown: View {
    
    var title: String
    var required: Bool = false
    var options: [String]
    
    @Binding var selectedValue: String
    @State private var showSheet = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            
            HStack(spacing: 2) {
                Text(title)
                    .foregroundColor(.white.opacity(0.85))
                    .font(.system(size: 13))
                
                if required {
                    Text("*")
                        .foregroundColor(.red)
                }
            }
            
            Button {
                showSheet = true
            } label: {
                HStack {
                    Text(selectedValue.isEmpty ? "Select" : selectedValue)
                        .foregroundColor(selectedValue.isEmpty ? .white.opacity(0.6) : .white)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.08))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.35), lineWidth: 1)
                )
            }
        }
        .sheet(isPresented: $showSheet) {
            BottomSheetPicker(
                title: title,
                options: options,
                selectedValue: $selectedValue
            )
//            .presentationDetents([.medium])
        }
    }
}

struct BottomSheetPicker: View {
    
    var title: String
    var options: [String]
    
    @Binding var selectedValue: String
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            List(options, id: \.self) { option in
                Button {
                    selectedValue = option
                    dismiss()   // 👈 auto close
                } label: {
                    HStack {
                        Text(option)
                        
                        Spacer()
                        
                       
                    }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
// MARK: Keyboard Observer
extension SignUpView {
    
    func addKeyboardObservers() {
        NotificationCenter.default.addObserver(
            forName: UIResponder.keyboardWillShowNotification,
            object: nil,
            queue: .main
        ) { notification in
            
            if let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
                keyboardHeight = frame.height
            }
        }
        
        NotificationCenter.default.addObserver(
            forName: UIResponder.keyboardWillHideNotification,
            object: nil,
            queue: .main
        ) { _ in
            keyboardHeight = 0
        }
    }
}

struct SocialButton: View {
    
    var icon: String
    
    var body: some View {
        RoundedRectangle(cornerRadius: 14)
            .fill(Color.white.opacity(0.08))
            .overlay(
                Image(systemName: icon)
                    .foregroundColor(.white)
                    .font(.system(size: 22))
            )
            .frame(width: 60, height: 60)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
            )
    }
}

