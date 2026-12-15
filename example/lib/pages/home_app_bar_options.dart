part of 'home_page.dart';

class HomeAppBarOptionsWrapper extends InheritedWidget {
  const HomeAppBarOptionsWrapper({
    super.key,
    required super.child,
    required this.options,
  });

  final HomeAppBarOptions options;

  @override
  bool updateShouldNotify(covariant HomeAppBarOptionsWrapper oldWidget) {
    return false;
  }

  static HomeAppBarOptionsWrapper of(BuildContext context) => maybeOf(context)!;

  static HomeAppBarOptionsWrapper? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HomeAppBarOptionsWrapper>();
}

class HomeAppBarOptions {
  HomeAppBarOptions();
  final List<VoidCallback> _listeners = [];

  bool _isMain = false;
  bool get isMain => _isMain;
  set isMain(bool value) {
    _isMain = value;
    notifyListeners();
  }

  bool _showLeading = true;
  bool get showLeading => _showLeading;
  set showLeading(bool value) {
    _showLeading = value;
    notifyListeners();
  }

  bool _automaticallyImplyLeading = true;
  bool get automaticallyImplyLeading => _automaticallyImplyLeading;
  set automaticallyImplyLeading(bool value) {
    _automaticallyImplyLeading = value;
    notifyListeners();
  }

  bool _showSubtitle = false;
  bool get showSubtitle => _showSubtitle;
  set showSubtitle(bool value) {
    _showSubtitle = value;
    notifyListeners();
  }

  bool _showActions = true;
  bool get showActions => _showActions;
  set showActions(bool value) {
    _showActions = value;
    notifyListeners();
  }

  int _actionsCount = 1;
  int get actionsCount => _actionsCount;
  set actionsCount(int value) {
    _actionsCount = value;
    notifyListeners();
  }

  bool _showTabBar = false;
  bool get showTabBar => _showTabBar;
  set showTabBar(bool value) {
    _showTabBar = value;
    notifyListeners();
  }

  bool _showEndDrawer = false;
  bool get showEndDrawer => _showEndDrawer;
  set showEndDrawer(bool value) {
    _showEndDrawer = value;
    notifyListeners();
  }

  bool _automaticallyImplyActions = true;
  bool get automaticallyImplyActions => _automaticallyImplyActions;
  set automaticallyImplyActions(bool value) {
    _automaticallyImplyActions = value;
    notifyListeners();
  }

  void addListener(void Function() listener) {
    _listeners.add(listener);
  }

  void removeListener(void Function() listener) {
    _listeners.remove(listener);
  }

  void notifyListeners() {
    if (_listeners.isNotEmpty) {
      for (var listener in _listeners) {
        listener.call();
      }
    }
  }
}
