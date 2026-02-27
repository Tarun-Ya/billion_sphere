import SwiftUI

struct LoginView: View {
    @EnvironmentObject var router: AppIntentRouter
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var keyboardHeight: CGFloat = 0
    
    var body: some View {
        ZStack {
            
            // Background
            Image("loginBg")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                
                loginCard
                    .offset(y: -keyboardHeight / 2)   // 👈 KEY FIX
                    .animation(.easeOut(duration: 0.25), value: keyboardHeight)
                
                Spacer()
                VStack(spacing: 0) {
                            
                            Text("By using Billion sphere, you agree to the ")
                                .foregroundColor(.white)
                                .font(.appRegular(14))
                    HStack {
                        Text("Terms")
                            .foregroundColor(.white)
                            .font(.appSemiBold(14))
                            .onTapGesture {
                                print("termss")
                            }
                        Text("and")
                            .foregroundColor(.white)
                            .font(.appRegular(14))
                        
                        Text("Privacy Policy")
                            .foregroundColor(.white)
                            .font(.appSemiBold(14))
                            .onTapGesture {
                                print("privacy policy")
                            }
                    }
                        }
                .padding(.bottom,100)
            }
            .padding(.horizontal, 20)
        }
        .ignoresSafeArea(.keyboard) // important
        .onAppear {
            addKeyboardObservers()
        }
    }
    
    var loginCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            Image("loginText")
                .resizable()
                .scaledToFit()
                .padding(.top, 10)
            Text("Enter Mobile number or Email*")
                .font(.appSemiBold(14))
                .foregroundColor(.white)
                .padding(.top, 5)
            
            HStack {
                Image("personIcon")
                
                TextField("Enter email or mobile", text: $email)
                    .foregroundColor(.white)
                    .onChange(of: email) { newValue in
                           email = newValue.trimmingCharacters(in: .whitespaces)
                       }
            }
            .padding()
            .background(Color.white.opacity(0.08)) // slightly reduced for better contrast
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.5), lineWidth: 1) // 👈 thin light border
            )
            .cornerRadius(12)
            Text("Password*")
                .font(.appSemiBold(14))
                .foregroundColor(.white)
                .padding(.top, 5)
            // Password
            HStack {
                Image("keyIcon")
                    .foregroundColor(.white.opacity(0.7))
                
                if showPassword {
                    TextField("Password", text: $password)
                        .foregroundColor(.white)
                        .onChange(of: password) { newValue in
                                password = newValue.trimmingCharacters(in: .whitespaces)
                            }
                } else {
                    SecureField("Password", text: $password)
                        .foregroundColor(.white)
                        .onChange(of: password) { newValue in
                                password = newValue.trimmingCharacters(in: .whitespaces)
                            }
                }
                
                Button {
                    showPassword.toggle()
                } label: {
                    Image(showPassword ? "eyeClosed" : "eyeClosed")
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            .padding()
            .background(Color.white.opacity(0.08))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.5), lineWidth: 1)
            )
            .cornerRadius(12)
            HStack {
                                      Spacer()
                                      Text("Forgot Password?")
                    .foregroundColor(.white)
                    .font(.appSemiBold(14))
                                          .onTapGesture {
                                              router.navigate(to: .forgotPasword)
                                              print("Forgot password tapped")
                                          }
                                  }
            Button(action: {
                dismissKeyboard()
                validateAndLogin()
            }) {
                Text("SignIn")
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
                Button("OK", role: .cancel) { }
            }
           
        }
        .padding(25)
        .background(
            Image("LoginFeildsBg")
                .resizable()
                .scaledToFill()
        )
        
    }
    func validateAndLogin() {
        
        let trimmedInput = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedInput.isEmpty {
            showError("Please enter email or mobile number.")
            return
        }
        
        if trimmedPassword.isEmpty {
            showError("Please enter password.")
            return
        }
        
        // 🔍 Check if email
        if trimmedInput.contains("@") {
            if !isValidEmail(trimmedInput) {
                showError("Please enter a valid email address.")
                return
            }
        }
        // 📱 Otherwise treat as phone number
        else {
            if !isValidIndianPhone(trimmedInput) {
                showError("Please enter a valid Indian mobile number.")
                return
            }
        }
        
        // Password check
        if trimmedPassword.count < 6 {
            showError("Password must be at least 6 characters.")
            return
        }
        
        print("Login Successful")
    }
    func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        let predicate = NSPredicate(format: "SELF MATCHES %@", emailRegEx)
        return predicate.evaluate(with: email)
    }
    func isValidIndianPhone(_ phone: String) -> Bool {
        
        let cleanedPhone = phone.filter { $0.isNumber }
        
        let phoneRegex = "^[6-9]\\d{9}$"
        let predicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        
        return predicate.evaluate(with: cleanedPhone)
    }
    func showError(_ message: String) {
        alertMessage = message
        showAlert = true
    }
    func dismissKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }
}

// MARK: Keyboard Observer
extension LoginView {
    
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
