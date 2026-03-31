# Merge Melons 🍉

A physics-based puzzle game built with Flutter, inspired by the popular Suika/Watermelon game. Drop fruits, merge them into larger types, and aim for the highest score!

## 🎮 Game Features

- **Physics-based gameplay**: Realistic gravity and collision detection
- **Merge mechanics**: Combine two identical fruits to create the next type
- **Progressive scoring**: Earn more points for larger fruit combinations
- **11 fruit types**: From cherry to watermelon
- **High score tracking**: Local leaderboards and statistics
- **AdMob integration**: Banner and interstitial ads for monetization
- **Responsive design**: Optimized for various screen sizes
- **Cross-platform**: Runs on both Android and iOS

## 🏗️ Architecture

This project follows a clean, scalable architecture:

- **MVVM Pattern**: Clear separation between UI, business logic, and data
- **Riverpod**: Efficient state management with reactive programming
- **Repository Pattern**: Data persistence layer with SharedPreferences
- **Service Layer**: Physics calculations, advertising, and utilities

### Project Structure
```
lib/
├── constants/          # Game constants and configuration
├── data/              # Data services and repositories
├── models/            # Data models with JSON serialization
├── services/          # Business logic services (physics, ads)
├── viewmodels/        # State management and game logic
├── views/            # Screen widgets and navigation
├── widgets/          # Reusable UI components
└── utils/            # Helper functions and utilities
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.5.3 or higher)
- Dart SDK
- Android Studio / VS Code
- iOS development tools (for iOS deployment)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd merge_melons
```

2. Install dependencies:
```bash
flutter pub get
```

3. Generate code (for JSON serialization):
```bash
flutter packages pub run build_runner build
```

4. Run the app:
```bash
flutter run
```

## 📱 Platform Configuration

### Android
- Minimum SDK: 21 (Android 5.0)
- Target SDK: 34
- AdMob configured in `android/app/src/main/AndroidManifest.xml`
- Internet permissions included for ads

### iOS
- Minimum iOS version: 12.0
- AdMob App ID configured in `ios/Runner/Info.plist`
- Portrait orientation enforced

## 🎯 Game Mechanics

### Core Gameplay
1. **Drop**: Tap to drop the next fruit at your chosen position
2. **Merge**: When two identical fruits touch, they merge into the next type
3. **Score**: Earn points based on the fruit type created through merging
4. **Game Over**: When fruits stack above the danger line

### Fruit Evolution Chain
```
Cherry → Strawberry → Grape → Orange → Persimmon → Apple → Pear → Peach → Pineapple → Melon → Watermelon
```

### Scoring System
- Each fruit type has a base point value
- Larger fruits are worth exponentially more points
- Strategy involves planning merges for maximum efficiency

## 🛠️ Development

### Key Dependencies
- `flutter_riverpod`: State management
- `shared_preferences`: Local data persistence
- `google_mobile_ads`: AdMob integration
- `flutter_screenutil`: Responsive UI design
- `json_annotation`: Model serialization

### Building for Release

#### Android (APK)
```bash
flutter build apk --release
```

#### Android (App Bundle)
```bash
flutter build appbundle --release
```

#### iOS
```bash
flutter build ios --release
```

## 🎨 UI/UX Design

- **Material Design 3**: Modern, consistent UI components
- **Responsive Layout**: Adapts to different screen sizes
- **Smooth Animations**: 60 FPS gameplay with optimized rendering
- **Accessibility**: Semantic labels and screen reader support
- **Color Scheme**: Vibrant, fruit-themed color palette

## 📊 Performance Optimizations

- **Efficient Physics**: Frame-independent calculations
- **Object Pooling**: Reuse of game objects where possible
- **Optimized Rendering**: Minimal widget rebuilds
- **Memory Management**: Proper disposal of resources
- **Battery Optimization**: Pause game when app is backgrounded

## 🚧 Future Enhancements

- [ ] Power-ups and special abilities
- [ ] Online leaderboards and achievements
- [ ] Social sharing features
- [ ] Additional game modes
- [ ] Sound effects and background music
- [ ] Particle effects for merges
- [ ] Theme customization options

## 🐛 Known Issues

- None currently reported

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👥 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📞 Support

For support, please open an issue on GitHub or contact the development team.

---

**Made with ❤️ using Flutter**
