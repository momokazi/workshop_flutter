# Workshop Flutter - Cloud Drive Documentation

## 📋 Table of Contents

- [Project Overview](#project-overview)
- [Features](#features)
- [Technology Stack](#technology-stack)
- [Project Structure](#project-structure)
- [Setup Instructions](#setup-instructions)
- [Architecture](#architecture)
- [Code Explanation](#code-explanation)
- [API Documentation](#api-documentation)
- [How It Works](#how-it-works)
- [Troubleshooting](#troubleshooting)
- [Future Enhancements](#future-enhancements)

---

## 🎯 Project Overview

**Workshop Flutter** is a mobile cloud drive application built with Flutter that allows users to:
- Upload files from their device to a cloud server
- View uploaded files in a responsive grid layout
- Preview images directly in the app
- Delete files with a single tap
- Track file sizes and metadata

The app communicates with a Node.js backend server running on `http://192.168.9.107:3000` using RESTful API endpoints.

---

## ✨ Features

### Core Functionality
- **File Upload**: Pick any file from device storage and upload to server
- **File Listing**: Display all uploaded files in a 2-column grid
- **Image Preview**: Automatically display thumbnails for image files
- **File Deletion**: Remove files with optimistic UI updates
- **Refresh**: Manual refresh button to sync with server
- **Loading States**: Visual feedback during data operations
- **Error Handling**: User-friendly error messages via SnackBars

### User Experience
- Responsive grid layout that adapts to different screen sizes
- Floating Action Button for quick file uploads
- File size display in KB format
- Empty state message when no files exist
- Loading spinner during network operations

---

## 🛠 Technology Stack

### Frontend (Flutter)
| Package | Version | Purpose |
|---------|---------|---------|
| Flutter SDK | 3.9.2+ | Cross-platform mobile framework |
| dio | ^5.9.0 | HTTP client for API requests |
| file_picker | ^10.3.7 | Native file selection |
| cupertino_icons | ^1.0.8 | iOS-style icons |

### Backend Requirements
- Node.js server running on port 3000
- Endpoints: `/files` (GET), `/upload` (POST), `/files/:filename` (DELETE)
- File storage in `/uploads` directory

---

## 📁 Project Structure

```
workshop_flutter/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── screen.dart                  # Main Cloud Drive UI
│   ├── models/
│   │   └── file_model.dart          # File data model
│   └── services/
│       └── api_service.dart         # API communication layer
├── pubspec.yaml                     # Project dependencies
└── README.md                        # Basic project info
```

### File Breakdown

#### **Core Files**
- **main.dart**: Initializes the app and sets up Material Design theme
- **screen.dart**: Contains the main UI and business logic
- **file_model.dart**: Defines the data structure for files
- **api_service.dart**: Handles all HTTP requests to the backend

---

## 🚀 Setup Instructions

### Prerequisites
1. **Flutter SDK** (version 3.9.2 or higher)
   ```bash
   flutter --version
   ```

2. **Backend Server** running on `http://192.168.9.107:3000`
   - Must have `/files`, `/upload`, and `/files/:filename` endpoints
   - Must serve files from `/uploads` directory

### Installation Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd workshop_flutter
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure backend URL**
   - Open `lib/services/api_service.dart`
   - Update line 10 with your server's IP:
   ```dart
   final String baseUrl = 'http://YOUR_IP_ADDRESS:3000';
   ```
   
   > **Note**: 
   > - For Android emulator: Use `10.0.2.2` to access host machine
   > - For physical device: Use your laptop's local IP (e.g., `192.168.1.100`)

4. **Run the app**
   ```bash
   flutter run
   ```

---

## 🏗 Architecture

### Design Pattern
The app follows a **layered architecture** pattern:

```mermaid
graph TD
    A[UI Layer - screen.dart] --> B[Service Layer - api_service.dart]
    B --> C[Backend API]
    A --> D[Model Layer - file_model.dart]
    C --> D
```

### Data Flow

#### GET Files (Fetch)
```mermaid
sequenceDiagram
    participant UI as CloudDriveScreen
    participant API as ApiService
    participant Server as Backend Server
    
    UI->>UI: initState() called
    UI->>UI: refreshFiles()
    UI->>API: getFiles()
    API->>Server: GET /files
    Server-->>API: JSON response
    API->>API: Parse JSON to List<FileModel>
    API-->>UI: Return file list
    UI->>UI: setState() - Update UI
```

#### POST File (Upload)
```mermaid
sequenceDiagram
    participant User
    participant UI as CloudDriveScreen
    participant FP as FilePicker
    participant API as ApiService
    participant Server as Backend Server
    
    User->>UI: Tap Upload FAB
    UI->>FP: pickFiles()
    FP-->>UI: Selected file
    UI->>API: uploadFile(file)
    API->>Server: POST /upload (FormData)
    Server-->>API: Success
    API-->>UI: Success
    UI->>API: getFiles() [Refresh]
    API-->>UI: Updated file list
    UI->>UI: setState() - Update UI
```

#### DELETE File
```mermaid
sequenceDiagram
    participant User
    participant UI as CloudDriveScreen
    participant API as ApiService
    participant Server as Backend Server
    
    User->>UI: Tap Delete Icon
    UI->>UI: Optimistic update (remove from list)
    UI->>API: deleteFile(filename)
    API->>Server: DELETE /files/:filename
    Server-->>API: Success
    API-->>UI: Success
    Note over UI: File already removed from UI
    
    alt Server Error
        Server-->>API: Error
        API-->>UI: Error
        UI->>API: getFiles() [Revert]
        API-->>UI: Current file list
        UI->>UI: setState() - Restore UI
    end
```

---

## 💻 Code Explanation

### 1. **main.dart** - Application Entry Point

```dart
void main() {
  runApp(const MyApp());
}
```
- **Purpose**: Entry point of the Flutter application
- **Flow**: Launches `MyApp` widget as the root

```dart
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cloud Drive',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const CloudDriveScreen(),
    );
  }
}
```
- **StatelessWidget**: Doesn't maintain any mutable state
- **MaterialApp**: Configures Material Design theming
- **debugShowCheckedModeBanner: false**: Hides the debug banner
- **home**: Sets `CloudDriveScreen` as the initial route

---

### 2. **screen.dart** - Main UI and Business Logic

#### State Management
```dart
class _CloudDriveScreenState extends State<CloudDriveScreen> {
  final ApiService apiService = ApiService();
  List<FileModel> files = [];
  bool isLoading = true;
```
- **apiService**: Singleton instance for API calls
- **files**: Reactive list that triggers UI updates when changed
- **isLoading**: Controls loading spinner visibility

#### Lifecycle Method
```dart
@override
void initState() {
  super.initState();
  refreshFiles();
}
```
- Called once when widget is first created
- Loads initial data from server

#### Data Fetching
```dart
Future<void> refreshFiles() async {
  setState(() => isLoading = true);
  try {
    final fetchedFiles = await apiService.getFiles();
    setState(() {
      files = fetchedFiles;
      isLoading = false;
    });
  } catch (e) {
    print(e);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.toString()))
    );
    setState(() => isLoading = false);
  }
}
```
- **Line 2**: Show loading indicator
- **Line 4**: Async call to fetch files
- **Lines 5-8**: Update state with new data
- **Lines 9-14**: Error handling with user feedback

#### File Upload
```dart
Future<void> pickAndUploadFile() async {
  FilePickerResult? result = await FilePicker.platform.pickFiles();
  
  if (result != null) {
    File file = File(result.files.single.path!);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Uploading..."))
    );
    
    try {
      await apiService.uploadFile(file);
      await refreshFiles();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Upload Successful!"))
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload Failed: $e"))
      );
    }
  }
}
```
- **Line 2**: Opens native file picker
- **Line 5**: Converts result to `File` object
- **Line 12**: Uploads file to server
- **Line 13**: Refreshes list to show new file
- **SnackBar**: User feedback for each state

#### File Deletion (Optimistic Updates)
```dart
Future<void> deleteFile(String filename) async {
  try {
    await apiService.deleteFile(filename);
    setState(() {
      files.removeWhere((file) => file.filename == filename);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("File Deleted"))
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Delete Failed"))
    );
    refreshFiles(); // Revert if failed
  }
}
```
- **Optimistic Update**: Removes file from UI immediately
- **Line 5**: Filters out deleted file
- **Line 14**: If deletion fails, refresh to restore UI

#### UI Building - Conditional Rendering
```dart
body: isLoading
    ? const Center(child: CircularProgressIndicator())
    : files.isEmpty
    ? const Center(child: Text("No files found. Upload something!"))
    : GridView.builder(...)
```
Three states:
1. **Loading**: Shows circular spinner
2. **Empty**: Shows helpful message
3. **Data**: Shows grid of files

#### GridView Configuration
```dart
GridView.builder(
  padding: const EdgeInsets.all(10),
  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,           // 2 columns
    crossAxisSpacing: 10,        // 10px horizontal gap
    mainAxisSpacing: 10,         // 10px vertical gap
    childAspectRatio: 0.8,       // Height = Width / 0.8
  ),
  itemCount: files.length,
  itemBuilder: (context, index) { ... }
)
```

#### File Card Layout
```dart
Card(
  elevation: 4,
  child: Column(
    children: [
      Expanded(
        child: file.isImage
            ? Image.network(
                apiService.getFileUrl(file.filename),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
              )
            : const Icon(Icons.insert_drive_file, size: 50),
      ),
      Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  Text(file.filename, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(file.sizeString, style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => deleteFile(file.filename),
            ),
          ],
        ),
      ),
    ],
  ),
)
```
- **Image.network**: Loads image from URL
- **errorBuilder**: Shows fallback icon if image fails
- **TextOverflow.ellipsis**: Truncates long filenames with "..."
- **IconButton**: Delete action

---

### 3. **file_model.dart** - Data Model

```dart
class FileModel {
  final String filename;
  final int size;
  final String mimetype;
  
  FileModel({
    required this.filename,
    required this.size,
    required this.mimetype,
  });
```
- **Immutable model**: All fields are `final`
- **Named constructor**: Uses named parameters for clarity

#### JSON Deserialization
```dart
factory FileModel.fromJson(Map<String, dynamic> json) {
  return FileModel(
    filename: json['filename'],
    size: json['size'],
    mimetype: json['mimetype'] ?? 'unknown',
  );
}
```
- **Factory constructor**: Creates instance from JSON
- **Null-aware operator (`??`)**: Provides default value if null

#### Computed Properties (Getters)
```dart
String get sizeString {
  return '${(size / 1024).toStringAsFixed(1)} KB';
}

bool get isImage => mimetype.startsWith('image/');
```
- **sizeString**: Converts bytes to KB with 1 decimal place
- **isImage**: Checks if file is an image type

---

### 4. **api_service.dart** - HTTP Client

#### Setup
```dart
class ApiService {
  final Dio _dio = Dio();
  final String baseUrl = 'http://192.168.9.107:3000';
```
- **Dio**: HTTP client (similar to axios in JavaScript)
- **baseUrl**: Backend server address

#### GET Request
```dart
Future<List<FileModel>> getFiles() async {
  try {
    final response = await _dio.get('$baseUrl/files');
    final List<dynamic> data = response.data['files'];
    return data.map((json) => FileModel.fromJson(json)).toList();
  } catch (e) {
    throw Exception('Error fetching files: $e');
  }
}
```
- **await**: Waits for async HTTP call
- **response.data['files']**: Extracts files array from response
- **.map()**: Transforms each JSON object to `FileModel`
- **Error handling**: Re-throws with descriptive message

#### POST Request (Multipart Form Data)
```dart
Future<void> uploadFile(File file) async {
  String fileName = file.path.split('/').last;
  
  FormData formData = FormData.fromMap({
    "file": await MultipartFile.fromFile(file.path, filename: fileName),
  });
  
  try {
    await _dio.post('$baseUrl/upload', data: formData);
  } catch (e) {
    throw Exception('Error uploading file: $e');
  }
}
```
- **FormData**: Required for file uploads
- **MultipartFile**: Wraps file for HTTP transmission
- **POST request**: Sends file to `/upload` endpoint

#### DELETE Request
```dart
Future<void> deleteFile(String filename) async {
  try {
    await _dio.delete('$baseUrl/files/$filename');
  } catch (e) {
    throw Exception('Error deleting file: $e');
  }
}
```
- **RESTful URL**: Uses filename in URL path

#### Helper Method
```dart
String getFileUrl(String filename) {
  return '$baseUrl/uploads/$filename';
}
```
- Constructs full URL for `Image.network()` widget

---

## 🌐 API Documentation

### Expected Backend Endpoints

#### 1. GET `/files`
**Purpose**: Retrieve list of all uploaded files

**Response**:
```json
{
  "files": [
    {
      "filename": "photo.jpg",
      "size": 204800,
      "mimetype": "image/jpeg"
    },
    {
      "filename": "document.pdf",
      "size": 512000,
      "mimetype": "application/pdf"
    }
  ]
}
```

#### 2. POST `/upload`
**Purpose**: Upload a new file

**Request**:
- Content-Type: `multipart/form-data`
- Body: Form field named "file" containing the file

**Response**:
```json
{
  "message": "File uploaded successfully",
  "filename": "photo.jpg"
}
```

#### 3. DELETE `/files/:filename`
**Purpose**: Delete a specific file

**Example**: `DELETE /files/photo.jpg`

**Response**:
```json
{
  "message": "File deleted successfully"
}
```

#### 4. GET `/uploads/:filename`
**Purpose**: Serve static files for preview

**Example**: `GET /uploads/photo.jpg`

**Response**: Raw file content

---

## ⚙️ How It Works

### App Lifecycle

1. **App Launch**
   - `main()` function runs
   - `MyApp` widget initializes
   - `CloudDriveScreen` is displayed

2. **Initial Load**
   - `initState()` is called
   - `refreshFiles()` fetches data from server
   - UI updates with file list or empty state

3. **User Uploads File**
   - User taps Floating Action Button
   - Native file picker opens
   - User selects file
   - File is uploaded to server
   - File list refreshes automatically
   - Success message appears

4. **User Deletes File**
   - User taps delete icon on file card
   - File is immediately removed from UI (optimistic)
   - DELETE request sent to server
   - If server confirms: deletion complete
   - If server fails: file list reverts

### State Management Flow

```dart
User Action → setState() → Widget Rebuild → UI Updates
```

- Every change to `files` or `isLoading` triggers `setState()`
- `setState()` marks widget as dirty
- Flutter rebuilds only affected widgets
- New UI reflects updated state

---

## 🐛 Troubleshooting

### Common Issues

#### 1. "Error fetching files: SocketException"
**Cause**: Can't reach backend server

**Solutions**:
- Verify server is running: `curl http://192.168.9.107:3000/files`
- Check firewall settings
- For Android emulator, use `10.0.2.2` instead of `localhost`
- For physical device, ensure device and laptop are on same WiFi

#### 2. "Upload Failed: DioException [connection timeout]"
**Cause**: Network timeout during upload

**Solutions**:
- Increase timeout in `api_service.dart`:
  ```dart
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: Duration(seconds: 30),
    receiveTimeout: Duration(seconds: 30),
  ));
  ```
- Check file size limits on backend

#### 3. Images not displaying (broken image icon)
**Cause**: Incorrect file URL or CORS issue

**Solutions**:
- Verify `getFileUrl()` returns correct path
- Check server is serving files from `/uploads`
- View network logs to see actual request:
  ```dart
  _dio.interceptors.add(LogInterceptor(responseBody: true));
  ```

#### 4. File picker returns null
**Cause**: User cancelled selection or permission denied

**Solutions**:
- Already handled with `if (result != null)` check
- For permissions, add to `AndroidManifest.xml`:
  ```xml
  <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
  ```

---

## 🚀 Future Enhancements

### Planned Features
- [ ] **Search functionality**: Filter files by name
- [ ] **Sort options**: By name, date, or size
- [ ] **Multi-select**: Delete multiple files at once
- [ ] **File categories**: Separate tabs for images, documents, videos
- [ ] **Download files**: Save files back to device
- [ ] **Share files**: Share via other apps
- [ ] **Progress indicator**: Show upload/download percentage
- [ ] **Offline support**: Cache file list locally
- [ ] **Authentication**: User login and private storage
- [ ] **File preview**: View PDFs and documents in-app

### Code Improvements
- [ ] Add state management (Provider/Riverpod)
- [ ] Implement dependency injection
- [ ] Add unit and widget tests
- [ ] Create reusable custom widgets
- [ ] Add file upload queue
- [ ] Implement pagination for large file lists
- [ ] Add dark mode support
- [ ] Localization (multi-language support)

---

## 📚 Additional Resources

### Flutter Documentation
- [Flutter Cookbook](https://docs.flutter.dev/cookbook)
- [Widget Catalog](https://docs.flutter.dev/ui/widgets)
- [State Management](https://docs.flutter.dev/data-and-backend/state-mgmt)

### Package Documentation
- [Dio HTTP Client](https://pub.dev/packages/dio)
- [File Picker](https://pub.dev/packages/file_picker)

### Learning Resources
- [Flutter YouTube Channel](https://www.youtube.com/c/flutterdev)
- [Flutter Community](https://flutter.dev/community)

---

## 📝 License

This project is created for workshop purposes.

---

## 👥 Contributing

This is a workshop project. Feel free to:
- Fork the repository
- Add new features
- Submit pull requests
- Report issues

---

**Last Updated**: December 15, 2025  
**Flutter Version**: 3.9.2+  
**Maintained by**: Workshop Team
