import 'package:flutter/material.dart';
import 'package:trade_app/pages/create_trade_page.dart';
import 'package:trade_app/pages/logIn.dart';
import 'package:trade_app/pages/trade_item_details_page.dart';
import 'package:trade_app/pages/trade_participated_items_page.dart';
import 'package:trade_app/pages/trades_page.dart';
import 'package:trade_app/pages/profile_management_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'controllers/auth.dart';
import 'firebase_options.dart';
import 'util.dart';
import 'theme.dart';
import 'package:trade_app/Pages/Home.dart';
import 'package:trade_app/widgets/UserNavBar.dart';
import 'Pages/MyTrades.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp( MyApp());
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
      home:TradesPage(), //authController.isLoggedIn ? const MyHomePage(title: '',) : LoginPage(),

      routes: {
        '/home': (context)=>MyHomePage(title: '',),
        '/login':(context)=>LoginPage(),
        '/tradesPage':(context)=>TradesPage(),
        '/createTradePage':(context)=>CreateTradePage(),
        '/TradeParticipatedItemsPage':(context)=>TradeParticipatedItemsPage(items: [],),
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
    Center(child: Text('Favorites')),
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