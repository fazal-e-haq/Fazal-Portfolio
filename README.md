# ✏️ Fazal-e-Haq — Flutter Developer

[![Live Portfolio](https://img.shields.io/badge/Live_Portfolio-fazal--portfolio.web.app-2B2D42?style=for-the-badge&logo=google-chrome&logoColor=FDF0D5)](https://fazal-portfolio.web.app/)
[![Flutter](https://img.shields.io/badge/Flutter-Android_|_iOS_|_Web-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Hire on Freelancer](https://img.shields.io/badge/Hire_Me-Freelancer.com-29B2FE?style=for-the-badge&logo=freelancer&logoColor=white)](https://www.freelancer.com/u/FazalehaqDev)

---

## 👨‍💻 About Me

Hi! I am **Fazal-e-Haq**, a passionate **Flutter Developer** focused on crafting high-performance, clean, and scalable applications across **Android**, **iOS**, and **Web**.

### 🛠️ Skills & Tech Stack
- **Core:** Flutter, Dart
- **Platforms:** Android, iOS, Web
- **State Management:** GetX
- **Backend & Cloud:** Firebase (Auth, Firestore, Cloud Functions, Hosting)
- **APIs & Storage:** RESTful APIs, Offline-First Local Databases (Isar, Hive, SQLite)
- **Tools & Workflow:** Git, GitHub, Postman, CI/CD

---

## 📬 Contact Me

Feel free to reach out for freelance projects, mobile app development, or collaborations:

- 💼 **Freelancer:** [freelancer.com/u/FazalehaqDev](https://www.freelancer.com/u/FazalehaqDev)
- 🐙 **GitHub:** [github.com/fazal-e-haq](https://github.com/fazal-e-haq)
- 🔗 **LinkedIn:** [linkedin.com/in/fazal-e-haq3](https://www.linkedin.com/in/fazal-e-haq3)
- 📸 **Instagram:** [instagram.com/fazalehaq.dev](https://www.instagram.com/fazalehaq.dev/)
- 📧 **Email:** [fazalehaq37405@gmail.com](mailto:fazalehaq37405@gmail.com)
- 📄 **Resume:** [Download Resume PDF](https://fazal-portfolio.web.app/Fazal-Resume.pdf)

---

## 🎨 About This Portfolio

A handcrafted personal portfolio website with a unique **Pencil Sketch & Hand-Drawn Brutalism** paper theme (`#FDF0D5`), custom procedural ink outlines, and `Patrick Hand` handwriting typography.

### ⚡ Portfolio Tech Stack
- **Framework:** Flutter Web (3.50 / Dart 3.14)
- **State Management:** GetX
- **Theme:** Pencil Sketch & Hand-Drawn Brutalism (Zero digital shadows, organic double-pencil outlines)
- **Hosting & Analytics:** Firebase Hosting and Google Analytics 4

### What's inside
- A pencil-sketch hero that presents the offer and work links immediately.
- Scroll-linked portrait and project motion with a reduced-motion path; the About illustration animates only on interaction.
- A readable HTML homepage that stays available until Flutter paints. Project case studies work without JavaScript at `/projects/cutcount` and `/projects/copyflutter`.
- Firebase Hosting clean URLs, a canonical sitemap and a real missing-page response. The contact form opens an email draft without clearing text.

---

## 🚀 Run Locally

```bash
# 1. Clone repository
git clone https://github.com/fazal-e-haq/Fazal-Portfolio.git
cd Fazal-Portfolio

# 2. Get packages
flutter pub get

# 3. Run on Chrome
flutter run -d chrome
```

## Validate before publishing

Use Flutter 3.50.3 (Dart 3.14.3), the same SDK pinned in CI. For the full routing
check, serve the release build with Firebase Hosting Emulator; a Flutter
development server does not implement the Firebase routing configuration.

```bash
flutter pub get
flutter analyze --no-fatal-infos
flutter test
node --test test/web_delivery_test.cjs
flutter build web --release --wasm --no-web-resources-cdn
firebase emulators:start --only hosting
```

This builds both WebAssembly (Skwasm) and JavaScript (CanvasKit). A
supported Chromium-based browser uses WebAssembly by default; Flutter
automatically serves the JavaScript build to unsupported browsers, and to
Safari/Firefox with Flutter's default allowlist. Renderer assets are served
from the portfolio's own origin. The current Hosting configuration does not
enable cross-origin isolation, so Skwasm runs single-threaded.

Check the home and both case studies, reload with JavaScript disabled, and
confirm an unknown URL returns HTTP 404. A same-repository GitHub PR triggers
a Firebase preview; pushing to `main` triggers live deployment.

---

<div align="center">
  <sub>Built with ✏️ & Flutter by <strong>Fazal-e-Haq</strong></sub>
</div>
