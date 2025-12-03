import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leister_app/StockAudit/AddStockEventActivity.dart';
import 'package:leister_app/StockAudit/StockEventDetails.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../DBServices/StockService.dart';

class StockEventActivity extends StatefulWidget {
  final String itemNo, itemDescription, name, description, stockid, enddate;

  StockEventActivity({
    required this.itemNo,
    required this.itemDescription,
    required this.name,
    required this.description,
    required this.stockid,
    required this.enddate
  });

  @override
  _StockEventActivityState createState() => _StockEventActivityState();
}

class _StockEventActivityState extends State<StockEventActivity> {
  List<dynamic> stock = [];
  List<dynamic> filteredStock = [];
  bool isLoading = true;


  @override
  void initState() {
    super.initState();
    loadUserData();
  }
  String? sessionId;
  String? cardCode;
  String? bline;
  String? region;
  String? salesPersonCode;
  String responseMessage = '';

  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Load user data from SharedPreferences
    cardCode = prefs.getString('CardCode') ?? '';
    bline = prefs.getString('bline') ?? '';
    region = prefs.getString('region') ?? '';
    salesPersonCode = prefs.getString('salesPersonCodefetchNotifications') ?? '';

    // Check if we have necessary session data to fetch exhibitions
    if (bline!.isNotEmpty &&  salesPersonCode!.isNotEmpty && region!.isNotEmpty ) {
      fetchStock(widget.stockid);
    } else {
      if (mounted) {
        setState(() {
          responseMessage = "Session data is incomplete, please check your credentials.";
          isLoading = false; // Ensure loading stops
        });
      }
    }
  }

  Future<void> fetchStock(String stockid) async {
    try {
      setState(() {
        isLoading = true;
      });

      final response = await StockService.getStockByStockeventid(stockid);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> allStockEventItems = [];

        if (data is Map<String, dynamic>) {
          if (data['stockeventactivity'] != null) {
            allStockEventItems = List.from(data['stockeventactivity']);
          }
        } else if (data is List) {
          allStockEventItems = data
              .where((stockEvent) => stockEvent['stockeventitems'] != null)
              .expand((stockEvent) => stockEvent['stockeventitems'] as List)
              .toList();
        }

        print("All Stock Event Items: $allStockEventItems");
        print("widget.itemNo: ${widget.itemNo}");

        // Iterate and print each item's stockEventId
        for (var item in allStockEventItems) {
          print("Checking item - itemNo: ${widget.itemNo}, stockEventId: ${item['stockEventId']}");
        }

        // Ensure correct filtering
        final filteredItems = allStockEventItems
            .where((item) => item['stockEventId'].toString() == widget.itemNo.toString())
            .toList();

        print("Filtered Stock Event Items: $filteredItems");

        setState(() {
          stock = filteredItems;
          filteredStock = filteredItems;
          responseMessage = filteredItems.isEmpty ? "No matching stock items found." : "";
          isLoading = false;
        });
      } else {
        setState(() {
          responseMessage = 'Failed to fetch stock: ${response.statusCode} - ${response.reasonPhrase}';
          isLoading = false;
        });
        print(responseMessage);
      }
    } catch (e) {
      setState(() {
        responseMessage = 'Error fetching stock: $e';
        isLoading = false;
      });
      print(responseMessage);
    }
  }


  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>  StockEventDetails(stockid: widget.stockid, name: widget.name, description: widget.description, enddate: widget.enddate,),
          ),
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xffB40028),
          title: Text(
            'Stock Event Activity',
            style: TextStyle(fontSize: 22, color: Colors.white, fontFamily: 'Poppins'),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>StockEventDetails(stockid: widget.stockid, name: widget.name, description: widget.description, enddate: widget.enddate,),
                ),
              );
            },
          ),
        ),
        backgroundColor: Color(0xffF0F1F5),
        body: isLoading
            ? Center(child: CircularProgressIndicator(color: Color(0xffB40028)))
            : ListView(
          padding: const EdgeInsets.all(15),
          children: [
            SizedBox(height: 10),
            // Item Information Card
            Container(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  elevation: 4,
                  padding: const EdgeInsets.all(15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: BorderSide(color: Color(0xffB40028), width: 2),
                  ),
                ),
                onPressed: () {},
                child: Column(
                  children: [
                    Text("${widget.name} (${widget.description})",
                        textAlign: TextAlign.center, style: _infoTextStyle()),
                    SizedBox(height: 5),
                    Text(widget.itemNo, textAlign: TextAlign.center, style: _infoTextStyle()),
                    SizedBox(height: 5),
                    Text(widget.itemDescription, textAlign: TextAlign.center, style: _infoTextStyle()),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),

            // Stock List
            ...filteredStock.map((item) => _buildStockItemCard(item)).toList(),
          ],
        ),
        floatingActionButton: MediaQuery.of(context).viewInsets.bottom == 0
            ? FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddEventActivity(
                    name: widget.name,
                    description: widget.description,
                    itemNo: widget.itemNo,
                    itemDescription: widget.itemDescription,
                    stockid: widget.stockid,
                    enddate : widget.enddate
                ),
              ),
            );
          },
          child: Icon(Icons.add, color: Colors.white, size: 29),
          backgroundColor: Color(0xffB40028),
        )
            : null,
      ),
    );
  }

  Widget _buildStockItemCard(dynamic item) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Card(
        child: Container(
          padding: EdgeInsets.all(15),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), color: Colors.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildStockDetail("${item['warehouseid']}", "Warehouse Name"),
                  _buildStockDetail("${item['stock']}", "Stock"),
                ],
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  _buildStockDetail("${item['rackno']}", "Rack Number"),
                  _buildStockDetail("${item['stockusername']}", "User"),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStockDetail(String value, String label) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: TextStyle(color: Colors.black, fontSize: 15)),
          Text(label, style: TextStyle(color: Colors.grey, fontSize: 14)),
        ],
      ),
    );
  }

  TextStyle _infoTextStyle() {
    return TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: Color(0xffB40028));
  }
}
