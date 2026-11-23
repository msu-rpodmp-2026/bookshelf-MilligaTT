mixin Loggable {
  void log(String message) {
    final now = DateTime.now();
    print(
      '[${now.hour.toString().padLeft(2, '0')}:'
      '${now.minute.toString().padLeft(2, '0')}:'
      '${now.second.toString().padLeft(2, '0')}] $message',
    );
  }
}
