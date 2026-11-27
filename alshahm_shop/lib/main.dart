import 'package:flutter/material.dart';

import 'customer/customer_home.dart';

import 'admin/admin_panel.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';


void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const AlshahmApp());

}



class AlshahmApp extends StatelessWidget {

  const AlshahmApp({super.key});



  @override

  Widget build(BuildContext context) {

    return MaterialApp(

      title: 'أسواق الشهم للطلب',

      theme: ThemeData(

        primarySwatch: Colors.green,

        scaffoldBackgroundColor: Colors.grey[50],

      ),

      debugShowCheckedModeBanner: false,

      home: const EntryNavigation(),

    );

  }

}



class EntryNavigation extends StatelessWidget {

  const EntryNavigation({super.key});



  @override

  Widget build(BuildContext context) {

    return Directionality(

      textDirection: TextDirection.rtl,

      child: Scaffold(

        backgroundColor: Colors.white,

        body: Center(

          child: Padding(

            padding: const EdgeInsets.symmetric(horizontal: 20),

            child: Column(

              mainAxisAlignment: MainAxisAlignment.center,

              children: [

                ClipRRect(

                  borderRadius: BorderRadius.circular(20),

                  child: Image.asset(

                    'assets/logo.jpeg',

                    height: 180,

                    width: 180,

                    fit: BoxFit.cover,

                    errorBuilder: (context, error, stackTrace) {

                      return Container(

                        height: 150,

                        width: 150,

                        color: Colors.green[50],

                        child: const Icon(

                          Icons.shopping_basket,

                          size: 80,

                          color: Colors.green,

                        ),

                      );

                    },

                  ),

                ),

                const SizedBox(height: 30),

                Text(

                  'أسواق الشهم للطلب',

                  style: TextStyle(

                    fontSize: 28,

                    fontWeight: FontWeight.bold,

                    color: Colors.green[800],

                  ),

                ),

                const SizedBox(height: 40),



                // دخول الزبون

                ElevatedButton.icon(

                  icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white),

                  label: const Text(

                    'دخول كتطبيق زبون',

                    style: TextStyle(

                      color: Colors.white,

                      fontSize: 16,

                      fontWeight: FontWeight.bold,

                    ),

                  ),

                  onPressed: () {

                    Navigator.push(

                      context,

                      MaterialPageRoute(

                        builder: (c) => const CustomerHomePage(),

                      ),

                    );

                  },

                  style: ElevatedButton.styleFrom(

                    minimumSize: const Size(280, 55),

                    backgroundColor: Colors.green[700],

                    shape: RoundedRectangleBorder(

                      borderRadius: BorderRadius.circular(12),

                    ),

                  ),

                ),



                const SizedBox(height: 20),



                // دخول الإدارة

                ElevatedButton.icon(

                  icon: const Icon(Icons.admin_panel_settings_outlined, color: Colors.white),

                  label: const Text(

                    'دخول لوحة التحكم',

                    style: TextStyle(

                      color: Colors.white,

                      fontSize: 16,

                      fontWeight: FontWeight.bold,

                    ),

                  ),

                  onPressed: () {

                    Navigator.push(

                      context,

                      MaterialPageRoute(

                        builder: (c) => const AdminLoginPage(),

                      ),

                    );

                  },

                  style: ElevatedButton.styleFrom(

                    minimumSize: const Size(280, 55),

                    backgroundColor: Colors.black87,

                    shape: RoundedRectangleBorder(

                      borderRadius: BorderRadius.circular(12),

                    ),

                  ),

                ),

              ],

            ),

          ),

        ),

      ),

    );

  }

}



class AdminLoginPage extends StatefulWidget {

  const AdminLoginPage({super.key});



  @override

  State<AdminLoginPage> createState() => _AdminLoginPageState();

}



class _AdminLoginPageState extends State<AdminLoginPage> {

  final TextEditingController _passwordController = TextEditingController();



  void _login() {

    if (_passwordController.text == "WALEED@0123") {

      Navigator.pushReplacement(

        context,

        MaterialPageRoute(

          builder: (context) => AdminPanel(),

        ),

      );

    } else {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text('كلمة المرور غير صحيحة!'),

          backgroundColor: Colors.red,

        ),

      );

    }

  }



  @override

  void dispose() {

    _passwordController.dispose();

    super.dispose();

  }



  @override

  Widget build(BuildContext context) {

    return Directionality(

      textDirection: TextDirection.rtl,

      child: Scaffold(

        appBar: AppBar(

          title: const Text('تسجيل دخول الإدارة'),

          backgroundColor: Colors.green[700],

        ),

        body: Center(

          child: SingleChildScrollView(

            padding: const EdgeInsets.all(24.0),

            child: Column(

              mainAxisAlignment: MainAxisAlignment.center,

              children: [

                Icon(

                  Icons.lock_person_outlined,

                  size: 90,

                  color: Colors.green[700],

                ),

                const SizedBox(height: 30),

                SizedBox(

                  width: 300,

                  child: TextField(

                    controller: _passwordController,

                    obscureText: true,

                    textAlign: TextAlign.center,

                    decoration: InputDecoration(

                      hintText: 'كلمة المرور',

                      border: OutlineInputBorder(

                        borderRadius: BorderRadius.circular(12),

                      ),

                    ),

                  ),

                ),

                const SizedBox(height: 30),

                ElevatedButton(

                  onPressed: _login,

                  style: ElevatedButton.styleFrom(

                    minimumSize: const Size(180, 48),

                    backgroundColor: Colors.green[700],

                    shape: RoundedRectangleBorder(

                      borderRadius: BorderRadius.circular(12),

                    ),

                  ),

                  child: const Text(

                    'تسجيل الدخول',

                    style: TextStyle(fontSize: 16, color: Colors.white),

                  ),

                ),

              ],

            ),

          ),

        ),

      ),

    );

  }

} 