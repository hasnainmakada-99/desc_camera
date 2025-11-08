# Desc Camera 📸

A feature-rich Flutter camera app that lets you capture photos and add descriptive notes directly onto the images. Perfect for taking quick notes, documenting items, or annotating visual information on the go.

## ✨ Features

### 📷 Camera Controls
- **Live Camera Preview** - Real-time camera feed with smooth performance
- **Front & Back Camera** - Seamlessly switch between cameras with one tap
- **Tap to Focus** - Tap anywhere on the preview to focus on specific areas
- **Double-tap to Reset Focus** - Quickly reset to auto-focus mode
- **Flash Control** - Toggle flash on/off for low-light conditions
- **High-Resolution Capture** - Maximum resolution photos with JPEG compression

### 📝 Note Annotation
- **Add Notes After Capture** - Camera stays active while you add notes
- **Rich Text Overlay** - Notes are beautifully rendered on images with:
  - Semi-transparent background for readability
  - Automatic text wrapping
  - Centered positioning at the bottom
  - White text with shadow for visibility
- **Smart File Naming** - Files are named using your note + timestamp
  - Example: `meeting_notes_20251108_143052.jpg`

### 🖼️ Gallery & Management
- **Recent Captures Gallery** - Horizontal scrollable list of recent photos
- **Timestamp Display** - Shows relative time (e.g., "2m ago", "5h ago")
- **Full-Screen Preview** - Tap any photo to view in full screen with:
  - Pinch to zoom (0.5x - 4x)
  - Pan and explore
  - Photo metadata overlay
- **Local Storage** - All photos stored in app documents directory
- **Persistent History** - Photos reload when you restart the app

### 🎨 User Experience
- **Material Design 3** - Modern, clean interface
- **Intuitive Controls** - Easy-to-use camera interface
- **Permission Handling** - Graceful camera permission requests
- **Error Recovery** - Built-in error handling with retry options
- **Loading States** - Visual feedback during operations
- **Responsive Layout** - Adapts to different screen sizes

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.9.2 or higher)
- Dart SDK (3.9.2 or higher)
- Android Studio / Xcode for mobile development
- A physical device (camera not available in emulators)

### Installation

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd desc_camera
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run on device**
   ```bash
   flutter run
   ```

### Permissions

The app automatically requests camera permissions on first launch.

**Android** - Already configured in `AndroidManifest.xml`:
- `CAMERA` permission
- Camera hardware feature

**iOS** - Already configured in `Info.plist`:
- `NSCameraUsageDescription`
- `NSPhotoLibraryAddUsageDescription`

## 📱 How to Use

1. **Launch the App** - Grant camera permission when prompted
2. **Tap Shutter Button** - Large circular button at the bottom
3. **Add Note** - Dialog appears immediately (camera stays active!)
4. **View Photos** - Scroll through recent captures at the bottom
5. **Preview** - Tap any photo to view full-screen
6. **Switch Camera** - Use the camera icon in the app bar
7. **Toggle Flash** - Use the flash icon in the app bar
8. **Tap to Focus** - Tap anywhere on preview to focus
9. **Double-tap** - Reset to auto-focus mode

## 🛠️ Technical Details

### Dependencies
- `camera: ^0.10.5+9` - Camera access and control
- `image: ^4.2.2` - Image processing and manipulation
- `path_provider: ^2.1.3` - Access to device file system
- `permission_handler: ^11.3.1` - Runtime permission handling
- `path: ^1.9.0` - File path manipulation

### Architecture
- **State Management** - StatefulWidget with lifecycle management
- **Image Processing** - Canvas-based text rendering with Flutter UI
- **File Storage** - Local app documents directory
- **Async Operations** - Proper Future handling with error recovery

### Image Processing Pipeline
1. Capture photo with Camera controller
2. Load image into Flutter UI codec
3. Draw image onto Canvas
4. Render text overlay with TextPainter
5. Convert to PNG, then encode to JPEG
6. Apply EXIF orientation correction
7. Save with note-based filename

## 📂 Project Structure

```
lib/
  └── main.dart              # Main app with all functionality
android/
  └── app/src/main/
      └── AndroidManifest.xml  # Android permissions
ios/
  └── Runner/
      └── Info.plist          # iOS permissions
```

## 🎯 Future Enhancements

- [ ] Pinch-to-zoom during capture
- [ ] Grid overlay for composition
- [ ] Photo editing (crop, rotate, filters)
- [ ] Search and filter notes
- [ ] Export/Share functionality
- [ ] Cloud backup integration
- [ ] OCR text recognition
- [ ] Voice-to-text for notes

## 🐛 Troubleshooting

**Camera not working?**
- Ensure you're running on a physical device
- Check camera permissions in device settings
- Restart the app after granting permissions

**Photos not saving?**
- Check storage permissions
- Ensure device has sufficient storage space
- View storage location: Tap folder icon in app bar

**Flash not working?**
- Some devices don't support flash
- Try switching to back camera (flash usually unavailable on front)

## 📄 License

This project is available for personal use.

## 🙏 Acknowledgments

- Flutter team for excellent camera plugin
- Material Design for UI/UX guidelines
- Image package contributors for processing tools

---

**Made with ❤️ using Flutter**
