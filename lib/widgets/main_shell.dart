import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class MainShell extends StatefulWidget {
  final Widget child;
  
  const MainShell({super.key, required this.child});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Update current index based on route only when dependencies change
    final router = GoRouter.of(context);
    final currentLocation = router.routeInformationProvider.value.uri.path;
    final newIndex = _getCurrentIndexFromRoute(currentLocation);
    if (newIndex != _currentIndex) {
      setState(() {
        _currentIndex = newIndex;
      });
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });

    switch (index) {
      case 0:
        context.go('/customer-home');
        break;
      case 1:
        context.go('/customer-products');
        break;
      case 2:
        context.go('/map');
        break;
      case 3:
        context.go('/customer-bookings');
        break;
      case 4:
        context.go('/customer-profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(25),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _currentIndex,
          onTap: _onItemTapped,
          selectedItemColor: const Color(0xFF6437B2),
          unselectedItemColor: Colors.grey[500],
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
          items: [
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                'assets/icons/homeIcon.svg',
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(
                  _currentIndex == 0 ? const Color(0xFF6437B2) : Colors.grey[500]!,
                  BlendMode.srcIn,
                ),
              ),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                'assets/icons/categoriesIcon.svg',
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(
                  _currentIndex == 1 ? const Color(0xFF6437B2) : Colors.grey[500]!,
                  BlendMode.srcIn,
                ),
              ),
              label: 'Products',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                'assets/icons/mapIcon.svg',
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(
                  _currentIndex == 2 ? const Color(0xFF6437B2) : Colors.grey[500]!,
                  BlendMode.srcIn,
                ),
              ),
              label: 'Map',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                'assets/icons/bookingIcon.svg',
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(
                  _currentIndex == 3 ? const Color(0xFF6437B2) : Colors.grey[500]!,
                  BlendMode.srcIn,
                ),
              ),
              label: 'Bookings',
            ),
            BottomNavigationBarItem(
              icon: SvgPicture.asset(
                'assets/icons/settingsicon.svg',
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(
                  _currentIndex == 4 ? const Color(0xFF6437B2) : Colors.grey[500]!,
                  BlendMode.srcIn,
                ),
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  int _getCurrentIndexFromRoute(String location) {
    if (location.startsWith('/customer-home') || location.startsWith('/home')) {
      return 0;
    } else if (location.startsWith('/customer-products') || location.startsWith('/products')) {
      return 1;
    } else if (location.startsWith('/map')) {
      return 2;
    } else if (location.startsWith('/customer-bookings') || location.startsWith('/bookings')) {
      return 3;
    } else if (location.startsWith('/customer-profile') || location.startsWith('/profile') || location.startsWith('/settings')) {
      return 4;
    }
    return 0; // default to home
  }
}