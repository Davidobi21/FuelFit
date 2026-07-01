import 'dart:async';

class HomeRefreshService {
  final StreamController<void> _controller = StreamController<void>.broadcast();

  Stream<void> get stream => _controller.stream;

  void notify() {
    if (_controller.isClosed) return;
    _controller.add(null);
  }

  void dispose() {
    _controller.close();
  }
}
