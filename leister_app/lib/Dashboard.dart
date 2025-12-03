import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:leister_app/DBServices/ActivityLeadService.dart';
import 'package:leister_app/DBServices/DashboardLeadsService.dart';
import 'package:leister_app/DBServices/DashboardSalesOpportunityService.dart';
import 'package:leister_app/DBServices/DashboardTodoListService.dart';
import 'package:leister_app/Profile/profile_tab.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'DBServices/NotifyService.dart';
import 'DBServices/RoleService.dart';
import 'DBServices/TotalLeadService.dart';
import 'DBServices/TotalOutstandingAllService.dart';
import 'Notification/Notification.dart';
import 'package:leister_app/DBServices/ServiceLayerService/DropdownService.dart';
import 'package:flutter/services.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final Color activeColor = Color(0xFFB40028); // Active color for icons
  final Color cardColor = Colors.white;
  final Color graycolor = Color(0xFFE1E2E3);
  String? userbline;
  String name = "";
  String? salesPersonCode;
  String? salesPersonCodefetchNotifications;
  String? regionCode;
  String? jobTitle;
  String? selectedRegionName = "All"; // Default to "All"
  List<Map<String, dynamic>> regionOptions = [];
  String? selectSalesPerson; // or null initially if no default
  List<Map<String, dynamic>> salesPersonItems = [];
  String? costCenterUser;

  final List<Map<String, dynamic>> horizontalCardData = [
    {
      'title': 'To do List',
      'icon': Icons.file_copy_outlined,
      'total': '506.088',
      'route': '/Outstanding'
    },
    {
      'title': 'Leads',
      'icon': Icons.leaderboard_outlined,
      'total': '50',
      'route': '/TotalLead'
    },
    {
      'title': 'Activity',
      'icon': Icons.assignment_outlined,
      'total': '506',
      'route': '/LeadsAssigned'
    },
    {
      'title': 'Sales Opportunity',
      'icon': Icons.published_with_changes,
      'total': '506.088',
      'route': '/AddConvert'
    },
  ];
  List<Map<String, dynamic>> verticalListData = [];
  Future<void> initializeModules() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String role = prefs.getString('role') ?? '';
    List<Map<String, dynamic>> modules = [
      {
        'moduleid': '6',
        'title': 'Product',
        'icon': Icons.production_quantity_limits,
        'route': '/Product'
      },
      {
        'moduleid': '2',
        'title': 'Add Lead (BP)',
        'icon': Icons.person_add_alt,
        'route': '/AddLead'
      },
      if (role == "Admin" || role == "Lead Management") ...[
        {
          'moduleid': '3',
          'title': 'IndiaMart Leads',
          'icon': Icons.person_off_outlined,
          'route': '/UnassignedLead'
        },
      ],
      {
        'moduleid': '7',
        'title': 'Daily Visit Reports',
        'icon': Icons.history,
        'route': '/MyActivity'
      },
      {
        'moduleid': '8',
        'title': 'Sales Opportunity',
        'icon': Icons.offline_bolt_outlined,
        'route': '/SalesOpportunity'
      },
      {
        'moduleid': '10',
        'title': 'Stock Audit',
        'icon': Icons.stacked_bar_chart,
        'route': '/StockAudit'
      },
      {
        'moduleid': '9',
        'title': 'Exhibition',
        'icon': Icons.explore_outlined,
        'route': '/Exhibition'
      },
      {
        'moduleid': '4',
        'title': 'Assigned Lead',
        'icon': Icons.person_search_outlined,
        'route': '/AssignedLead'
      },
      {
        'moduleid': '5',
        'title': 'Business Partner',
        'icon': Icons.handshake_outlined,
        'route': '/BusinessPartner'
      },
      // {
      //   'moduleid': '0',
      //   'title': 'HRMS',
      //   'icon': Icons.payment,
      //   'route': '/HRMSListView'
      // },
    ];
    setState(() {
      verticalListData = modules;
    });
  }

  DateTime? startDate;
  DateTime? endDate;
  String? cardCode;
  String? role;
  String? ralfhusername;
  String username = "";
  String Storedralfhusername = "Ralfh";
  Future<void> NameData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    name = prefs.getString('name') ?? '';
    ralfhusername = prefs.getString('ralfhusername') ?? '';

    if (ralfhusername == "ralfh@gmail.com") {
      username = Storedralfhusername;
    } else {
      username = name;
    }
    print('===***ralfhusername===****${ralfhusername}');
    print('===***username===****${username}');
  }

  String fromdate = "";
  String todate = "";

  Future<void> loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    cardCode = prefs.getString('CardCode') ?? '';
    salesPersonCode = prefs.getString('salesPersonCode') ?? '';
    salesPersonCodefetchNotifications = prefs.getString('salesPersonCodefetchNotifications') ?? '';
    print('-----salesPersonCode------$salesPersonCode');
    role = prefs.getString('role') ?? '';
    print('-------role------${role}');
    print('-------salesPersonCodefetchNotifications------${salesPersonCodefetchNotifications}');

    // if (role == "Admin" || role == "Lead Management") {
    //   fetchSalesPerson();
    // } else {
    //   fetchUser(cardCode!);
    // }
  }
  List<Map<String, dynamic>> Outstanding = [];
  List<Map<String, dynamic>> filteredOutstanding = [];
  String? cardcode;
  String responseMessage = "";
  bool isLoading = false;
  bool isDataLoaded = false;
  Future<void> getSessionId() async {
    setState(() {
      isLoading = true;
      isDataLoaded = false;
    });

    SharedPreferences prefs = await SharedPreferences.getInstance();
    cardcode = prefs.getString('CardCode') ?? '';
    print('============cardcode======${cardcode}');
    await fetchModules();
    setState(() {
      isLoading = false;
      isDataLoaded = true;
    });
  }
  String sent ="sent";

  int currentSalesOpportunity = 0;
  int activityCount = 0;
  int todoListCount = 0;
  double totalCurrentAccountBalance = 0.0;
  int leadCount = 0;
  List<Map<String, dynamic>> DashboardleadsData = [];
  List<Map<String, dynamic>> FilteredleadsData = [];
  int filteredLeadCount = 0;
  int filteredAllLeadCount = 0;
  bool changedropdownvalues = false;
  String? fromDate;
  String? toDate;
  Map<String, dynamic> totalOpportunityCount = {};
  List<Map<String, dynamic>> filteredModules = [];
  bool isDashboardAllowed = false;
  int convertedLeadCount = 0;
  int assignedLeadCount = 0;
  int totalLeadCount = 0;

  List<Map<String, dynamic>> totalLeadData = [];
  int _notificationCount = 0;
  Future<void> fetchLeadCount(String cardCode) async {
    setState(() {
      isLoading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    cardcode = prefs.getString('CardCode') ?? '';
    print('🔍 fetchLeadCount called');
    print('ℹ️ Role: $role');
    print('ℹ️ Cardcode: $cardcode');
    print('ℹ️ StartDate: $startDate');
    print('ℹ️ EndDate: $endDate');

    try {
      // Format the dates
      DateFormat dateFormat = DateFormat('yyyy-MM-dd');
      String formattedStartDate =
      startDate != null ? dateFormat.format(startDate!) : "null";
      String formattedEndDate =
      endDate != null ? dateFormat.format(endDate!) : "null";

      totalOpportunityCount['AssignedLeads'] = 0;

      if (cardcode != null) {
        final response = await RoleService.selectRole(cardcode!);
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];

          if (userReportingTo.isNotEmpty) {
            List<Future<void>> apiCalls = userReportingTo.map((user) async {
              String usercode = user['usercode'] ?? '';
              String userReportingcode =
                  user['userReportingcode']?.toString() ?? '';

              final countRequestData = {
                "costCenter": userReportingcode,
                "startDate": formattedStartDate,
                "endDate": formattedEndDate,
                "slpCode": usercode,
              };

              final countResp =
              await DashboardLeadsService.selectDashboardleadsCount(
                  countRequestData);
              if (countResp.statusCode == 200) {
                final List<dynamic> countBody = jsonDecode(countResp.body);
                for (var item in countBody) {
                  totalOpportunityCount['AssignedLeads'] =
                      (totalOpportunityCount['AssignedLeads'] ?? 0) +
                          (item['AssignedLeads'] as int? ?? 0);
                }
              }
            }).toList();

            await Future.wait(apiCalls);
          }
        }
      } else {
        print('⚠️ cardcode is null. Cannot fetch role data.');
      }

      int count = totalOpportunityCount['AssignedLeads'] ?? 0;

      setState(() {
        leadCount = count;
        filteredLeadCount = count;
        isLoading = false;
      });

      print('🎯 Lead Count (non-admin): $filteredLeadCount');
    } catch (e) {
      print("❗ Exception in fetchLeadCount: $e");
      setState(() {
        FilteredleadsData = [];
        filteredLeadCount = 0;
        isLoading = false;
      });
    }
  }

  Future<void> getcount() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool changesDropdown = prefs.getBool('changesDropdown') ?? false;
    print("🔍 SharedPreference 'changesDropdown': $changesDropdown");

    // ✅ Always check "ALL" first
    if (costCenterUser == "ALL") {
      print("🚀🚀🚀 Calling fetchDashboardAllCount...");
      await fetchDashboardAllCount(cardCode!);
      // await fetchLeadCount(cardCode!);
    }
    else {
      print("🚀 Calling fetchSingleDashboardCounts...");
      await fetchSingleDashboardCounts();
      // await prefs.setBool('changesDropdown', false); // Reset after use
    }
  }

  Future<void> _initializeSalesPerson(String cardCode) async {
    setState(() {
      isLoading = true;
    });

    try {
      if (cardCode.isEmpty) {
        setState(() {
          responseMessage = "User ID is not valid";
        });
        return;
      }

      final response = await RoleService.selectRole(cardCode);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];

        if (userReportingTo.isNotEmpty) {
          Set<String> uniqueUserCodes = {};
          List<Map<String, dynamic>> userList = [];

          for (var user in userReportingTo) {
            String userReportingName = user['userReporingname']?.toString() ?? '';
            String usercode = user['usercode']?.toString() ?? '';
            String userReportingcode =
                user['userReportingcode']?.toString() ?? '';

            if (usercode.isNotEmpty && !uniqueUserCodes.contains(usercode)) {
              uniqueUserCodes.add(usercode);
              userList.add({
                'label': userReportingName,
                'value': usercode,
                'CostCenter': userReportingcode,
                'SalesPersonCode': usercode,
                'Name': userReportingName,
              });
            }
          }

          // ✅ Always prepend "All"
          if (userList.isEmpty || userList.first['SalesPersonCode'] != "0") {
            userList.insert(0, {
              "SalesPersonCode": "0",
              "Name": "All",
              "CostCenter": "ALL",
              "value": "0",
              "label": "All"
            });
          }

          SharedPreferences prefs = await SharedPreferences.getInstance();

          // ✅ Default selection = "All"
          setState(() {
            salesPersonItems = userList;
            selectSalesPerson = "0";
            costCenterUser = "ALL";
          });

          await prefs.setString('salesPersonCode', "0");
          await prefs.setString('selectedUser', "0");
          await prefs.setString('costCenter', "ALL");

          print("👤 [Init] SalesPersonItems => $salesPersonItems");
          print("👤 [Init] Default forced to 'All'");
        }
      } else {
        setState(() {
          responseMessage =
          "Failed to fetch user info: ${response.statusCode}";
        });
      }
    } catch (e) {
      setState(() {
        responseMessage = "Error occurred: $e";
      });
    } finally {
      setState(() {
        isLoading = false;
      });
      print(
          "👤 [Init] Finished, final selection => $selectSalesPerson | CostCenter => $costCenterUser");
    }
  }

  Future<void> fetchSingleDashboardCounts() async {
    print('Calling fetchSingleDashboardCounts with costCenterUser: $costCenterUser');
    setState(() {
      isLoading = true;
      totalCurrentAccountBalance = 0.0;
      activityCount = 0;
      currentSalesOpportunity = 0;
      filteredLeadCount = 0;
    });

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      costCenterUser ??= prefs.getString('costCenter');

      if (costCenterUser == null || costCenterUser!.isEmpty) {
        print('⚠️ costCenterUser is null. Cannot proceed.');
        return;
      }

      int totalRead = 0;
      int totalUnread = 0;
      int totaltodolist = 0;

      DateFormat dateFormat = DateFormat('yyyy-MM-dd');
      String formattedStartDate =
      startDate != null ? dateFormat.format(startDate!) : "null";
      String formattedEndDate =
      endDate != null ? dateFormat.format(endDate!) : "null";
      String salesperson =
          selectSalesPerson ?? selectSalesPersonAdmin.toString();
      // String sent ="sent";

      final requestData = {
        "costCenter": costCenterUser,
        "startDate": formattedStartDate,
        "endDate": formattedEndDate,
        "slpCode": salesperson,
      };

      print('requestData------------------: $requestData');
//1.Leads
      final leadResponse =
      await DashboardLeadsService.selectDashboardleadsCount(requestData);
      if (leadResponse.statusCode == 200) {
        final List<dynamic> leadBody = jsonDecode(leadResponse.body);

        for (var item in leadBody) {
          filteredLeadCount +=
              int.tryParse(item['AssignedLeads']?.toString() ?? '0') ?? 0;
        }

        print('Total lead Count leadBody-----: $leadBody');
        print('Total AssignedLeads Count-----: $filteredLeadCount');
      } else {
        print('❌ Failed to fetch Activity Count: ${leadResponse.statusCode}');
      }
      // 2. Total Outstanding
      final totalOutResponse =
      await TotalOutstandingAllService.selectAllTotalOutstandingCount({
        "costCenter": costCenterUser,
        "slpCode": salesperson,
      });

      if (totalOutResponse.statusCode == 200) {
        final List<dynamic> outBody = jsonDecode(totalOutResponse.body);
        double balance = double.tryParse(outBody.isNotEmpty
            ? outBody[0]['TotalBalances']?.toString() ?? '0'
            : '0') ??
            0.0;
        totalCurrentAccountBalance = balance;
        print('💰 Total Outstanding: $balance');
      } else {
        print(
            '❌ Failed to fetch Total Outstanding: ${totalOutResponse.statusCode}');
      }

      // 3. Activity Count
      final activityResponse =
      await ActivityLeadService.selectActivityLeadBPCount(requestData);
      if (activityResponse.statusCode == 200) {
        final List<dynamic> activityBody = jsonDecode(activityResponse.body);

        for (var item in activityBody) {
          if (item['TypeofActivity'] == 'BP' ||
              item['TypeofActivity'] == 'SO') {
            activityCount +=
                int.tryParse(item['ActivityCount']?.toString() ?? '0') ?? 0;
          }
        }

        print('Total Activity Count (BP or SO)-----: $activityCount');
      } else {
        print(
            '❌ Failed to fetch Activity Count: ${activityResponse.statusCode}');
      }

      // 4. Sales Opportunity Count
      final opportunityResponse = await DashboardSalesOpportunityService
          .selectDashboardSalesOpportunityCount(requestData);
      if (opportunityResponse.statusCode == 200) {
        final List<dynamic> oppBody = jsonDecode(opportunityResponse.body);
        for (var item in oppBody) {
          if (item['TypeofOpportunity'] == 'Expired' ||
              item['TypeofOpportunity'] == 'Won' ||
              item['TypeofOpportunity'] == 'Open' ||
              item['TypeofOpportunity'] == 'Lost') {
            currentSalesOpportunity +=
                int.tryParse(item['OpportunityCount']?.toString() ?? '0') ?? 0;
          }
        }
        print('📈 Sales Opportunities: $currentSalesOpportunity');
      } else {
        print(
            '❌ Failed to fetch Sales Opportunities: ${opportunityResponse.statusCode}');
      }

      final todoListResponse =
      await DashboardTodoListService.selectTodoListData(costCenterUser!, sent);

      if (todoListResponse.statusCode == 200) {
        final List<dynamic> body = jsonDecode(todoListResponse.body) as List<dynamic>;
        totaltodolist += body.length; // ✅ Now Dart knows .length is int
        print("Total To-Do count: ${body.length}");
      }
      for (String status in ['read', 'unread']) {
        final response = await DashboardTodoListService.selectTodoList(
            costCenterUser!, salesperson, status);

        if (response.statusCode == 200) {
          final List<dynamic> responseBody = jsonDecode(response.body);
          if (status == 'read') {
            totalRead += responseBody.length;
          } else {
            totalUnread += responseBody.length;
          }
        } else if (response.statusCode == 204) {
          // No data, count remains zero
          continue;
        } else {
          print('Unexpected status code for $status: ${response.statusCode}');
        }
      }
      setState(() {
        todoListCount =totalRead+totalUnread+totaltodolist;
      });

    } catch (e) {
      print('🚨 Error in fetchSingleDashboardCounts: $e');
      setState(() {
        responseMessage = 'Error occurred: $e';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _initializeCurrentMonthDates() async {
    DateTime now = DateTime.now();
    startDate = DateTime(now.year, now.month, 1); // Start of current month
    endDate = now; // Current date
  }

  Future<void> _selectDateRange(BuildContext context) async {
    DateTime now = DateTime.now();
    DateTime currentDate = now;
    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(
        start: startDate ?? DateTime(now.year, now.month, 1),
        end: endDate ?? now,
      ),
      firstDate: DateTime(2000), // Allow selecting from any previous date
      lastDate: currentDate, // Restrict to today (no future)
      helpText: 'Select a date range',
    );

    if (picked != null) {
      if (picked.end.month == now.month && picked.end.isAfter(now)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cannot select future dates')),
        );
        return;
      }

      setState(() {
        startDate = picked.start;
        endDate = picked.end;
      });
      await getcount();
    }
  }

  void passDataDate() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    fromDate = prefs.getString('fromDate');
    toDate = prefs.getString('toDate');
    startDate = fromDate != null && fromDate != "null"
        ? DateTime.tryParse(fromDate!)
        : null;
    endDate =
    toDate != null && toDate != "null" ? DateTime.tryParse(toDate!) : null;
  }

  String formatDate(DateTime? date) {
    return date != null ? DateFormat('dd-MM-yyyy').format(date) : '';
  }

  String getGreeting() {
    int hour = DateTime.now().hour;
    if (hour < 12) {
      return "Good Morning";
    } else if (hour < 17) {
      return "Good Afternoon";
    } else {
      return "Good Evening";
    }
  }
  int? selectSalesPersonAdmin = 0;
  Future<void> fetchModules() async {
    if (cardcode == null || cardcode!.isEmpty) {
      // ✅ Handle missing cardcode
      print("⚠️ Warning: cardCode is missing. Skipping fetchModules().");
      return;
    }
    List<String> allowedModules = await getAllModulesForRoles(cardcode!);
    setState(() {
      isDashboardAllowed = allowedModules.contains("1");
      filteredModules = verticalListData
          .where((module) => allowedModules.contains(module['moduleid']))
          .toList();
    });
  }

  Future<List<String>> getAllModulesForRoles(String userCode) async {
    try {
      print("getAllModulesForRoles() called for userCode: $userCode");
      final userResponse = await RoleService.selectRole(userCode);
      if (userResponse.statusCode != 200) {
        print("Error: Failed to fetch user roles. Returning empty list.");
        return ['0']; // Always return '0' even if there is an error
      }
      final userData = jsonDecode(userResponse.body);
      final List<dynamic> userRoles =
          userData['userRoleMapping'] ?? userData['UserRoleMapping'] ?? [];
      if (userRoles.isEmpty) {
        print("Warning: No roles found for user.");
        return ['0'];
      }
      List<String> roles = userRoles.map((role) {
        print("Extracted role object: $role");
        return role['assignrole']?.toString() ?? "Unknown Role";
      }).toList();
      if (roles.isEmpty) {
        print("Warning: No valid roles extracted.");
        return ['0']; // Always include '0'
      }
      List<String> allModules = [];
      List<Future<http.Response>> roleFutures = roles.map((role) {
        return RoleService.Roleagainstmodule(role);
      }).toList();
      final roleResponses = await Future.wait(roleFutures);
      for (var response in roleResponses) {
        if (response.statusCode == 200) {
          final roleData = json.decode(response.body);
          final List<dynamic> roleModuleMaplist =
              roleData['roleModuleMaplist'] ?? [];
          final List<String> modules = roleModuleMaplist
              .where(
                  (module) => module['status'] == "1") // Filter active modules
              .map<String>(
                  (module) => module['moduleid'].toString()) // Extract moduleid
              .toList();
          allModules.addAll(modules);
        } else {
          print("Error: Failed to fetch modules for a role.");
        }
      }
      List<String> uniqueModules = allModules.toSet().toList();
      if (!uniqueModules.contains('0')) {
        uniqueModules.add('0');
      }
      return uniqueModules;
    } catch (error) {
      print("Error in getAllModulesForRoles(): $error");
      return ['0'];
    }
  }



  // Future<void> fetchNotifications() async {
  //   setState(() => isLoading = true);
  //
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   String? cardCode = prefs.getString('CardCode');
  //
  //   if (cardCode == null || cardCode.isEmpty) {
  //     setState(() => isLoading = false);
  //     return;
  //   }
  //
  //   try {
  //     // Run all 4 API calls in parallel
  //     final results = await Future.wait([
  //       // Notifyservice.getNotifications(salesPersonCode, "unread").catchError((_) => []),
  //       // Notifyservice.getNotifications(salesPersonCode, "read").catchError((_) => []),
  //       Notifyservice.getLeadEnquiryNotificationData(cardCode, false).catchError((_) => []),
  //       // Notifyservice.getLeadEnquiryNotificationData(cardCode, true).catchError((_) => []),
  //     ]);
  //
  //     // Each result is a List<dynamic>, so take .length
  //     // int salesUnreadCount = results[0].length;
  //     // int salesReadCount = results[1].length;
  //     int leadUnreadCount = results[2].length;
  //     // int leadReadCount = results[3].length;
  //
  //     // int totalCount = salesUnreadCount + salesReadCount + leadUnreadCount + leadReadCount;
  //     int totalCount = leadUnreadCount ;
  //
  //     // Update state
  //     setState(() {
  //       _notificationCount = totalCount;
  //       isLoading = false;
  //     });
  //
  //   } catch (error) {
  //     print("Failed to fetch notification counts: $error");
  //     setState(() => isLoading = false);
  //   }
  // }
  Future<void> fetchNotifications() async {
    setState(() => isLoading = true);

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? cardCode = prefs.getString('CardCode');

    if (cardCode == null || cardCode.isEmpty) {
      setState(() => isLoading = false);
      return;
    }

    try {
      // Run API call
      final results = await Future.wait([
        Notifyservice.getLeadEnquiryNotificationData(cardCode, false)
            .catchError((_) => []),
      ]);

      // Access correct result
      int leadUnreadCount = results[0].length;

      int totalCount = leadUnreadCount;

      setState(() {
        _notificationCount = totalCount;
        isLoading = false;
      });

      print("✅ Notifications fetched successfully: $totalCount");
    } catch (error) {
      print("❌ Failed to fetch notification counts: $error");
      setState(() => isLoading = false);
    }
  }

  Future<void> _clearActivityDates() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('activityBpStartDate');
    await prefs.remove('activityBpEndDate');
  }
  @override
  void initState() {
    super.initState();
    loadUserData();
    _clearActivityDates();
    NameData();
    initializeModules();

    loadJobTitle();

    Future.delayed(Duration.zero, () async {
      await _initializeCurrentMonthDates();
      SharedPreferences prefs = await SharedPreferences.getInstance();
      cardCode = prefs.getString('CardCode') ?? '';
      print('#######DR2#### Initializing as Non-Admin #######');
      await _initializeSalesPerson(cardCode!);
      await getcount();

      await Future.wait([
        getSessionId(),
        fetchNotifications(),
      ]);
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("🔔 New Notification Received: ${message.notification?.title}");
      fetchNotifications();
    });
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("📲 Notification Clicked: ${message.notification?.title}");
      fetchNotifications();
    });
  }

  Future<void> loadJobTitle() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      jobTitle = prefs.getString('JobTitle') ?? '';
    });
  }

  Future<void> saveFilters(String selectedUser, String costCenterUser) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedUser', selectedUser);
    await prefs.setString('costCenterUser', costCenterUser);
    changedropdownvalues = salesPersonCode == selectedUser;
    changedropdownvalues = salesPersonCode == selectedUser;
    await prefs.setBool('changesDropdown', !changedropdownvalues);
    print("✅ Filters saved:");
    print("selectedUser: $selectedUser");
    print("costCenterUser: $costCenterUser");
    print("salesPersonCode: $salesPersonCode");
    print("changedropdownvalues: $changedropdownvalues");
    print("Stored changesDropdown: ${!changedropdownvalues}");
  }

  // Helper function to build common request map
  Map<String, dynamic> buildCommonRequest(String usercode,
      String userReportingcode, String startDate, String endDate) {
    return {
      "costCenter": userReportingcode,
      "slpCode": usercode,
      "startDate": startDate,
      "endDate": endDate,
    };
  }

  Future<void> fetchDashboardAllCount(String cardcode) async {
    print("📊 fetchDashboardAllCount called-----------");

    // ✅ Reset counts
    setState(() {
      totalCurrentAccountBalance = 0.0;
      activityCount = 0;
      todoListCount = 0;
      currentSalesOpportunity = 0;
      filteredLeadCount = 0;
    });

    int totalRead = 0;
    int totalUnread = 0;
    int totaltodolist = 0;

    try {
      final dateFormat = DateFormat('yyyy-MM-dd');
      final formattedStartDate =
      startDate != null ? dateFormat.format(startDate!) : "null";
      final formattedEndDate =
      endDate != null ? dateFormat.format(endDate!) : "null";

      // 🔹 Get all users (CostCenter + SlpCode)
      final roleResponse = await RoleService.selectRole(cardcode);
      if (roleResponse.statusCode != 200) return;

      final data = jsonDecode(roleResponse.body);
      final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];

      if (userReportingTo.isEmpty) return;

      // 🔹 Loop users in parallel
      await Future.wait(userReportingTo.map((user) async {
        final usercode = user['usercode'] ?? '';
        final userReportingcode = user['userReportingcode']?.toString() ?? '';

        final requestData = {
          "costCenter": userReportingcode,
          "slpCode": usercode,
          "startDate": formattedStartDate,
          "endDate": formattedEndDate,
        };

        try {
          // Run all 5 APIs in parallel for each user
          final responses = await Future.wait([
            DashboardLeadsService.selectDashboardleadsCount(requestData),
            DashboardSalesOpportunityService.selectDashboardSalesOpportunityCount(requestData),
            TotalOutstandingAllService.selectAllTotalOutstandingCount({
              "costCenter": userReportingcode,
              "slpCode": usercode,
            }),
            ActivityLeadService.selectActivityLeadBPCount(requestData),
            // DashboardTodoListService.selectTodoList(userReportingcode, usercode, 'read'),
            // DashboardTodoListService.selectTodoList(userReportingcode, usercode, 'unread'),
            DashboardTodoListService.selectTodoListConut(userReportingcode,sent),
          ]);

          // 1. Leads
          if (responses[0].statusCode == 200) {
            final List<dynamic> body = jsonDecode(responses[0].body);
            for (var item in body) {
              filteredLeadCount += int.tryParse(item['AssignedLeads']?.toString() ?? '0') ?? 0;
            }
          }

          // 2. Opportunities
          if (responses[1].statusCode == 200) {
            final List<dynamic> oppData = jsonDecode(responses[1].body);
            for (var item in oppData) {
              if (["Expired", "Won", "Open", "Lost"].contains(item['TypeofOpportunity'])) {
                currentSalesOpportunity += int.tryParse(item['OpportunityCount'].toString()) ?? 0;
              }
            }
          }

          // 3. Outstanding
          if (responses[2].statusCode == 200) {
            final List<dynamic> outBody = jsonDecode(responses[2].body);
            for (var item in outBody) {
              totalCurrentAccountBalance +=
                  double.tryParse(item['TotalBalances']?.toString() ?? '0') ?? 0.0;
            }
          }

          // 4. Activities
          if (responses[3].statusCode == 200) {
            final List<dynamic> activityBody = jsonDecode(responses[3].body);
            for (var item in activityBody) {
              if (item['TypeofActivity'] == 'BP' || item['TypeofActivity'] == 'SO') {
                activityCount += int.tryParse(item['ActivityCount']?.toString() ?? '0') ?? 0;
              }
            }
          }

          // 5. Todo List (acceptedReminderCount)
          // final todoListResponse =
          // await DashboardTodoListService.selectTodoListData(costCenterUser!, sent);
          // int acceptedReminderCount = 0;
          // if (todoListResponse.statusCode == 200) {
          //   final body = jsonDecode(todoListResponse.body);
          //   totaltodolist = int.tryParse(body.toString()) ?? 0;
          // }
          final todoListResponse = await DashboardTodoListService.selectTodoListData(userReportingcode, sent);

          if (todoListResponse.statusCode == 200) {
            final List<dynamic> body = jsonDecode(todoListResponse.body) as List<dynamic>;
            totaltodolist += body.length; // ✅ Now Dart knows .length is int
            print("Total To-Do count: ${body.length}");
          }

          print("Total To-Do count: $totaltodolist");


          for (String status in ['read', 'unread']) {
            final todoResponse = await DashboardTodoListService.selectTodoList(
                userReportingcode, usercode, status);

            if (todoResponse.statusCode == 200) {
              final List<dynamic> responseBody =
              jsonDecode(todoResponse.body);
              if (status == 'read') {
                totalRead += responseBody.length;
              } else {
                totalUnread += responseBody.length;
              }
            }
          }

        } catch (e) {
          print("⚠️ Error processing user $usercode: $e");
        }
      }));

      // ✅ Final state update once
      setState(() {
        todoListCount =totaltodolist+totalRead+totalUnread ;
      });

      print("✅ fetchDashboardAllCount finished. Leads: $filteredLeadCount, Opps: $currentSalesOpportunity, Balance: $totalCurrentAccountBalance, Activity: $activityCount, Todo: $todoListCount");
    } catch (e) {
      setState(() {
        responseMessage = "Error occurred: $e";
      });
      print("🛑 Error: $e");
    }
  }


  void showCustomDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Exit App!'),
          content: Text(
            "Do you really want to exit?",
           style: TextStyle(
            color: Colors.black,
            fontSize: 15, // Customize Ok button text color
          ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pop(context); // just close dialog
              },
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 15, // Customize Ok button text color
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                SystemNavigator.pop(); // 👈 This will exit the app and go to home/splash screen
              },
              child: Text(
                'Ok',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 15, // Customize Ok button text color
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
    showCustomDialog();
      return false;// Prevent the default back button action (i.e., pop the current screen)
    },
    child: Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xffB40028),
        automaticallyImplyLeading: false, // Remove default back arrow
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ProfileTab()),
                    );
                  },
                  child: CircleAvatar(
                    backgroundColor:
                    Colors.white, // Replace with `activeColor` if defined
                    radius: 20,
                    child:
                    Icon(Icons.person, color: Color(0xffB40028), size: 25),
                  ),
                ),
                SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      getGreeting(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 16,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    Text(
                      'Hi $username',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ],
            ),
            IconButton(
              icon: Stack(
                children: [
                  Icon(Icons.notifications, color: Colors.white, size: 28),
                  if (_notificationCount > 0)
                    Positioned(
                      right: 0,
                      child: Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints:
                        BoxConstraints(minWidth: 15, minHeight: 15),
                        child: Text(
                          '$_notificationCount',
                          style: TextStyle(color: Colors.white, fontSize: 10),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => NotificationScreen()),
                );
              },
            ),
          ],
        ),
      ),
      body: Center(
        child: isLoading
            ? LoadingAnimationWidget.threeRotatingDots(
            color: Color(0xffB40028), size: 70)
            : isDataLoaded
            ? Container(
          color: Color(0xffF0F1F5),
          child: Center(
            child: Card(
              color: Color(0xffF0F1F5),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(height: 10),
                      if (jobTitle != 'HR')
                        GestureDetector(
                          onTap: () => _selectDateRange(context),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                vertical: 15, horizontal: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.2),
                                  blurRadius: 4,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${formatDate(startDate)} to ${formatDate(endDate)}',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Icon(Icons.calendar_month_outlined,
                                    color: activeColor),
                              ],
                            ),
                          ),
                        ),
                      SizedBox(height: 20),

// USER DROPDOWN
                      //       if (jobTitle != 'HR' && role != 'Admin' && role != 'Lead Management')
                      Builder(
                        builder: (_) {
                          print("🟢 Rendering USER dropdown (role=$role, jobTitle=$jobTitle)");
                          return Container(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.2),
                                  blurRadius: 4,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: DropdownButton<String>(
                              value: selectSalesPerson,
                              onChanged: (String? newValue) async {
                                print("👉 USER dropdown changed to $newValue");
                                if (newValue == null) return;

                                SharedPreferences prefs = await SharedPreferences.getInstance();

                                var selectedItem = salesPersonItems.firstWhere(
                                      (item) => item['value'].toString() == newValue.toString(),
                                  orElse: () => {"CostCenter": "ALL"},
                                );

                                setState(() {
                                  selectSalesPerson = newValue;
                                  costCenterUser = selectedItem['CostCenter'];
                                });

                                await prefs.setString('salesPersonCode', newValue);
                                await prefs.setString('selectedUser', newValue);
                                await prefs.setString('CostCenter', costCenterUser ?? 'ALL');

                                // ✅ Logic: if ALL → false, else → true
                                if (costCenterUser == "ALL") {
                                  changedropdownvalues = false;
                                  await prefs.setBool('changesDropdown', false);
                                } else {
                                  changedropdownvalues = true;
                                  await prefs.setBool('changesDropdown', true);
                                }

                                await getcount();

                                print("✅ User selectSalesPerson => $selectSalesPerson");
                                print("✅ User costCenterUser => $costCenterUser");
                                print("✅ User changesDropdown => $changedropdownvalues");
                              },


                              isExpanded: true,
                              underline: SizedBox(),
                              icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028)),
                              items: salesPersonItems
                                  .map<DropdownMenuItem<String>>((Map<String, dynamic> salesPerson) {
                                return DropdownMenuItem<String>(
                                  value: salesPerson['value'].toString(),
                                  child: Text(salesPerson['label']?.toString() ?? 'Unnamed'),
                                );
                              }).toList(),
                            ),
                          );
                        },
                      ),
                      //  else
                      // ADMIN DROPDOWN
                      //   Builder(
                      //     builder: (_) {
                      //       print("🟡 Rendering ADMIN dropdown (role=$role, jobTitle=$jobTitle)");
                      //       return Container(
                      //         padding: EdgeInsets.symmetric(horizontal: 10),
                      //         decoration: BoxDecoration(
                      //           color: Colors.white,
                      //           borderRadius: BorderRadius.circular(8),
                      //           boxShadow: [
                      //             BoxShadow(
                      //               color: Colors.grey.withOpacity(0.2),
                      //               blurRadius: 4,
                      //               spreadRadius: 1,
                      //             ),
                      //           ],
                      //         ),
                      //         child: Container(
                      //           padding: EdgeInsets.symmetric(horizontal: 10),
                      //           decoration: BoxDecoration(
                      //             color: Colors.white,
                      //             borderRadius: BorderRadius.circular(8),
                      //             boxShadow: [
                      //               BoxShadow(
                      //                 color: Colors.grey.withOpacity(0.2),
                      //                 blurRadius: 4,
                      //                 spreadRadius: 1,
                      //               ),
                      //             ],
                      //           ),
                      //           child: DropdownButton<int>(
                      //             value: selectSalesPersonAdmin,
                      //             onChanged: (int? newValue) async {
                      //               print("👉 ADMIN dropdown changed to $newValue");
                      //
                      //               if (newValue != null && newValue != selectSalesPersonAdmin) {
                      //                 setState(() {
                      //                   selectSalesPersonAdmin = newValue;
                      //                 });
                      //
                      //                 SharedPreferences prefs = await SharedPreferences.getInstance();
                      //
                      //                 // Get selected sales person details
                      //                 var selectedItem = salesPersonItems.firstWhere(
                      //                       (item) => item['SalesPersonCode'] == newValue,
                      //                   orElse: () => {"CostCenter": "ALL"},
                      //                 );
                      //                 costCenterUser = selectedItem['CostCenter'];
                      //
                      //                 // ✅ Simplified condition
                      //                 if (costCenterUser == "ALL") {
                      //                   changedropdownvalues = false;
                      //                   await prefs.setBool('changesDropdown', false);
                      //                 } else {
                      //                   changedropdownvalues = true;
                      //                   await prefs.setBool('changesDropdown', true);
                      //                 }
                      //
                      //                 await getcount();
                      //
                      //                 print("✅ Admin selectSalesPersonAdmin => $selectSalesPersonAdmin");
                      //                 print("✅ Admin costCenterUser => $costCenterUser");
                      //                 print("✅ Admin changesDropdown => $changedropdownvalues");
                      //               }
                      //
                      //             },
                      //             isExpanded: true,
                      //             underline: SizedBox(),
                      //             icon: Icon(Icons.arrow_drop_down, color: Color(0xffB40028)),
                      //             items: salesPersonItems
                      //                 .map<DropdownMenuItem<int>>((Map<String, dynamic> salesPerson) {
                      //               return DropdownMenuItem<int>(
                      //                 value: salesPerson['SalesPersonCode'],
                      //                 child: Text(salesPerson['Name']),
                      //               );
                      //             }).toList(),
                      //           ),
                      //         ),
                      //       );
                      //     },
                      //   ),

                      SizedBox(height: 15),
                      (isDashboardAllowed && jobTitle != 'HR')
                          ? Column(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                                vertical: 0, horizontal: 0),
                            child: GridView(
                              shrinkWrap: true,
                              physics:
                              NeverScrollableScrollPhysics(),
                              gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                                childAspectRatio: 3 / 2,
                              ),
                              children: [
                                InkWell(
                                  onTap: () async {
                                    String salesPerson = selectSalesPerson?.toString() ?? "0";
                                    String costCenter = costCenterUser?.toString() ?? "0";
                                    await saveFilters(salesPerson, costCenter);
                                    Navigator.pushNamed(context, '/DashboardLead');
                                  },
                                  child: Card(
                                    color: cardColor,
                                    elevation: 4,
                                    child: Container(
                                      padding:
                                      EdgeInsets.all(10),
                                      child: Column(
                                        mainAxisAlignment:
                                        MainAxisAlignment
                                            .center,
                                        children: [
                                          Icon(
                                              Icons
                                                  .leaderboard_outlined,
                                              size: 30,
                                              color:
                                              activeColor),
                                          SizedBox(height: 5),
                                          Text('Leads',
                                              textAlign:
                                              TextAlign
                                                  .center,
                                              style: TextStyle(
                                                  color: Colors
                                                      .black)),
                                          SizedBox(height: 5),
                                          Text(
                                              '$filteredLeadCount', textAlign:
                                          TextAlign
                                              .center,
                                              style: TextStyle(
                                                  color: Colors
                                                      .grey,
                                                  fontSize:
                                                  12)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () async {

                                    String salesPerson =
                                        selectSalesPerson
                                            ?.toString() ??
                                            "0";
                                    String costCenter =
                                        costCenterUser
                                            ?.toString() ??
                                            "0";
                                    await saveFilters(
                                        salesPerson,
                                        costCenter);
                                    Navigator.pushNamed(
                                        context,
                                        '/ActivityTabbar');

                                  },
                                  child: Card(
                                    color: cardColor,
                                    elevation: 4,
                                    child: Container(
                                      padding:
                                      EdgeInsets.all(10),
                                      child: Column(
                                        mainAxisAlignment:
                                        MainAxisAlignment
                                            .center,
                                        children: [
                                          Icon(
                                              Icons
                                                  .assignment_outlined,
                                              size: 30,
                                              color:
                                              activeColor),
                                          SizedBox(height: 5),
                                          Text('Lead Activities',
                                              textAlign:
                                              TextAlign
                                                  .center,
                                              style: TextStyle(
                                                  color: Colors
                                                      .black)),
                                          SizedBox(height: 5),
                                          Text('$activityCount',
                                              textAlign:
                                              TextAlign
                                                  .center,
                                              style: TextStyle(
                                                  color: Colors
                                                      .grey,
                                                  fontSize:
                                                  12)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () async {

                                    String salesPerson =
                                        selectSalesPerson
                                            ?.toString() ??
                                            "0";
                                    String costCenter =
                                        costCenterUser
                                            ?.toString() ??
                                            "0";
                                    await saveFilters(
                                        salesPerson,
                                        costCenter);
                                    Navigator.pushNamed(
                                        context,
                                        '/SalesOpportunityLeads');
                                    print(
                                        '------selectSalesPerson-----${selectSalesPerson}');

                                  },
                                  child: Card(
                                    color: cardColor,
                                    elevation: 4,
                                    child: Container(
                                      padding:
                                      EdgeInsets.all(10),
                                      child: Column(
                                        mainAxisAlignment:
                                        MainAxisAlignment
                                            .center,
                                        children: [
                                          Icon(
                                              Icons
                                                  .published_with_changes,
                                              size: 30,
                                              color:
                                              activeColor),
                                          SizedBox(height: 5),
                                          Text(
                                              'Sales Opportunity',
                                              textAlign:
                                              TextAlign
                                                  .center,
                                              style: TextStyle(
                                                  color: Colors
                                                      .black)),
                                          SizedBox(height: 5),
                                          Text(
                                              '$currentSalesOpportunity',
                                              textAlign:
                                              TextAlign
                                                  .center,
                                              style: TextStyle(
                                                  color: Colors
                                                      .grey,
                                                  fontSize:
                                                  12)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () async {

                                    String salesPerson =
                                        selectSalesPerson
                                            ?.toString() ??
                                            "0";
                                    String costCenter =
                                        costCenterUser
                                            ?.toString() ??
                                            "0";
                                    await saveFilters(
                                        salesPerson,
                                        costCenter);
                                    Navigator.pushNamed(
                                        context,
                                        '/DashboardtodoListTabbar');
                                    print(
                                        '------selectSalesPerson-----${selectSalesPerson}');

                                  },
                                  child: Card(
                                    color: cardColor,
                                    elevation: 4,
                                    child: Container(
                                      padding:
                                      EdgeInsets.all(10),
                                      child: Column(
                                        mainAxisAlignment:
                                        MainAxisAlignment
                                            .center,
                                        children: [
                                          Icon(
                                              Icons
                                                  .file_copy_outlined,
                                              size: 30,
                                              color:
                                              activeColor),
                                          SizedBox(height: 5),
                                          Text('To do List',
                                              textAlign:
                                              TextAlign
                                                  .center,
                                              style: TextStyle(
                                                  color: Colors
                                                      .black)),
                                          SizedBox(height: 5),
                                          Text('$todoListCount',
                                              textAlign:
                                              TextAlign
                                                  .center,
                                              style: TextStyle(
                                                  color: Colors
                                                      .grey,
                                                  fontSize:
                                                  12)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 10),
                          Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 5, vertical: 5),
                            child: InkWell(
                              onTap: () async {

                                String salesPerson =
                                    selectSalesPerson
                                        ?.toString() ??
                                        "0";
                                String costCenter =
                                    costCenterUser
                                        ?.toString() ??
                                        "0";
                                await saveFilters(
                                    salesPerson, costCenter);
                                Navigator.pushNamed(
                                    context, '/OutStanding');

                              },
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius:
                                  BorderRadius.circular(15),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 10,
                                      offset: Offset(0, 5),
                                    ),
                                  ],
                                ),
                                padding: EdgeInsets.fromLTRB(
                                    0, 10, 0, 10),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment
                                            .center,
                                        children: [
                                          Icon(
                                              Icons
                                                  .currency_rupee_rounded,
                                              size: 30,
                                              color:
                                              activeColor),
                                          SizedBox(height: 5),
                                          Text('Outstanding ',
                                              textAlign:
                                              TextAlign
                                                  .center,
                                              style: TextStyle(
                                                  color: Colors
                                                      .black)),
                                          SizedBox(height: 5),
                                          Text(
                                            totalCurrentAccountBalance
                                                .toStringAsFixed(
                                                2),
                                            textAlign: TextAlign
                                                .center,
                                            style: TextStyle(
                                                color:
                                                Colors.grey,
                                                fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                          : SizedBox.shrink(),
                      SizedBox(height: 10),
                      Card(
                        color: Colors.white,
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(30),
                            topRight: Radius.circular(30),
                          ),
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: filteredModules.length,
                          itemBuilder: (context, index) {
                            return ListTile(
                              title: Text(
                                filteredModules[index]['title'],
                                style: TextStyle(color: Colors.black),
                              ),
                              leading: Icon(
                                filteredModules[index]['icon'],
                                color: Color(0xffB40028),
                              ),
                              onTap: () => Navigator.pushNamed(
                                  context,
                                  filteredModules[index]['route']),
                            );
                          },
                          separatorBuilder: (context, index) =>
                              Divider(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ) // ✅ Show content only if fully loaded
            : LoadingAnimationWidget.threeRotatingDots(
            color: Color(0xffB40028),
            size: 70), // ✅ If not loaded, show nothing
      ),
    ),
    );
  }

  Future<void> callSaveAndNavigate(String route) async {
    Navigator.pushNamed(context, route);
  }
}
