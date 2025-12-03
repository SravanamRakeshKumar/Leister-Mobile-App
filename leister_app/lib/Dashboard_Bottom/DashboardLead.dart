import 'package:flutter/material.dart';
import 'package:leister_app/DBServices/DashboardLeadsService.dart';
import 'package:leister_app/DBServices/TotalLeadService.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:intl/intl.dart';
import 'package:leister_app/DBServices/RoleService.dart';
import 'package:leister_app/Dashboard_Bottom/AcceptedLeads/LeadToOpportunity.dart';
import 'package:leister_app/Dashboard_Bottom/DashboardLeadBP/DashboardLeadBPTab.dart';
import 'package:leister_app/Dashboard_Bottom/DashboardLeadEnquiry.dart';
import 'package:leister_app/Dashboard_Bottom/DashboardLeadInformation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:leister_app/DBServices/ServiceLayerService/LeadToOpportunityService.dart';

class DashboardLead extends StatefulWidget {
  @override
  _DashboardLeadState createState() => _DashboardLeadState();
}

class _DashboardLeadState extends State<DashboardLead> {
  String? selectedUser;
  String? costCenterUser;
  String responseMessage = "";
  String? startDate;
  String? endDate;
  String? selectedRegionName;
  String? bline;
  String leads="";
  String? cardCode;
  String? role;
  DateTime? leadStartDate;
  DateTime? leadEndDate;
  void loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    selectedUser = prefs.getString('selectedUser') ?? '';
    costCenterUser = prefs.getString('costCenterUser') ?? '';
    selectedRegionName = prefs.getString('region');
    bline = prefs.getString('bline');
    cardCode = prefs.getString('CardCode') ?? '';
    role = prefs.getString('role') ?? '';
    // leads = prefs.getString('selectedLead') ?? '';
    // if(leads!="") {
    //   selectleads == leads;
    // }
    // else {
    //   selectleads="";
    // }
    print('====leads======== $leads');
    print('🔹 SelectedUser: $selectedUser, CostCenterUser: $costCenterUser, CardCode: $cardCode');

    bool changesDropdown = prefs.getBool('changesDropdown') ?? false;
    print('🔹 changesDropdown: $changesDropdown');

    // 👉 If "All" selected in costCenter, always fetchMultipleCount
    if (costCenterUser == "ALL") {
      print("✅ Condition: CostCenterUser = All → calling fetchMultipleCount(All)");
      await fetchMultipleCount();
    }else {
      print("✅ Condition: Default (Not All) → calling fetchSingleCount()");
      await fetchSingleCount();
    }
  }



  @override
  void initState() {
    super.initState();
    initializeModules();
    _initializeCurrentMonthDates();
    loadUserData();
  }

  Future<void> _initializeCurrentMonthDates() async {
    DateTime now = DateTime.now();
    leadStartDate = DateTime(now.year, now.month, 1); // Start of current month
    leadEndDate = now;
  }

  Future<void> _selectDateRange(BuildContext context) async {
    DateTime now = DateTime.now();
    DateTime currentDate = now;

    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(
        start: leadStartDate ?? DateTime(now.year, now.month, 1),
        end: leadEndDate ?? now,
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
        leadStartDate = picked.start;
        leadEndDate = picked.end;
      });

      loadUserData();
    }
  }

  List<Map<String, dynamic>> horizontalCardData = [];
  String selectleads = "";

  Future<void> initializeModules() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String role = prefs.getString('role') ?? '';

    List<Map<String, dynamic>> modules = [];
    if (role == "Admin" || role == "Lead Management") {
      modules = [
        {
          'season': 'All Leads (IndiaMart)',
          'total': '',
          'leads': 'All',
          'key': 1,
          'text': 'All',
        },
        {
          'season': 'Assigned',
          'total': '',
          'leads': 'AssignedLeads',
          'key': 2,
          'text': 'Assigned',
        },
        {
          'season': 'Accepted',
          'total': '',
          'leads': 'AcceptedLeads',
          'key': 3,
          'text': 'Accepted',
        },
        {
          'season': 'Unattended',
          'total': '',
          'leads': 'UnAttendedLeads',
          'key': 4,
          'text': 'Unattended'
        },
        {
          'season': 'Rejected',
          'total': '',
          'leads': 'Rejected',
          'key': 5,
          'text': 'Rejected',
        },
        {
          'season': 'Ret to mark',
          'total': '',
          'leads': 'ReturnedtoMarketing',
          'key': 6,
          'text': 'Returned to Marketing',
        },
        {
          'season': 'Attempt Made',
          'total': '',
          'leads': 'AttemptMade',
          'key': 7,
          'text': 'Attempt Made',
        },
        {
          'season': 'Future Opportunity',
          'total': '',
          'leads':'FutureOpportunity',
          'key': 8,
          'text':'Future Opportunity',
        },
      ];
      selectleads = "All";
    } else {
      modules = [
        {
          'season': 'Assigned',
          'total': '',
          'leads': 'AssignedLeads',
          'key': 2,
          'text': 'Assigned',
        },
        {
          'season': 'Accepted',
          'total': '',
          'leads': 'AcceptedLeads',
          'key': 3,
          'text': 'Accepted',
        },
        {
          'season': 'Unattended',
          'total': '',
          'leads': 'UnAttendedLeads',
          'key': 4,
          'text': 'Unattended'
        },
        {
          'season': 'Rejected',
          'total': '',
          'leads': 'Rejected',
          'key': 5,
          'text': 'Rejected',
        },
        {
          'season': 'Ret to mark',
          'total': '',
          'leads': 'ReturnedtoMarketing',
          'key': 6,
          'text': 'Returned to Marketing',
        },
        {
          'season': 'Attempt Made',
          'total': '',
          'leads': 'AttemptMade',
          'key': 7,
          'text': 'Attempt Made',
        },
        {
          'season': 'Future Opportunity',
          'total': '',
          'leads':'FutureOpportunity',
          'key': 8,
          'text':'Future Opportunity',
        },
      ];
      selectleads = "Assigned";
    }

    setState(() {
      horizontalCardData = modules;
    });
  }
  Future<void> fetchMultipleCount() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String role = prefs.getString('role') ?? '';

    // 👇 get saved cardCode (for ALL case we will use this instead of "ALL")
    String savedCardCode = prefs.getString('CardCode') ?? '';

    setState(() {
      countloading = true;
      responseMessage = '';
      DashboardleadsData.clear();
      FilteredleadsData.clear();
    });

    try {
      String data = "";
      DateFormat dateFormat = DateFormat('yyyy-MM-dd');
      String formattedStartDate =
      leadStartDate != null ? dateFormat.format(leadStartDate!) : "null";
      String formattedEndDate =
      leadEndDate != null ? dateFormat.format(leadEndDate!) : "null";

      /// 🔹 Step 1: Personal Leads
      final personalResponse = await TotalLeadservice.selectTotalLead(
        formattedStartDate,
        formattedEndDate,
        data,
        data,
        data,
      );

      if (personalResponse.statusCode == 200) {
        final responseBody = jsonDecode(personalResponse.body);
        if (responseBody != null && responseBody.isNotEmpty) {
          DashboardleadsData = List<Map<String, dynamic>>.from(responseBody);

          horizontalCardData.firstWhere(
                (e) => e['season'] == 'All Leads (IndiaMart)',
            orElse: () => {},
          )?['total'] = DashboardleadsData.length.toString();
        } else {
          horizontalCardData.firstWhere(
                (e) => e['season'] == 'All Leads (IndiaMart)',
            orElse: () => {},
          )?['total'] = '0';
          DashboardleadsData = [];
          FilteredleadsData = [];
        }
      }

      /// 🔹 Step 2: RoleService for hierarchy users
      if (savedCardCode.isNotEmpty) {
        final response = await RoleService.selectRole(savedCardCode); // ✅ use saved cardCode
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];

          if (userReportingTo.isNotEmpty) {
            Map<String, int> totalOpportunityCount = {
              "AssignedLeads": 0,
              "AcceptedLeads": 0,
              "UnAttendedLeads": 0,
              "Rejected": 0,
              "ReturnedtoMarketing": 0,
              "AttemptMade":0,
              "FutureOpportunity":0
            };

            List<Future<void>> apiCalls = userReportingTo.map((user) async {
              String usercode = user['usercode']?.toString() ?? '';
              String userReportingcode = user['userReportingcode']?.toString() ?? '';

              final requestData = {
                "costCenter": userReportingcode,
                "startDate": formattedStartDate,
                "endDate": formattedEndDate,
                "slpCode": usercode,
              };

              print("📤 API RequestData [ALL Case]: $requestData");

              final res = await DashboardLeadsService.selectDashboardleadsCount(requestData);
              if (res.statusCode == 200) {
                final List<dynamic> responseBody = jsonDecode(res.body);
                for (var item in responseBody) {
                  int assigned = (item['AssignedLeads'] ?? 0).toInt();
                  int accepted = (item['AcceptedLeads'] ?? 0).toInt();
                  int unattended = (item['UnAttendedLeads'] ?? 0).toInt();
                  int rejected = (item['Rejected'] ?? 0).toInt();
                  int returned = (item['ReturnedtoMarketing'] ?? 0).toInt();
                  int AttemptMadeLeads = (item['AttemptMade'] ?? 0).toInt();
                  int FutureOpportunityLeads = (item['FutureOpportunity'] ?? 0).toInt();

                  totalOpportunityCount['AssignedLeads'] =
                      (totalOpportunityCount['AssignedLeads'] ?? 0) + assigned;
                  totalOpportunityCount['AcceptedLeads'] =
                      (totalOpportunityCount['AcceptedLeads'] ?? 0) + accepted;
                  totalOpportunityCount['UnAttendedLeads'] =
                      (totalOpportunityCount['UnAttendedLeads'] ?? 0) + unattended;
                  totalOpportunityCount['Rejected'] =
                      (totalOpportunityCount['Rejected'] ?? 0) + rejected;
                  totalOpportunityCount['ReturnedtoMarketing'] =
                      (totalOpportunityCount['ReturnedtoMarketing'] ?? 0) + returned;
                  totalOpportunityCount['AttemptMade'] =
                      (totalOpportunityCount['AttemptMade'] ?? 0) + AttemptMadeLeads;
                  totalOpportunityCount['FutureOpportunity'] =
                      (totalOpportunityCount['FutureOpportunity'] ?? 0) + FutureOpportunityLeads;
                }
                print("✅ Response for user $usercode ($userReportingcode) → $responseBody");
              } else {
                print("❌ API Failed for $usercode ($userReportingcode) | Status: ${res.statusCode}");
              }
            }).toList();

            await Future.wait(apiCalls);

            setState(() {
              horizontalCardData.firstWhere((e) => e['key'] == 2, orElse: () => {})?['title'] =
                  (totalOpportunityCount['UnAttendedLeads'] ?? 0).toString();
              horizontalCardData.firstWhere((e) => e['key'] == 3, orElse: () => {})?['title'] =
                  (totalOpportunityCount['AcceptedLeads'] ?? 0).toString();
              horizontalCardData.firstWhere((e) => e['key'] == 4, orElse: () => {})?['title'] =
                  (totalOpportunityCount['UnAttendedLeads'] ?? 0).toString();
              horizontalCardData.firstWhere((e) => e['key'] == 5, orElse: () => {})?['title'] =
                  (totalOpportunityCount['Rejected'] ?? 0).toString();
              horizontalCardData.firstWhere((e) => e['key'] == 6, orElse: () => {})?['title'] =
                  (totalOpportunityCount['ReturnedtoMarketing'] ?? 0).toString();
              horizontalCardData.firstWhere((e) => e['key'] == 7, orElse: () => {})?['title'] =
                  (totalOpportunityCount['AttemptMade'] ?? 0).toString();
              horizontalCardData.firstWhere((e) => e['key'] == 8, orElse: () => {})?['title'] =
                  (totalOpportunityCount['FutureOpportunity'] ?? 0).toString();
            });
          }
        }
      }

      /// ✅ Final Step: Fetch multiple data after counts
      await fetchMultipleData(costCenterUser!);

    } catch (e) {
      setState(() {
        responseMessage = "Error occurred: $e";
      });
      print("❌ Error in fetchMultipleCount: $e");
    } finally {
      setState(() {
        countloading = false;
      });
    }
  }

  Future<void> fetchSingleData() async {
    setState(() {
      countloading = true;
    });
    DateFormat dateFormat = DateFormat('yyyy-MM-dd');
    String formattedStartDate =
    leadStartDate != null ? dateFormat.format(leadStartDate!) : "null";
    String formattedEndDate =
    leadEndDate != null ? dateFormat.format(leadEndDate!) : "null";
    String datas = "";
    try {
      final data = {
        "costCenter": costCenterUser,
        "startDate": formattedStartDate,
        "endDate": formattedEndDate,
        "slpCode": selectedUser,
      };

      final response = await DashboardLeadsService.selectDashboardleads(data);
      if (response.statusCode == 200) {
        var responseBody = jsonDecode(response.body);
        print('------responseBody------${responseBody}');

        List<Map<String, dynamic>> allData =
        List<Map<String, dynamic>>.from(responseBody);
        // List<Map<String, dynamic>> filteredStatusData = (selectleads ==
        //     "Assigned")
        //     ? allData
        //     : allData
        //     .where(
        //         (item) => item['Status']?.toString()?.trim() == selectleads)
        //     .toList();

        List<Map<String, dynamic>> filteredStatusData =
        (selectleads == "Assigned")
            ? allData.where((item) {
          final status = item['Status']?.toString()?.trim();
          return status == "Assigned" || status == "Unattended";
        }).toList()
            : allData.where((item) {
          final status = item['Status']?.toString()?.trim();
          return status == selectleads;
        }).toList();

        setState(() {
          DashboardleadsData = filteredStatusData;
          DashboardleadsData.sort((a, b) {
            int startA = a['StartDate'] ?? 0;
            int startB = b['StartDate'] ?? 0;
            return startB.compareTo(startA); // Descending
          });
          FilteredleadsData = DashboardleadsData;
        });
      }
      if (selectleads == "All") {
        final totalres = await TotalLeadservice.selectTotalLead(
            formattedStartDate, formattedEndDate, datas, datas, datas);
        if (totalres.statusCode == 200) {
          var responseBody = jsonDecode(totalres.body);
          if (horizontalCardData.any((card) => card['key'] == 1)) {
            setState(() {
              DashboardleadsData =
              List<Map<String, dynamic>>.from(responseBody);
              DashboardleadsData.sort((a, b) {
                int startA = a['StartDate'] ?? 0;
                int startB = b['StartDate'] ?? 0;
                return startB.compareTo(startA); // Descending
              });
              FilteredleadsData = DashboardleadsData;
            });
          } else {}
        }
      } else {
        print('Failed to retrieve myactivity reports: ${response.statusCode}');
      }
    } catch (error) {
      print('Exception occurred while retrieving myactivity reports: $error');
    } finally {
      setState(() {
        countloading = false;
      });
    }
  }

  Future<void> fetchSingleCount() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String role = prefs.getString('role') ?? '';

    setState(() {
      countloading = true;
      responseMessage = '';
      DashboardleadsData.clear();
      FilteredleadsData.clear();
    });

    try {
      String data = "";
      DateFormat dateFormat = DateFormat('yyyy-MM-dd');
      String formattedStartDate =
      leadStartDate != null ? dateFormat.format(leadStartDate!) : "null";
      String formattedEndDate =
      leadEndDate != null ? dateFormat.format(leadEndDate!) : "null";

      // 🟩 Step 1: Get All Leads
      final allLeadsResponse = await TotalLeadservice.selectTotalLead(
        formattedStartDate,
        formattedEndDate,
        data,
        data,
        data,
      );

      if (allLeadsResponse.statusCode == 200) {
        final List<dynamic> responseBody = jsonDecode(allLeadsResponse.body);
        DashboardleadsData = List<Map<String, dynamic>>.from(responseBody);
        FilteredleadsData = DashboardleadsData;

        final allCard = horizontalCardData.firstWhere(
              (e) => e['season'] == 'All Leads (IndiaMart)',
          orElse: () => {},
        );
        if (allCard.isNotEmpty) {
          allCard['total'] = DashboardleadsData.length.toString();
        }
      } else {
        final allCard = horizontalCardData.firstWhere(
              (e) => e['season'] == 'All Leads (IndiaMart)',
          orElse: () => {},
        );
        if (allCard.isNotEmpty) {
          allCard['total'] = '0';
        }
      }

      String finalSalesPersonCode =
      selectedUser?.isNotEmpty == true ? selectedUser! : '';

      final dataMap = {
        "costCenter": costCenterUser,
        "startDate": formattedStartDate,
        "endDate": formattedEndDate,
        "slpCode": finalSalesPersonCode,
      };

      final countResponse =
      await DashboardLeadsService.selectDashboardleadsCount(dataMap);
      if (countResponse.statusCode == 200) {
        final List<dynamic> countBody = jsonDecode(countResponse.body);

        Map<String, int> activityCounts = {
          "AssignedLeads": 0,
          "AcceptedLeads": 0,
          "UnAttendedLeads": 0,
          "Rejected": 0,
          "ReturnedtoMarketing": 0,
          "AttemptMade": 0,
          "FutureOpportunity": 0,
        };

        for (var item in countBody) {
          activityCounts['AssignedLeads'] =
              (activityCounts['AssignedLeads'] ?? 0) +
                  ((item['AssignedLeads'] ?? 0) as num).toInt();

          activityCounts['AcceptedLeads'] =
              (activityCounts['AcceptedLeads'] ?? 0) +
                  ((item['AcceptedLeads'] ?? 0) as num).toInt();

          activityCounts['UnAttendedLeads'] =
              (activityCounts['UnAttendedLeads'] ?? 0) +
                  ((item['UnAttendedLeads'] ?? 0) as num).toInt();

          activityCounts['Rejected'] = (activityCounts['Rejected'] ?? 0) +
              ((item['Rejected'] ?? 0) as num).toInt();

          activityCounts['ReturnedtoMarketing'] =
              (activityCounts['ReturnedtoMarketing'] ?? 0) +
                  ((item['ReturnedtoMarketing'] ?? 0) as num).toInt();
          activityCounts['AttemptMade'] =
              (activityCounts['AttemptMade'] ?? 0) +
                  ((item['AttemptMade'] ?? 0) as num).toInt();
          activityCounts['FutureOpportunity'] =
              (activityCounts['FutureOpportunity'] ?? 0) +
                  ((item['FutureOpportunity'] ?? 0) as num).toInt();
        }

        // 🟩 Step 3: Update UI
        setState(() {
          final assignCard = horizontalCardData.firstWhere((e) => e['key'] == 2,
              orElse: () => {});
          assignCard['title'] = activityCounts['UnAttendedLeads'].toString();

          final acceptedCard = horizontalCardData
              .firstWhere((e) => e['key'] == 3, orElse: () => {});
          acceptedCard['title'] = activityCounts['AcceptedLeads'].toString();

          final unattendedCard = horizontalCardData
              .firstWhere((e) => e['key'] == 4, orElse: () => {});
          unattendedCard['title'] =
              activityCounts['UnAttendedLeads'].toString();

          final rejectedCard = horizontalCardData
              .firstWhere((e) => e['key'] == 5, orElse: () => {});
          rejectedCard['title'] = activityCounts['Rejected'].toString();

          final returnedCard = horizontalCardData
              .firstWhere((e) => e['key'] == 6, orElse: () => {});
          returnedCard['title'] =
              activityCounts['ReturnedtoMarketing'].toString();
          final AttemptMadeLeadsCard = horizontalCardData
              .firstWhere((e) => e['key'] == 7, orElse: () => {});
          AttemptMadeLeadsCard['title'] =
              activityCounts['AttemptMade'].toString();
          final FutureOpportunityLeads = horizontalCardData
              .firstWhere((e) => e['key'] == 8, orElse: () => {});
          FutureOpportunityLeads['title'] =
              activityCounts['FutureOpportunity'].toString();
        });
      } else {
        print('❌ Count API Failed: ${countResponse.statusCode}');
      }

      await fetchSingleData(); // 🟩 Step 4: Fetch full lead data
    } catch (error) {
      print("❌ Error in fetchSingleCount: $error");
      setState(() {
        responseMessage = "Something went wrong: $error";
      });
    } finally {
      setState(() {
        countloading = false;
      });
    }
  }

  List<Map<String, dynamic>> DashboardleadsData = [];
  List<Map<String, dynamic>> FilteredleadsData = [];
  final String SalesOpportunitiesId = "";
  bool countloading = false;
  TextEditingController _searchController = TextEditingController();
  String category = "";
  List<Map<String, dynamic>> CardData = [];

  Future<void> fetchMultipleData(String costCenterUser) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      String savedCardCode = prefs.getString('CardCode') ?? '';

      DateFormat dateFormat = DateFormat('yyyy-MM-dd');
      String formattedStartDate =
      leadStartDate != null ? dateFormat.format(leadStartDate!) : "null";
      String formattedEndDate =
      leadEndDate != null ? dateFormat.format(leadEndDate!) : "null";
      String data = "";
      setState(() => countloading = true);

      // ✅ use savedCardCode if costCenterUser == "ALL"
      final response = await RoleService.selectRole(
        costCenterUser == "ALL" ? savedCardCode : costCenterUser,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> userReportingTo = data['userReportingTo'] ?? [];

        if (userReportingTo.isNotEmpty) {
          List<Map<String, dynamic>> allSalesOpportunities = [];
          List<Future<void>> apiCalls = userReportingTo.map((user) async {
            String usercode = (user['usercode'] ?? '').toString();
            String userReportingcode = (user['userReportingcode'] ?? '').toString();

            final reqData = {
              "costCenter": userReportingcode,
              "startDate": formattedStartDate,
              "endDate": formattedEndDate,
              "slpCode": usercode,
            };

            final res = await DashboardLeadsService.selectDashboardleads(reqData);
            if (res.statusCode == 200) {
              var responseBody = jsonDecode(res.body);
              print('------responseBody------ $responseBody');

              List<Map<String, dynamic>> salesData =
              responseBody.cast<Map<String, dynamic>>();

              // List<Map<String, dynamic>> filteredStatusData =
              // (selectleads == "Assigned")
              //     ? salesData
              //     : salesData
              //     .where((item) =>
              // item['Status']?.toString()?.trim() == selectleads)
              //     .toList();
              List<Map<String, dynamic>> filteredStatusData =
              (selectleads == "Assigned")
                  ? salesData.where((item) {
                final status = item['Status']?.toString()?.trim();
                return status == "Assigned" || status == "Unattended";
              }).toList()
                  : salesData.where((item) {
                final status = item['Status']?.toString()?.trim();
                return status == selectleads;
              }).toList();

              if (filteredStatusData.isNotEmpty) {
                allSalesOpportunities.addAll(filteredStatusData);
              }
            }
          }).toList();

          await Future.wait(apiCalls);

          allSalesOpportunities.sort((a, b) {
            int startA = a['StartDate'] ?? 0;
            int startB = b['StartDate'] ?? 0;
            return startB.compareTo(startA); // Descending
          });

          setState(() {
            DashboardleadsData.clear();
            DashboardleadsData.addAll(allSalesOpportunities);
            FilteredleadsData = List.from(DashboardleadsData);
            countloading = false;
          });
        } else {
          setState(() => countloading = false);
        }
      }

      // ✅ if "All", get total leads directly
      if (selectleads == "All") {
        final totalLeadResponse = await TotalLeadservice.selectTotalLead(
            formattedStartDate, formattedEndDate, data, data, data);

        if (totalLeadResponse.statusCode == 200) {
          var responseBody = jsonDecode(totalLeadResponse.body);
          if (responseBody != null && responseBody.isNotEmpty) {
            setState(() {
              DashboardleadsData =
              List<Map<String, dynamic>>.from(responseBody);
              DashboardleadsData.sort((a, b) {
                int startA = a['StartDate'] ?? 0;
                int startB = b['StartDate'] ?? 0;
                return startB.compareTo(startA); // Descending
              });
              FilteredleadsData = DashboardleadsData; // If "All", no filtering
            });
          }
        }
      }
    } catch (e) {
      setState(() {
        responseMessage = "Error occurred: $e";
        countloading = false;
      });
      print("Error: $e");
    }
  }

  void filterSearchResults(String query) {
    if (query.isEmpty) {
      setState(() {
        FilteredleadsData = DashboardleadsData;
      });
      return;
    }

    setState(() {
      // Function to normalize (remove special characters + lowercase)
      String normalize(String value) =>
          value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();

      final searchQuery = normalize(query);

      FilteredleadsData = DashboardleadsData.where((lead) {
        // Direct fields (case-insensitive)
        final companyName =normalize(lead['CompanyName']?.toString().toLowerCase() ?? '');
        final senderCompany =normalize(lead['SENDER_COMPANY']?.toString().toLowerCase() ?? '');

        // Normalized fields (special character insensitive)
        final normCardName = normalize(lead['CardName']?.toString() ?? '');
        final normCardCode = normalize(lead['CardCode']?.toString() ?? '');
        final normUniqueId = normalize(lead['UNIQUE_QUERY_ID']?.toString() ?? '');
        final normCompanyCode = normalize(lead['CompanyCode']?.toString() ?? '');

        return companyName.contains(query.toLowerCase()) ||
            senderCompany.contains(query.toLowerCase()) ||
            normCardName.contains(searchQuery) ||
            normCardCode.contains(searchQuery) ||
            normUniqueId.contains(searchQuery) ||
            normCompanyCode.contains(searchQuery);
      }).toList();
    });
  }


  void clearSearch() {
    _searchController.clear();
    filterSearchResults('');
  }

  final Color activeColor = Color(0xFFB40028);
  final Color cardColor = Colors.white;
  final Color graycolor = Color(0xFFE1E2E3);
  Future<void> saveFilters(String fromDate, String toDate, String selectedUser,
      String costCenterUser) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('fromDate', fromDate);
    await prefs.setString('toDate', toDate);
    bool changesDropdown = prefs.getBool('changesDropdown') ?? true;
    await prefs.setString('selectedUser', selectedUser);
    await prefs.setString('costCenter', costCenterUser);
  }

  String formatDate(DateTime? date) {
    return date != null ? DateFormat('dd-MM-yyyy').format(date) : '';
  }
  String leadCardCode = "";
  String leadLeadId = "";
  Future<bool> fetchLeadToOppotunityCondition(String code, String leadId) async {
    try {
      final response = await LeadToOpportunityService.LeadToOppotunityCondition(code, leadId);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        if (data.containsKey('value') && data['value'] is List && data['value'].isNotEmpty) {
          var firstItem = data['value'][0];

          leadCardCode = firstItem['CardCode'] ?? "";
          leadLeadId = firstItem['LeadId'] ?? "";

          print("✅ CardCode: $leadCardCode");
          print("✅ LeadId: $leadLeadId");

          // return true if duplicate
          return (leadCardCode == code && leadLeadId == leadId);
        }
      }
    } catch (error) {
      print('❌ Error: $error');
    }
    return false; // default no duplicate
  }

  // void showError(BuildContext context) {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return AlertDialog(
  //         backgroundColor: Colors.white,
  //         title: const Text('Error!'),
  //         content: const Text(
  //           'This lead opportunity already exists.',
  //           style: TextStyle(color: Colors.black, fontSize: 15),
  //         ),
  //         actions: <Widget>[
  //           TextButton(
  //             onPressed: () => Navigator.pop(context),
  //             child: const Text(
  //               'Ok',
  //               style: TextStyle(color: Colors.black, fontSize: 15),
  //             ),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }
  void showError() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Error!'),
          content: Text(
            'This Lead is already converted to opportunity!',
            style: TextStyle(
              color: Colors.black ,
              fontSize: 15,// Customize Ok button text color
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                'Ok',
                style: TextStyle(
                  color: Colors.black ,
                  fontSize: 15,// Customize Ok button text color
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
        // Navigator.pop(context);
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => DashboardScreen(
              // OutstandingId: cardCode,
              // customername: cardName,
            ),
          ),
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xffB40028),
          title: const Text(
            'Leads',
            style: TextStyle(
                fontSize: 22, color: Colors.white, fontFamily: 'Poppins'),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            color: Colors.white,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => DashboardScreen(
                    // OutstandingId: cardCode,
                    // customername: cardName,
                  ),
                ),
              );            },
          ),
        ),
        backgroundColor: const Color(0xffF0F1F5),
        body: Column(
          children: [
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
              child: StatefulBuilder(
                builder: (context, setState) {
                  return TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      filterSearchResults(value);
                    },
                    cursorColor: Color(0xffB40028),
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.fromLTRB(30, 0, 0, 0),
                      border: OutlineInputBorder(
                        borderSide: BorderSide(width: 1.0, color: Colors.white),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(width: 2.0, color: Colors.white),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(width: 2.0, color: Colors.white),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      hintText: 'Search Code or Name',
                      hintStyle: TextStyle(
                        color: Color(0xFF686E72),
                        fontSize: 14,
                        fontFamily: 'Poppins',
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                        icon:
                        Icon(Icons.cancel, color: Color(0xffB40028)),
                        onPressed: clearSearch,
                      )
                          : Icon(Icons.search, color: Color(0xffB40028)),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
              child: GestureDetector(
                onTap: () => _selectDateRange(context),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 4,
                          spreadRadius: 1),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${formatDate(leadStartDate)} to ${formatDate(leadEndDate)}',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Icon(Icons.calendar_month_outlined, color: activeColor),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: horizontalCardData.map((data) {
                    final isSelected = selectleads == data['text'];
                    final cardBgColor =
                    isSelected ? Color(0xFFFFCDD2) : cardColor;
                    return Container(
                      width: 90,
                      height: 90,
                      margin: EdgeInsets.symmetric(horizontal: 2),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        color: cardBgColor,
                        elevation: 4,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: cardBgColor,
                            elevation: 0,
                            padding: EdgeInsets.fromLTRB(0, 5, 0, 5),
                            shape: const RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.all(Radius.circular(15)),
                            ),
                          ),
                          onPressed: () async {
                            var selectedCard = horizontalCardData.firstWhere(
                                  (card) => card['key'] == data['key'],
                              orElse: () => {},
                            );
                            // SharedPreferences prefs = await SharedPreferences.getInstance();
                            // await prefs.setString('selectedLead', selectleads);
                            print('------selectedCard---${selectleads}');

                            if (selectedCard.isNotEmpty) {
                              setState(() {
                                selectleads = selectedCard['text'];
                              });
                              // ✅ Check for "All" instead of cardCode == costCenterUser
                              if (costCenterUser == "ALL") {
                                print("✅ Condition: CostCenterUser = All → calling fetchMultipleData(All)");
                                await fetchMultipleData(costCenterUser!);
                              } else {
                                print("✅ Condition: Default (Not All) → calling fetchMultipleData($costCenterUser)");
                                await fetchSingleData();
                              }
                            }
                            print('******Select Lead******${selectleads}******');

                          },

                          // onPressed: () async {
                          //   var selectedCard = horizontalCardData.firstWhere(
                          //         (card) => card['key'] == data['key'],
                          //     orElse: () => {},
                          //   );
                          //
                          //   if (selectedCard.isNotEmpty) {
                          //     setState(() {
                          //       selectleads = selectedCard['text']; // update UI
                          //     });
                          //
                          //     SharedPreferences prefs = await SharedPreferences.getInstance();
                          //     await prefs.setString('selectedLead', selectleads);
                          //     await prefs.setBool('changesDropdown', true); // ✅ set flag true
                          //
                          //     print("👉 Selected lead stored: $selectleads");
                          //     print("👉 changesDropdown set to true");
                          //
                          //     // ✅ API call logic
                          //     if (costCenterUser == "ALL") {
                          //       await fetchMultipleData(costCenterUser!);
                          //     } else {
                          //       await fetchSingleData();
                          //     }
                          //
                          //     // ✅ Navigate to the next screen (LeadToOpportunity for example)
                          //     // Navigator.push(
                          //     //   context,
                          //     //   MaterialPageRoute(
                          //     //     builder: (context) => LeadToOpportunity(cardName: selectleads),
                          //     //   ),
                          //     // );
                          //   }
                          // },

                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(height: 3),
                              Text(
                                data['text'] == "All"
                                    ? ((data['total']
                                    ?.toString()
                                    ?.trim()
                                    .isEmpty ??
                                    true)
                                    ? '0'
                                    : data['total'].toString())
                                    : ((data['title']
                                    ?.toString()
                                    ?.trim()
                                    .isEmpty ??
                                    true)
                                    ? '0'
                                    : data['title'].toString()),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              // textAlign: TextAlign.center,
                              // style: TextStyle(
                              //     color: Colors.black,
                              //     fontSize: 17,
                              //     fontWeight: FontWeight.bold),
                              // ),
                              SizedBox(height: 3),
                              Text(
                                data['season'],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  // color: _getSeasonColor(data['season']),
                                  color: Color(0xffB40028),
                                  fontSize: 12,
                                  // fontWeight: FontWeight.w700
                                ),
                              ),
                              SizedBox(height: 5),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            SizedBox(
              height: 20,
            ),
            FilteredleadsData.isEmpty && !countloading
                ? Center(
              child: Padding(
                padding: const EdgeInsets.only(
                    top: 150.0), // Add margin at the top
                child: Text(
                  'No Data',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 20,
                    color: Colors.black,
                  ),
                ),
              ),
            )
                : countloading
                ? Padding(
              padding: EdgeInsets.only(top: 50),
              child: Center(
                child: CircularProgressIndicator(
                  color: Color(0xffB40028),
                ),
              ),
            )
                : Expanded(
              child: ListView.builder(
                itemCount:
                FilteredleadsData.length, // Ensure `value` exists
                itemBuilder: (context, index) {
                  var item = FilteredleadsData[index];
                  print('----leads len------${FilteredleadsData.length}');
                  print('----leads len------${FilteredleadsData}');

                  var contactPersonName =
                      item['ContactPerson']?.toString() ?? "null";
                  var leadID = item['UNIQUE_QUERY_ID']?.toString() ?? "null";

                  var cardName =
                      item['CompanyName']?.toString() ?? "null";
                  var region = item['Region']?.toString() ?? "null";
                  var companyName =
                      item['SENDER_COMPANY']?.toString() ?? "null";
                  var cardcode =
                      item['CardCode']?.toString() ?? "null";
                  var leadId =
                  (item['leadID']?.toString().trim().isNotEmpty ==
                      true)
                      ? item['leadID'].toString()
                      : "null";
                  var Segment =
                      item['Segment']?.toString() ?? "null";
                  var ProductList =
                      item['ProductList']?.toString() ?? "null";
                  var Requirement =
                      item['Requirement']?.toString() ?? "null";

                  // var phonenumber = (item['SENDER_MOBILE']?.toString().trim().isNotEmpty == true)
                  //     ? item['SENDER_MOBILE'].toString()
                  //     : "null";
                  var mobilenumber = (item['MobileNumber']
                      ?.toString()
                      .trim()
                      .isNotEmpty ==
                      true)
                      ? item['MobileNumber'].toString()
                      : "null";
                  var state = (item['StateName']
                      ?.toString()
                      .trim()
                      .isNotEmpty ==
                      true)
                      ? item['StateName'].toString()
                      : "null";
                  // var state1 = (item['SENDER_STATE']?.toString().trim().isNotEmpty == true)
                  //     ? item['SENDER_STATE'].toString()
                  //     : "null";
                  var city =
                  (item['City']?.toString().trim().isNotEmpty ==
                      true)
                      ? item['City'].toString()
                      : "null";

                  var requirements1 = (item['Requirement']
                      ?.toString()
                      .trim()
                      .isNotEmpty ==
                      true)
                      ? item['Requirement'].toString()
                      : "null";

                  var sendername =
                      item['SENDER_NAME']?.toString() ?? "null";
                  var city1 =
                      item['SENDER_CITY']?.toString() ?? "null";
                  var state1 =
                      item['SENDER_STATE']?.toString() ?? "null";
                  var requirements2 =
                      item['SUBJECT']?.toString() ?? "null";
                  var phonenumber =
                      item['SENDER_MOBILE']?.toString() ?? "null";
                  String contactPersondata = (contactPersonName != null && contactPersonName.isNotEmpty && contactPersonName != "null")
                      ? contactPersonName
                      : (sendername != null && sendername.isNotEmpty && sendername != "null")
                      ? sendername
                      : "null";
                  String  citydata = (city != null && city.isNotEmpty && city != "null")
                      ? city
                      : (city1 != null && city1.isNotEmpty && city1 != "null")
                      ? city1
                      : "null";
                  final stateData = (state != null && state.isNotEmpty && state != "null")
                      ? state
                      : (state1 != null && state1.isNotEmpty && state1 != "null")
                      ? state1
                      : "null";

                  var FSEName =
                      item['FSEName']?.toString() ?? "null";
                  var FSECode =
                      item['FSCCode']?.toString() ?? "null";
                  var lineId =
                      item['LineId']?.toString() ?? "null";
                  String getValidPhoneNumber(
                      String? primary, String? fallback) {
                    String clean(String? input) {
                      if (input == null) return "";
                      final digits =
                      input.replaceAll(RegExp(r'\D'), '');
                      return (digits.length >= 10)
                          ? digits.substring(digits.length - 10)
                          : "";
                    }

                    String primaryCleaned = clean(primary);
                    if (primaryCleaned.isNotEmpty)
                      return primaryCleaned;

                    String fallbackCleaned = clean(fallback);
                    return fallbackCleaned.isNotEmpty
                        ? fallbackCleaned
                        : "null";

                  }
                  String cardnameData = (cardName != null && cardName.isNotEmpty && cardName != "null")
                      ? cardName
                      : (companyName != null && companyName.isNotEmpty && companyName != "null")
                      ? companyName
                      : "null";
                  String requirementData = (requirements1 != null && requirements1.isNotEmpty && requirements1 != "null")
                      ? requirements1
                      : (requirements2 != null && requirements2.isNotEmpty && requirements2 != "null")
                      ? requirements2
                      : "";
                  var CompanyCode = (item['CompanyCode']
                      ?.toString()
                      .trim()
                      .isNotEmpty ==
                      true)
                      ? item['CompanyCode'].toString()
                      : "null";
                  var bline =
                      item['BLine']?.toString() ?? "null";
                  var qualification =
                      item['Qualification']?.toString() ?? "null";
                  var segment =
                      item['Segment']?.toString() ?? "";
                  var source1Code =
                      item['U_Source']?.toString() ?? "";
                  var source2 =
                      item['Source2']?.toString() ?? "";
                  var status = (item['Status']?.isNotEmpty ?? false)
                      ? item['Status']
                      : "null";
                  var reasonForClosing = (item['ReasonForClosing']?.isNotEmpty ?? false)
                      ? item['ReasonForClosing']
                      : "null";
                  var groupCode = item['GroupCode'] != null ? item['GroupCode'].toString() : "null";
                  var requirement = (item['Requirement']?.isNotEmpty ?? false)
                      ? item['Requirement']
                      : "null";
                  String leadiddata = (CompanyCode != "null" && CompanyCode.isNotEmpty)
                      ? CompanyCode
                      : (leadID != "null" && leadID.isNotEmpty)
                      ? leadID
                      : leadId;

                  var LeadID = item['LeadID']?.toString() ?? "null";
                  var productList = item['ProductList']?.toString() ?? "null";

                  var StartDate = item['StartDate']?.toString() ?? '';
                  if (StartDate != '') {
                    try {
                      int timestamp = int.tryParse(StartDate) ?? 0;
                      DateTime parsedDate = DateTime.fromMillisecondsSinceEpoch(timestamp);
                      StartDate = DateFormat('dd-MM-yyyy').format(parsedDate);
                    } catch (e) {
                      print('Error formatting date: $e');
                    }
                  }

                  var endDate = item['EndDate']?.toString() ?? '';
                  if (endDate != 'null') {
                    try {
                      int timestamp = int.tryParse(endDate) ?? 0;
                      DateTime parsedDate = DateTime.fromMillisecondsSinceEpoch(timestamp);
                      endDate = DateFormat('dd-MM-yyyy').format(parsedDate);
                    } catch (e) {
                      print('Error formatting date: $e');
                    }
                  }
                  var AccDate = item['AcceptedFromDate']?.toString() ?? 'null';
                  if (AccDate != 'null') {
                    try {
                      int timestamp = int.tryParse(AccDate) ?? 0;
                      DateTime parsedDate = DateTime.fromMillisecondsSinceEpoch(timestamp);
                      AccDate = DateFormat('dd-MM-yyyy').format(parsedDate);
                    } catch (e) {
                      print('Error formatting date: $e');
                    }
                  }
                  var AccRemark = item['AcceptedRemarks']?.toString() ?? 'null';

                  print('*************CompanyCode************${StartDate}');
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 5),
                    child: Card(
                      child: Container(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.fromLTRB(
                                0, 10, 0, 0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: () {},
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [

                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Expanded(child:

                                  Container(
                                    margin: const EdgeInsets.fromLTRB(23.0, 0, 0, 0),
                                    child: RichText(
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text: '${cardnameData} ',
                                            style: const TextStyle(
                                              color: Color(0xffB40028),
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Poppins',
                                            ),
                                          ),
                                          TextSpan(
                                            text: '(${leadiddata})',
                                            style: TextStyle(
                                              color: (selectleads != "All") ? Color(0xffB40028): Color(0xffB40028),
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Poppins',
                                              decoration: (selectleads != "All")
                                                  ? TextDecoration.underline
                                                  : TextDecoration.none,
                                            ),
                                            recognizer: (selectleads  != "All")
                                                ? (TapGestureRecognizer()
                                              ..onTap = () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => DashboardLeadBPTab(
                                                      OutstandingId: CompanyCode,
                                                      customername: cardnameData,
                                                    ),
                                                  ),
                                                );
                                              })
                                                : null,
                                          ),
                                        ],
                                      ),
                                    ),
                                  )

                                  ),
                                  if (selectleads == "Assigned" ||
                                      selectleads == "Accepted" ||
                                      (selectleads == "Returned to Marketing" &&
                                          (role == "Admin" || role == "Lead Management"))) ...[
                                    Container(
                                      margin: const EdgeInsets.fromLTRB(0.0, 0, 0, 0),
                                      child: IconButton(
                                        icon: const Icon(Icons.arrow_circle_right_outlined, size: 20.0),
                                        color: const Color(0xffB40028),
                                        onPressed: () {
                                          if (selectleads == "Assigned") {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => DashboardLeadInformation(
                                                  contactname: contactPersondata,
                                                  bpname: cardnameData,
                                                  state: stateData,
                                                  region: region,
                                                  leadId: LeadID,
                                                  City: citydata,
                                                  companyCode: CompanyCode,
                                                  status: status,
                                                  reasonForClosing: reasonForClosing,
                                                ),
                                              ),
                                            );
                                          }
                                          else if (selectleads == "Accepted") {
                                            fetchLeadToOppotunityCondition(CompanyCode, LeadID).then((isDuplicate) {
                                              if (isDuplicate) {
                                                showError();
                                              } else {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => LeadToOpportunity(
                                                      code: CompanyCode,
                                                      cardName: cardnameData,
                                                      contactPerson: contactPersondata,
                                                      id: LeadID,
                                                      requirements: requirementData,
                                                      salesPerson: FSECode?.toString() ?? '',
                                                      qualification: qualification,
                                                      bline: bline,
                                                      segment: segment,
                                                      lineId: lineId,
                                                      source1: source1Code,
                                                      source2: source2,
                                                      groupCode: groupCode,
                                                      category: qualification,
                                                      requirement: requirement,
                                                      StartDate: StartDate,
                                                      productList: productList,
                                                    ),
                                                  ),
                                                );
                                              }
                                            });
                                          }
                                          else if (selectleads == "Returned to Marketing" &&
                                              (role == "Admin" || role == "Lead Management")) {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => DashboardLeadEnquiry(
                                                  cardName: cardnameData,
                                                  id: LeadID,
                                                  code: CompanyCode,
                                                  requirements: requirementData,
                                                  salesPerson: FSECode?.toString() ?? '',
                                                  qualification: qualification,
                                                  bline: bline,
                                                  segment: segment,
                                                  lineId: lineId,
                                                  source1: source1Code,
                                                  source2: source2,
                                                  StartDate: StartDate,
                                                  EndDate: endDate,
                                                  groupCode: groupCode?.toString() ?? '',
                                                  productList: productList,

                                                ),
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ),
                                  ]

                                  // if ((selectleads == "Assigned" ||selectleads == "Accepted" || selectleads == "Returned to Marketing" && role == "Admin" ||role == "Lead Management")) ...[
                                  //   Container(
                                  //     margin: const EdgeInsets.fromLTRB(0.0, 0, 0, 0),
                                  //     child: IconButton(
                                  //       icon: Icon(Icons.arrow_circle_right_outlined, size: 20.0),
                                  //       color: Color(0xffB40028),
                                  //       onPressed: () {
                                  //         if (selectleads == "Assigned") {
                                  //           Navigator.of(context).pop(); // Close current screen
                                  //           Navigator.pushAndRemoveUntil(
                                  //             context,
                                  //             MaterialPageRoute(
                                  //               builder: (context) => DashboardLeadInformation(
                                  //                   contactname: contactPersondata,
                                  //                   bpname: cardnameData,
                                  //                   state: stateData,
                                  //                   region: region,
                                  //                   leadId: LeadID,
                                  //                   City: citydata,
                                  //                   companyCode:CompanyCode,
                                  //                   status:status,
                                  //                   reasonForClosing:reasonForClosing
                                  //               ),
                                  //             ),
                                  //                 (Route<dynamic> route) => false,
                                  //           );
                                  //         }
                                  //         else if (selectleads == "Accepted") {
                                  //           fetchLeadToOppotunityCondition(CompanyCode, LeadID).then((isDuplicate) {
                                  //             if (isDuplicate) {
                                  //               showError(); // 🔴 Alert only
                                  //             } else {
                                  //               Navigator.push(
                                  //                 context,
                                  //                 MaterialPageRoute(
                                  //                   builder: (context) => LeadToOpportunity(
                                  //                     code: CompanyCode,
                                  //                     cardName: cardnameData,
                                  //                     contactPerson: contactPersondata,
                                  //                     id: LeadID,
                                  //                     requirements: requirementData,
                                  //                     salesPerson: FSECode?.toString() ?? '',
                                  //                     qualification: qualification,
                                  //                     bline: bline,
                                  //                     segment: segment,
                                  //                     lineId: lineId,
                                  //                     source1: source1Code,
                                  //                     source2: source2,
                                  //                     groupCode: groupCode,
                                  //                     category: qualification,
                                  //                     requirement: requirement,
                                  //                     StartDate: StartDate,
                                  //                     productList: productList,
                                  //                   ),
                                  //                 ),
                                  //               );
                                  //             }
                                  //           });
                                  //         }
                                  //         else if (selectleads == "Returned to Marketing" && role == "Admin" ||role == "Lead Management") {
                                  //           Navigator.of(context).pop(); // Close current screen
                                  //           Navigator.pushAndRemoveUntil(
                                  //             context,
                                  //             MaterialPageRoute(
                                  //               builder: (context) => DashboardLeadEnquiry(
                                  //                   cardName: cardnameData,
                                  //                   id: LeadID,
                                  //                   code: CompanyCode,
                                  //                   requirements: requirementData,
                                  //                   salesPerson:FSECode?.toString() ?? '',
                                  //                   qualification: qualification,
                                  //                   bline: bline,
                                  //                   segment: segment,
                                  //                   lineId:lineId,
                                  //                   source1:source1Code,
                                  //                   source2:source2,
                                  //                   StartDate:StartDate,
                                  //                 EndDate:endDate,
                                  //                   groupCode:groupCode?.toString() ?? '',
                                  //                   productList:productList,
                                  //
                                  //               ),
                                  //             ),
                                  //                 (Route<dynamic> route) => false,
                                  //           );
                                  //         }
                                  //         // else if (selectleads == "Accepted") {
                                  //         //   Navigator.of(context).pop();
                                  //         //   fetchLeadToOppotunityCondition(CompanyCode,LeadID);// Close current screen
                                  //         //   Navigator.pushAndRemoveUntil(
                                  //         //     context,
                                  //         //     MaterialPageRoute(
                                  //         //       builder: (context) => LeadToOpportunity(
                                  //         //           code: CompanyCode,
                                  //         //           cardName: cardnameData,
                                  //         //           contactPerson: contactPersondata,
                                  //         //           id: LeadID,
                                  //         //           requirements: requirementData,
                                  //         //           salesPerson:FSECode?.toString() ?? '',
                                  //         //           qualification: qualification,
                                  //         //           bline: bline,
                                  //         //           segment: segment,
                                  //         //           lineId:lineId,
                                  //         //           source1:source1Code,
                                  //         //           source2:source2,
                                  //         //           groupCode:groupCode,
                                  //         //           category:qualification,
                                  //         //           requirement:requirement,
                                  //         //           StartDate:StartDate,
                                  //         //           productList:productList
                                  //         //
                                  //         //
                                  //         //       ),
                                  //         //     ),
                                  //         //         (Route<dynamic> route) => false,
                                  //         //   );
                                  //         // }
                                  //
                                  //
                                  //       },
                                  //     ),
                                  //   ),
                                  // ],
                                ],
                              ),
                              // SizedBox(height: 10,),
                              // if(selectleads == "Assign" || selectleads == "Accepted"|| selectleads == "Returned to Marketing"&&role=="Admin"||role=="Lead Management")...[
                              Column(
                                children: [
                                  Divider(color: Color(0xffE7E9EE), thickness: 2,height: 0, ),
                                ],
                              ),
                              // ],
                              // SizedBox(height: 10,),
                              // if(selectleads != "Assign"&& selectleads != "Accepted"&& selectleads != "Returned to Marketing"&& role !="Admin"||role!="Lead Management"&&selectleads != "All"&&selectleads != "Rejected")
                              //   Divider(
                              //     color: Color(0xffE7E9EE),
                              //     thickness:
                              //     2, // Thickness of the divider line
                              //     // height:
                              //     //     10, // Set height to 0 for precise control
                              //   ),
                              SizedBox(
                                height: 5,
                              ),
                              Padding(
                                padding: const EdgeInsets.only(
                                    left: 23.0, right: 16.0),
                                child: Row(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          // Contact Person
                                          Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,
                                            children: [
                                              Text(
                                                '${(contactPersonName != null && contactPersonName.isNotEmpty && contactPersonName != "null") ? contactPersonName : (sendername != null && sendername.isNotEmpty && sendername != "null") ? sendername : "null"}',
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Contact Person",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ],
                                          ),
                                          if(selectleads=="Accepted")...[
                                            SizedBox(height: 10),
                                            //
                                            // // Industry
                                            Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment
                                                  .start,
                                              children: [
                                                Text(
                                                  '${AccDate}',
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                                Text(
                                                  "Accepted Date",
                                                  style: TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 10),
                                          ],
                                          if(selectleads!="All")...[
                                            Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment
                                                  .start,
                                              children: [
                                                Text(
                                                  '${(leadId != null && leadId.isNotEmpty && leadId != "null") ? leadId : (LeadID != null && LeadID.isNotEmpty && LeadID != "null") ? LeadID : "null"}',
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                                Text(
                                                  "Lead ID",
                                                  style: TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment
                                                  .start,
                                              children: [
                                                Text(
                                                  '${(Segment != null && Segment.isNotEmpty && Segment != "null") ? Segment : (Segment != null && Segment.isNotEmpty && Segment != "null") ? Segment : "null"}',
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                                Text(
                                                  "Segment",
                                                  style: TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                              ],
                                            ),

                                          ],
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(height: 1),
                                          Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,
                                            children: [
                                              Text(
                                                getValidPhoneNumber(
                                                    mobilenumber,
                                                    phonenumber),
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              Text(
                                                "Mobile",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ],
                                          ),
                                          if(selectleads=="Accepted")...[
                                            SizedBox(height: 10),
                                            Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment
                                                  .start,
                                              children: [
                                                Text(
                                                  '${AccRemark}',
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                                Text(
                                                  "Remark",
                                                  style: TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                          if(selectleads!="All")...[
                                            Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment
                                                  .start,
                                              children: [
                                                Text(
                                                  '${(productList != null && productList.isNotEmpty && productList != "null") ? productList : (productList != null && productList.isNotEmpty && productList != "null") ? productList : "null"}',
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                                Text(
                                                  "Product List",
                                                  style: TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment
                                                  .start,
                                              children: [
                                                Text(
                                                  '${FSEName}',
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                                Text(
                                                  "Sales Person",
                                                  style: TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 15,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 10),
                                          ],],

                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                    25, 0, 0, 10),
                                child: Text(
                                  '${(requirements1 != null && requirements1.isNotEmpty && requirements1 != "null") ? requirements1 : (requirements2 != null && requirements2.isNotEmpty && requirements2 != "null") ? requirements2 : "null"}',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
