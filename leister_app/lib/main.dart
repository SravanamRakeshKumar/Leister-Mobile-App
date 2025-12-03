import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:leister_app/Add%20Lead/Add_Lead.dart';
import 'package:leister_app/Approval/leaveRequestApproval.dart';
import 'package:leister_app/Assigned_lead/Assigned_Leads.dart';
import 'package:leister_app/BusinessPartner/BusinessPartner.dart';
import 'package:leister_app/Dashboard.dart';
import 'package:leister_app/Dashboard_Bottom/DashboardLead.dart';
import 'package:leister_app/Dashboard_Bottom/DashboardTodolist/DashboardTodolist.dart';
import 'package:leister_app/Dashboard_Bottom/DashboardTodolist/DashboardTodolistTabbar.dart';
import 'package:leister_app/Dashboard_Bottom/SalesOpportunityLeads.dart';
import 'package:leister_app/Exhibition/Exhibition.dart';
import 'package:leister_app/HRMS/HRMSListView.dart';
import 'package:leister_app/LoginSplash.dart';
import 'package:leister_app/My_Activity/Bottom_All_Activity_screens.dart';
import 'package:leister_app/Payroll/AttendanceScreen/attendance.dart';
import 'package:leister_app/Payroll/AttendanceScreen/attendanceReport.dart';
import 'package:leister_app/Payroll/LeaveRequest/LeaveRequestReport.dart';
import 'package:leister_app/Payroll/PayrollListView.dart';
import 'package:leister_app/Payroll/Payslip/Payslip.dart';
import 'package:leister_app/Product/Product.dart';
import 'package:leister_app/SalesOpportunities/SalesOpportunities.dart';
import 'package:leister_app/SalesOpportunities/SalesOpportunitiesView.dart';
import 'package:leister_app/SalesOpportunities/SalesOpportunityCountView.dart';
import 'package:leister_app/StockAudit/StockEvent.dart';
import 'package:leister_app/TravelManagement/TravelManagementListView.dart';
import 'package:leister_app/TravelManagement/TravelPlan/TravelPlanListView.dart';
import 'package:leister_app/UnAssigned_Lead/UnAssigned_Lead.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'Dashboard_Bottom/Activity/ActivityTabbar/ActivityTabbar.dart';
import 'Dashboard_Bottom/OutStanding/OutStanding.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  await setupLocalNotifications();
  setupFCMListeners();

  FirebaseMessaging messaging = FirebaseMessaging.instance;
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  print('🔔 User granted permission: ${settings.authorizationStatus}');
  String? token = await FirebaseMessaging.instance.getToken();
  print("🔥 FCM Token: $token");
  runApp(MyApp());
}

// Background notification handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("📩 Background Notification: ${message.notification?.title}");
  showNotification(message.notification?.title, message.notification?.body);
}

// Set up FCM Listeners
void setupFCMListeners() {
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print("📩 Foreground Notification: ${message.notification?.title}");
    if (message.notification != null) {
      showLocalNotification(message);
    }
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print("📩 App Opened from Notification: ${message.notification?.title}");
  });
}

// Set up local notifications
Future<void> setupLocalNotifications() async {
  const AndroidInitializationSettings initializationSettingsAndroid =
  AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings =
  InitializationSettings(android: initializationSettingsAndroid);

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);
}

// Show local notification
void showNotification(String? title, String? body) async {
  var androidDetails = const AndroidNotificationDetails(
    "channelId", "channelName",
    importance: Importance.max,
    priority: Priority.high,
    ticker: 'ticker',
    playSound: true,
  );

  var generalNotificationDetails =
  NotificationDetails(android: androidDetails);

  await flutterLocalNotificationsPlugin.show(
      0, title ?? "No Title", body ?? "No Body", generalNotificationDetails);
}

// Show local notification when app is in foreground
void showLocalNotification(RemoteMessage message) async {
  const AndroidNotificationDetails androidPlatformChannelSpecifics =
  AndroidNotificationDetails(
    'high_importance_channel',
    'High Importance Notifications',
    channelDescription: 'Channel for important notifications',
    importance: Importance.max,
    priority: Priority.high,
  );

  const NotificationDetails platformChannelSpecifics =
  NotificationDetails(android: androidPlatformChannelSpecifics);

  await flutterLocalNotificationsPlugin.show(
    0,
    message.notification?.title ?? 'No Title',
    message.notification?.body ?? 'No Body',
    platformChannelSpecifics,
  );
}
class MyApp extends StatelessWidget {

  @override
  String startDate = '';
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dashboard',
      theme: ThemeData(
        fontFamily: 'Poppins',
      ),
      home: LoginSplash(),
      // home: LoginApp(),
      debugShowCheckedModeBanner: false,
      routes: {
        '/AddLead': (context) => AddLead(),
        '/AssignedLead': (context) => AssignedLead(),
        '/Product': (context) => Product(),
        '/UnassignedLead': (context) => UnassignedLead(),
        '/MyActivity': (context) => DailyActivity(),
        '/SalesOpportunity': (context) => SalesOpportunities(),
        '/StockAudit': (context) => Stockevent(),
        '/Exhibition': (context) => Exhibition(),
        '/BusinessPartner': (context) => BusinessPartner(),
        '/Assign': (context) => AssignedLead(),
        '/Outstanding': (context) => OutStanding(),
        // '/LeaveRequestListView': (context) => LeaveRequestListView(),
        '/Attendance': (context) => Attendance(),
        '/PayrollListView': (context) => PayrollListView(),
        '/Payslip': (context) => Payslip(),
        '/DashboardLead': (context) => DashboardLead(),
        '/LeaveRequestApproval': (context) => LeaveRequestApproval(),
        '/AttendanceReport': (context) => AttendanceReport(),
        '/HRMSListView': (context) => HRMSListView(),
        '/TravelManagementListView': (context) => TravelManagementListView(),
        '/OutStanding': (context) => OutStanding(),
        '/ActivityTabbar': (context) => ActivityTabbar(),
        '/SalesOpportunityLeads': (context) => SalesOpportunityLeads(),
        // '/DashboardTodoList': (context) => DashboardTodoList(),
        '/DashboardtodoListTabbar': (context) => DashboardtodoListTabbar(),
        '/DashboardScreen': (context) => DashboardScreen(),
        '/LeaveRequestReport': (context) => LeaveRequestReport(),
        '/TravelPlanListView': (context) => TravelPlanListView(),
        '/SalesOpportunitiesCountView': (context) => SalesOpportunitiesCountView(),
        '/SalesOpportunitiesView': (context) => SalesOpportunitiesView(),



      },
      onUnknownRoute: (settings) {
        // Handle unknown routes and show a custom error page
        return MaterialPageRoute(
          builder: (context) => Scaffold(
            appBar: AppBar(title: Text("Error")),
            body: Center(
              child: Text("Page Not Found", style: TextStyle(fontSize: 24)),
            ),
          ),
        );
      },
    );
  }
}