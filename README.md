# 🕵️‍♂️ SlackWatch

**SlackWatch** is a clever macOS menu-bar application built with Flutter that monitors your activity. If it detects you've been idle for too long, it "punishes" you by launching a random YouTube video from your curated list or playing a custom alert sound. 

Perfect for keeping yourself focused or just having some fun with your productivity habits.

---

## 🚀 Getting Started

Follow these instructions to get the project up and running in your local Flutter environment.

### Prerequisites

*   **Flutter SDK**: [Install Flutter](https://docs.flutter.dev/get-started/install) (version 3.11.0 or higher recommended).
*   **macOS**: This app is specifically designed and optimized for macOS as a menu-bar app.
*   **Xcode**: Required for building and running the macOS application.

### Installation

1.  **Clone the repository**:
    ```bash
    git clone <your-repository-url>
    cd slackwatch
    ```

2.  **Install dependencies**:
    ```bash
    flutter pub get
    ```

3.  **Run the application**:
    ```bash
    flutter run -d macos
    ```

---

## 🛠 Features & How to Use

### 1. The Menu Bar App
SlackWatch runs exclusively in your macOS menu bar. You won't see it in your Dock. 
- **Left-click** the 👀 icon to quickly show/hide the Settings window.
- **Right-click** the icon to access the full context menu (Open Settings, Test Now, Quit).

### 2. Idle Detection
The app monitors your system-level inactivity. 
- You can set the idle threshold (e.g., 1m, 5m, 10m, 30m).
- Once the timer hits your threshold, the "Trigger" occurs.

### 3. YouTube Distractions
Add URLs of videos that should play when you slack off.
- Paste a YouTube URL in the settings and click **Add**.
- If you have internet access when triggered, one of these videos will launch in your default browser.

### 4. Custom Sound Fallback
No internet? No problem. 
- Click the **🔊 icon** in the "Sound Fallback" section to upload your own personal audio file (`.mp3`, `.wav`, etc.).
- This sound will play if you're idle and have no internet or no URLs set.
- You can reset to the default sound anytime using the 'x' button.

---

## 📂 Project Structure

- `lib/main.dart`: App entry point and window/tray initialization.
- `lib/app_states.dart`: Central state management and persistence.
- `lib/idle_detector_service.dart`: Logic for monitoring macOS idle time.
- `lib/tray_manager_service.dart`: Handles menu bar icon and context menus.
- `lib/settings_screen.dart`: The main UI for configuration.
- `lib/audio_service.dart`: Handles local and custom audio playback.

---

## To install this app below is the command
Right-click → Open → "Open Anyway"
# or via Terminal:
xattr -cr /Applications/slackwatch.app

## 📝 Note on Development
Since this is a menu-bar app (`LSUIElement: true`), you might see a "Failed to foreground app" message when running via terminal. This is normal behavior for background-only apps on macOS and can be safely ignored.

---

Happy focusing! 🎯
