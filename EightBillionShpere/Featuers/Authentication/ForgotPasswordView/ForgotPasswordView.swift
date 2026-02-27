import SwiftUI

struct ForgotPasswordView: View {
    
    @State private var input = ""
    @State private var showOTPSection = false
    
    @State private var otp: [String] = Array(repeating: "", count: 6)
    @FocusState private var focusedIndex: Int?
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    @State private var timerCount = 59
    @State private var timerRunning = false
    @State private var timer: Timer?
    
    var body: some View {
        ZStack {
            
            Image("Bg1")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                
                cardView
                
                Spacer()
                
                termsView
                    .padding(.bottom, 100)
            }
            .padding(.horizontal, 20)
        }
    }
    
    // MARK: Card View
    var cardView: some View {
        VStack(alignment: .leading, spacing: 16) {
            
            Image("forgotPasswordText")
                .resizable()
                .scaledToFit()
                .padding(.top, 10)
            
            Text("Enter Mobile Number or Email id")
                .foregroundColor(.white)
                .font(.appSemiBold(14))
            
            // Input Field
            HStack {
                Image(systemName: "person")
                    .foregroundColor(.white.opacity(0.7))
                
                TextField("Enter email or phone", text: $input)
                    .foregroundColor(.white)
                    .autocapitalization(.none)
                    .disabled(showOTPSection)
            }
            .padding()
            .background(Color.white.opacity(showOTPSection ? 0.05 : 0.08))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.4), lineWidth: 1)
            )
            .cornerRadius(12)
            
            // OTP Section
            if showOTPSection {
                
                Text("Enter OTP")
                    .foregroundColor(.white)
                    .font(.appSemiBold(14))
                
                HStack(spacing: 12) {
                    ForEach(0..<6) { index in
                        OTPDigitField(
                            text: $otp[index],
                            index: index,
                            otp: $otp,
                            focusedIndex: $focusedIndex
                        )
                    }
                }
                
                HStack(alignment: .center) {
                    Text("Didn’t receive code?")
                        .foregroundColor(.white.opacity(0.8))
                        .font(.system(size: 13))
                    
//                    Spacer()
                    
                    if timerRunning {
                        Text("Resend in \(timerCount)s")
                            .foregroundColor(.gray)
                            .font(.system(size: 13))
                    } else {
                        Button("Resend OTP") {
                            resendOTP()
                        }
                        .foregroundColor(.white)
                        .font(.system(size: 13))
                    }
                }
            }
            
            Button(action: {
                handleNext()
            }) {
                Text(showOTPSection ? "Verify OTP" : "Next")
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
            
        }
        .padding(25)
        .background(
            Image("createPasswordFeildsBg")
                .resizable()
                .scaledToFill()
        )
        .clipShape(RoundedRectangle(cornerRadius: 30))
        .overlay(
            RoundedRectangle(cornerRadius: 30)
                .stroke(Color.white.opacity(0.3), lineWidth: 1)
        )
    }
    
    // MARK: Terms View
    var termsView: some View {
        VStack(spacing: 0) {
            Text("By using Billion sphere, you agree to the")
                .foregroundColor(.white)
                .font(.appRegular(14))
            
            HStack {
                Text("Terms")
                    .foregroundColor(.white)
                Text("and")
                    .foregroundColor(.white)
                Text("Privacy Policy")
                    .foregroundColor(.white)
            }
        }
    }
    
    // MARK: Actions
    
    func handleNext() {
        
        if !showOTPSection {
            
            if input.trimmingCharacters(in: .whitespaces).isEmpty {
                showError("Please enter email or mobile number.")
                return
            }
            
            showOTPSection = true
            startTimer()
            
        } else {
            
            let enteredOTP = otp.joined()
            
            if enteredOTP.count != 6 {
                showError("Please enter valid 6-digit OTP.")
                return
            }
            
            print("OTP Verified ✅")
        }
    }
    
    func resendOTP() {
        startTimer()
        print("OTP Resent")
    }
    
    func startTimer() {
        timerCount = 59
        timerRunning = true
        
        timer?.invalidate()
        
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if timerCount > 0 {
                timerCount -= 1
            } else {
                timerRunning = false
                timer?.invalidate()
            }
        }
    }
    
    func showError(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}


// MARK: OTP TextField
struct OTPDigitField: View {
    
    @Binding var text: String
    var index: Int
    @Binding var otp: [String]
    @FocusState.Binding var focusedIndex: Int?
    
    var body: some View {
        TextField("", text: $text)
            .keyboardType(.numberPad)
            .multilineTextAlignment(.center)
            .frame(width: 45, height: 50)
            .background(Color.white.opacity(0.08))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white.opacity(0.4), lineWidth: 1)
            )
            .foregroundColor(.white)
            .focused($focusedIndex, equals: index)
            .onChange(of: text) { newValue in
                
                // Only digits allowed
                let filtered = newValue.filter { $0.isNumber }
                
                // Handle paste (multiple characters)
                if filtered.count > 1 {
                    let digits = Array(filtered.prefix(6))
                    
                    for i in 0..<digits.count {
                        if index + i < otp.count {
                            otp[index + i] = String(digits[i])
                        }
                    }
                    
                    focusedIndex = min(index + digits.count, 5)
                    return
                }
                
                // Normal typing
                if filtered.count == 1 {
                    text = filtered
                    if index < 5 {
                        focusedIndex = index + 1
                    }
                }
                
                // Backspace handling
                if filtered.isEmpty {
                    text = ""
                    if index > 0 {
                        focusedIndex = index - 1
                    }
                }
            }
    }
}

