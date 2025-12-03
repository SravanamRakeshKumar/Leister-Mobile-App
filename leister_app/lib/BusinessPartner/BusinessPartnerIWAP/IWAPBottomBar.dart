import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:flutter/material.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:leister_app/BusinessPartner/BusinessPartner.dart';
import 'package:leister_app/BusinessPartner/BusinessPartnerIWAP/IWAPApplication.dart';
import 'package:leister_app/BusinessPartner/BusinessPartnerIWAP/IWAPIndustry.dart';
import 'package:leister_app/BusinessPartner/BusinessPartnerIWAP/IWAPProduct.dart';
import 'package:leister_app/My_Activity/All_Activity.dart';
import 'package:leister_app/My_Activity/Upcoming_Activity.dart';

class IWAPBottomBar extends StatefulWidget {
  final String code;
  final String name;

  const IWAPBottomBar({
    Key? key,
    required this.code,
    required this.name,
  }) : super(key: key);

  @override
  _IWAPBottomBarState createState() => _IWAPBottomBarState();
}

class _IWAPBottomBarState extends State<IWAPBottomBar> {
  int _currentIndex = 0;

  final Color activeColor = const Color(0xFFB40028); // Active color for icons

  @override
  Widget build(BuildContext context) {
    // Define screens inside build so widget.code & widget.name can be used
    final List<Widget> _screens = [
      IWAPIndustry(code: widget.code, name: widget.name), // Index 0
      IWAPApplication(code: widget.code, name: widget.name),
      IWAPProduct(code: widget.code, name: widget.name),
    ];

    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => BusinessPartner()),
        );
        return false; // Prevent default back action
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: activeColor,
          title: Text(
            _getTitle(),
            style: const TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontFamily: 'Poppins',
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            color: Colors.white,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => BusinessPartner()),
              );
            },
          ),
        ),
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        bottomNavigationBar: CurvedNavigationBar(
          index: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          color: activeColor,
          backgroundColor: const Color(0xffF0F1F5),
          items: const [
            CurvedNavigationBarItem(
              child: Icon(Icons.apartment, color: Colors.white), // Industry
              label: 'Industry',
              labelStyle: TextStyle(color: Colors.white),
            ),
            CurvedNavigationBarItem(
              child: Icon(Icons.apps, color: Colors.white), // Application
              label: 'Application',
              labelStyle: TextStyle(color: Colors.white),
            ),
            CurvedNavigationBarItem(
              child: Icon(Icons.shopping_bag, color: Colors.white), // Product
              label: 'Product',
              labelStyle: TextStyle(color: Colors.white),
            ),
          ],
        ),

      ),
    );
  }

  String _getTitle() {
    switch (_currentIndex) {
      case 0:
        return 'Industry';
      case 1:
        return 'Application';
      case 2:
        return 'Product';
      default:
        return '';
    }
  }
}

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      // ✅ Pass required arguments here
      home: IWAPBottomBar(
        code: "",
        name: "",
      ),
    ),
  );
}
