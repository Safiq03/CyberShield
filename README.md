Overview
CyberShield is an offline-first iOS security awareness and protection app. Its primary goal is to help users identify potential digital threats—such as phishing links, weak passwords, and scam messages—entirely on-device to ensure maximum privacy. It is built using modern Apple technologies: SwiftUI, Combine, and Core Data, following an MVVM (Model-View-ViewModel) architectural pattern.

1. App Launch & Security (The Entry Flow)
When the user launches the app, the flow relies on ContentView.swift:

Onboarding: If it's a new user (isOnboardingDone is false), they are shown an onboarding screen.
Biometric Authentication: If returning, the app forces the user to authenticate via Face ID or Touch ID using SecurityService.swift (via LAContext). The app remains completely locked until the system verifies the user's biometric identity, ensuring sensitive scan histories are protected.
Main Navigation: Once unlocked, the user is presented with a Tab Bar containing a Dashboard, History, and Settings.

2. Core Detection Engine (DetectionService.swift)
This is the brain of the app. All security analyses are processed locally using rule-based scoring (0-100 risk scores) without sending data to external servers. It has three main modules:

A. URL Scanner
Extracts a provided URL and evaluates it against several risk factors:

HTTPS Check: Flags connections that are unencrypted.
Brand Spoofing: Checks if trusted brand keywords (like Paypal, Google, Apple, Amazon, Bank) are used in deceptive or unusual domains (e.g., paypal-security-update.xyz).
Homograph Attacks (Punycode): Checks for xn-- in the host, indicating a malicious attempt to mimic a real domain using similar-looking foreign characters.
Shorteners & Length: Flags extremely long URLs or known link shorteners (like bit.ly or tinyurl.com) which are often used to hide the final destination.
B. Password Strength Evaluator
Takes a user's password and checks its cryptographic strength:

Points are given based on length (under 8 chars is weak, 12+ is strong).
Uses Regular Expressions to ensure a mix of uppercase, lowercase, digits, and special character symbols.
It generates actionable feedback (e.g., "Increase password length to at least 12 characters", "Add numbers").
C. Text & Scam Message Scanner
Analyzes SMS or chat text to identify phishing or scam attempts using keyword heuristic rules:

Urgency: Looks for panic-inducing words like "act now", "suspended", "immediately", or "verify your account".
Financial Lures: Flags words related to surprise money (e.g., "prize", "refund", "lottery", "gift card").
Data Harvesting: Flags requests for sensitive data (SSN, OTP, pin, credit card password).

3. Image Scanning via OCR (ScreenshotViewModel.swift)
One of the app's advanced feature is allowing users to upload screenshots of suspicious emails or messages.

When a screenshot is provided, ScreenshotViewModel works with an OCRService (Optical Character Recognition) to extract text from the image.
Once text is identified, it passes the raw text to the Text & Scam Message Scanner (DetectionService) to generate a risk report.

4. History Logging & Persistence (Persistence.swift)
The app utilizes Core Data (PersistenceController) offline database for memory management.

Every time a user scans a URL, text, password, or screenshot, a ScanHistory object is created and saved to the device locally.
The log contains the timestamp, type of scan, what the outcome was (Safe, Suspicious, Dangerous), the risk score, and detailed reasons explaining exactly why it was flagged.
This data is fed directly into the History tab in the main layout.

5. Privacy First
As proven in SettingsView, the app strictly operates offline. Rather than relying on cloud-based AI to analyze passwords or screenshots, the rule-based detection engine and Vision OCR run entirely natively on the iPhone hardware. This ensures zero risk of sensitive passwords or personal messages leaking to server endpoints.


This App Was Fully Developed by me with my knowledge. My name is Safiq and i m a Professional app developer
