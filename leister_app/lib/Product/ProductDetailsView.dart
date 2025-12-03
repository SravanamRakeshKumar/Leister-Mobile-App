import 'package:flutter/material.dart';
import 'package:leister_app/Product/PriceProductView.dart';
import 'package:leister_app/Product/Product.dart';
import 'package:leister_app/Product/StockProductView.dart';

class ProductDetailsView extends StatelessWidget {
  final String itemCode;
  final String itemName;

  ProductDetailsView({
    required this.itemCode,
    required this.itemName,
  });

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => Product(
              // OutstandingId: cardCode,
              // customername: cardName,
            ),
          ),
        );
        return false; // Prevent the default back button action (i.e., pop the current screen)
      },
      child: DefaultTabController(
        length: 2, // Number of tabs: Price and Stock
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: const Color(0xffB40028),
            title: const Text(
              'Product Details',
              style: TextStyle(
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
                  MaterialPageRoute(
                    builder: (context) => Product(
                      // OutstandingId: cardCode,
                      // customername: cardName,
                    ),
                  ),
                );
              },
            ),
            bottom: PreferredSize(
              preferredSize: Size.fromHeight(50.0),
              child: Container(
                color: Colors.white,
                child: const TabBar(
                  indicator: UnderlineTabIndicator(
                    borderSide: BorderSide(
                      color: Color(0xffB40028),
                      width: 2.0,
                    ),
                  ),
                  labelColor: Colors.black,
                  tabs: [
                    Tab(
                      child: Text(
                        'Price',
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Poppins',
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Tab(
                      child: Text(
                        'Stock',
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Poppins',
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          backgroundColor: const Color(0xffF0F1F5),
          body: TabBarView(
            children: [
              PriceProductView(itemCode: itemCode, itemName: itemName),
              StockProductView(itemCode: itemCode, itemName: itemName),
            ],
          ),
        ),
      ),
    );
  }
}
