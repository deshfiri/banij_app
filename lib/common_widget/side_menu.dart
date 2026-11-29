import 'package:flutter/material.dart';

/// Standard navigation drawer around a dashboard: [menu] (a `Drawer`)
/// slides in from the left over [child] with a dimmed backdrop. Opens with
/// a left-edge swipe; closes on a tap outside, a swipe or the back button.
///
/// Open/close it through a `GlobalKey<SideMenuState>`:
/// `key.currentState?.open()`, `close()` or `toggle()`.
class SideMenu extends StatefulWidget {
  final Widget menu;
  final Widget child;

  const SideMenu({super.key, required this.menu, required this.child});

  @override
  State<SideMenu> createState() => SideMenuState();
}

class SideMenuState extends State<SideMenu> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool get isOpen => _scaffoldKey.currentState?.isDrawerOpen ?? false;

  void open() => _scaffoldKey.currentState?.openDrawer();

  void close() {
    if (isOpen) _scaffoldKey.currentState?.closeDrawer();
  }

  void toggle() => isOpen ? close() : open();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: widget.menu,
      drawerEdgeDragWidth: 24,
      drawerScrimColor: Colors.black.withValues(alpha: 0.5),
      body: widget.child,
    );
  }
}
