import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:chat/pages/groups_page.dart';
import 'package:chat/pages/home_page.dart';
import 'package:chat/pages/profile_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({Key? key}) : super(key: key);

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;
  final List<Widget> _pages = [
    HomePage(),
    GroupsPage(),
    GroupsPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        systemNavigationBarColor: Theme.of(context).colorScheme.secondary,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: _pages[_selectedIndex],
        bottomNavigationBar: Container(
          padding: EdgeInsets.symmetric(
            vertical: 10,
          ), // Adjust this for icon positioning
          color: Theme.of(context).colorScheme.primary,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildIconButton(Icons.home_rounded, 0),
              _buildIconButton(Icons.search_rounded, 1),
              _buildIconButton(Icons.group_rounded, 2),
              _buildProfileIcon(3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton(IconData icon, int index) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Icon(
        icon,
        color: _selectedIndex == index
            ? Theme.of(context).colorScheme.inversePrimary
            : Theme.of(context).colorScheme.tertiary,
      ),
    );
  }

  Widget _buildProfileIcon(int index) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: _selectedIndex == index
                ? Theme.of(context).colorScheme.inversePrimary
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: CircleAvatar(
          radius: 14,
          backgroundImage: NetworkImage(
              'https://avatars.githubusercontent.com/u/57707466?v=4'),
        ),
      ),
    );
  }
}
