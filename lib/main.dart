import 'package:flutter/material.dart';
import 'package:trade_app/pages/home_page.dart';
import 'package:trade_app/pages/login_page.dart';
import 'controllers/google_auth_controller.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'util.dart';
import 'theme.dart';
import 'package:trade_app/Pages/Home.dart';
import 'package:trade_app/widgets/UserNavBar.dart';
import 'Pages/MyTrades.dart';
import 'widgets/SearchBar.dart' as widgets;
import 'pages/logIn.dart'; 

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());

class MyApp extends StatelessWidget {
  final materialTheme = MaterialTheme(Typography.material2021().black);

  @override
  Widget build(BuildContext context) {

    final brightness = View.of(context).platformDispatcher.platformBrightness;

    TextTheme textTheme = createTextTheme(context, "Roboto", "Poppins");
    MaterialTheme theme = MaterialTheme(textTheme);
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: brightness == Brightness.light ? theme.light() : theme.dark(),
      
      home: UserController.user != null ? const HomePage() : const LoginPage(),

      routes: {
        '/home': (context)=>MyHomePage(title: ''),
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
