import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trade_app/pages/books.dart';
import 'package:trade_app/pages/change_password_page.dart';
import 'package:trade_app/pages/contact_support.dart';
import 'package:trade_app/pages/favorite_trades.dart';
import 'package:trade_app/pages/forgot_password_page.dart';
import 'package:trade_app/pages/my_support_requests.dart';
import 'package:trade_app/pages/profile_management_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:trade_app/view_models/auth_viewmodel.dart';
import 'controllers/auth.dart';
import 'firebase_options.dart';
import 'util.dart';
import 'theme.dart';
import 'package:trade_app/Pages/Home.dart';
import 'package:trade_app/widgets/UserNavBar.dart';
import 'Pages/my_trades.dart';
import 'pages/logIn.dart';
import '../controllers/notification_controller.dart';
void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FcmApi().initNotifications();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
      ],
        child: Consumer<AuthViewModel>(
          builder: (context, authViewModel, child) {
            return const MyApp();
          }
        )
    )
  );

}


class MyApp extends StatefulWidget {

  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  AuthController authController = AuthController();

  @override
  Widget build(BuildContext context) {

    TextTheme textTheme = createTextTheme(context, "Roboto", "Poppins");
    MaterialTheme theme = MaterialTheme(textTheme);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme.light(),
      darkTheme: theme.dark(),
      themeMode: ThemeMode.system,
      home: authController.isLoggedIn ? const MyHomePage(title: '',) : LoginPage(),

      routes: {
        '/home': (context)=>MyHomePage(title: '',),
        '/login':(context)=>LoginPage(),
        '/antiques':(context)=>ProfileManagementPage(),
        '/books':(context)=>Books(),
        '/f':(context)=>FavoriteTradesPage(),
        '/support': (context) => const ContactSupportPage(),
        '/my-support-requests': (context) => const MySupportRequestsPage(),
        '/change_password': (context)=>ChangePasswordPage(),
        '/forgot-password': (context)=>ForgotPasswordPage(),
      },

    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  final List<Widget> _pages = [
    Home(),
    MyTrades(),
    FavoriteTradesPage(),
    ProfileManagementPage(),
  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: UserNavBar(selectedIndex: _selectedIndex, onItemTapped: _onItemTapped,),

    );
  }
}