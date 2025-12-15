class FileModel {
  final String filename;
  final int size;
  final String mimetype;

  FileModel({
    required this.filename,
    required this.size,
    required this.mimetype,
  });

  // Factory to create from JSON
  factory FileModel.fromJson(Map<String, dynamic> json) {
    return FileModel(
      filename: json['filename'],
      size: json['size'],
      mimetype: json['mimetype'] ?? 'unknown',
    );
  }

  // Helper to format size (e.g., 1024 -> 1 KB)
  String get sizeString {
    return '${(size / 1024).toStringAsFixed(1)} KB';
  }

  // Helper to check if it's an image (for UI preview)
  bool get isImage => mimetype.startsWith('image/');
}