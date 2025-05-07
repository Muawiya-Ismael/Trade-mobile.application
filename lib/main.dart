import 'package:flutter/material.dart';
import 'package:trade_app/pages/Trades_page.dart';
import 'package:trade_app/pages/profile_management_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:trade_app/pages/trade_item_details_page.dart';
import 'package:trade_app/widgets/trade_card/trade_card.dart';
import 'firebase_options.dart';
import 'models/item_model.dart';
import 'models/trade_card_model.dart';
import 'util.dart';
import 'theme.dart';
import 'package:trade_app/Pages/Home.dart';
import 'package:trade_app/widgets/UserNavBar.dart';
import 'Pages/MyTrades.dart';
import 'pages/logIn.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp( MyApp());
}

class MyApp extends StatelessWidget {
  //final materialTheme = MaterialTheme(Typography.material2021().black);

  @override
  Widget build(BuildContext context) {

    TextTheme textTheme = createTextTheme(context, "Roboto", "Poppins");
    MaterialTheme theme = MaterialTheme(textTheme);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme.light(),
      darkTheme: theme.dark(),
      themeMode: ThemeMode.system,
      home:TradesPage(), //const LoginPage(),// UserController.user != null ? const MyHomePage(title: '',) :

  // routes: {
  //   '/home': (context)=>MyHomePage(title: '',),
  //   '/login':(context)=>LoginPage(),
  // },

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





