abstract interface class StorageRepository {
  /// Upload berkas lokal ke [remotePath] dan kembalikan URL unduhan.
  /// [onProgress] menerima nilai 0..1.
  Future<String> upload({
    required String localPath,
    required String remotePath,
    required String contentType,
    void Function(double progress)? onProgress,
  });

  Future<void> delete(String remotePath);
}
