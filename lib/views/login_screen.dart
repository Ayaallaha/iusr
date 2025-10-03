import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_provider.dart';
import 'signup_screen.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool hidePassword = true;
  String emailError = '';
  String passwordError = '';

  void validateEmail(String value) {
    setState(() {
      if (value.isEmpty || !value.contains('@') || !value.contains('.')) {
        emailError = 'البريد يجب أن يحتوي على @ و .';
      } else {
        emailError = '';
      }
    });
  }

  void validatePassword(String value) {
    setState(() {
      if (value.length < 5) {
        passwordError = 'كلمة المرور يجب أن تكون 5 أحرف على الأقل';
      } else {
        passwordError = '';
      }
    });
  }

  void handleLogin() async {
    if (emailError.isEmpty && 
        passwordError.isEmpty && 
        emailController.text.isNotEmpty && 
        passwordController.text.isNotEmpty) {
      
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      bool success = await authProvider.login(
        emailController.text, 
        passwordController.text
      );

      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل تسجيل الدخول. تحقق من البيانات')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(height: 50),
            Image.asset(
              'assets/logo.jpeg',
              width: 200,
              height: 200,
              fit: BoxFit.cover,
            ),
            SizedBox(height: 20),
            
            // حقل البريد الإلكتروني
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: 'البريد الإلكتروني',
                labelStyle: TextStyle(color: Color(0xff858585)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Color(0xff858585)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Color(0xff2A629A), width: 1.5),
                ),
              ),
              onChanged: validateEmail,
            ),
            if (emailError.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(emailError, style: TextStyle(color: Colors.red, fontSize: 12)),
              ),
            
            SizedBox(height: 16),
            
            // حقل كلمة المرور
            TextField(
              controller: passwordController,
              obscureText: hidePassword,
              decoration: InputDecoration(
                labelText: 'كلمة المرور',
                labelStyle: TextStyle(color: Color(0xff858585)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Color(0xff858585)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Color(0xff2A629A), width: 1.5),
                ),
                suffixIcon: IconButton(
                  icon: Icon(hidePassword ? Icons.visibility_off : Icons.visibility),
                  onPressed: () {
                    setState(() {
                      hidePassword = !hidePassword;
                    });
                  },
                ),
              ),
              onChanged: validatePassword,
            ),
            if (passwordError.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(passwordError, style: TextStyle(color: Colors.red, fontSize: 12)),
              ),
            
            SizedBox(height: 20),
            
            // زر تسجيل الدخول
            Consumer<AuthProvider>(
              builder: (context, authProvider, child) {
                if (authProvider.isLoading) {
                  return CircularProgressIndicator();
                }
                
                return ElevatedButton(
                  onPressed: handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xff2A629A),
                    minimumSize: Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text('تسجيل الدخول', style: TextStyle(color: Colors.white)),
                );
              },
            ),
            
            SizedBox(height: 70),
            
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SignupScreen()),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: Color(0xff2A629A),
              ),
              child: Text('ليس لديك حساب؟ إنشاء حساب'),
            ),
          ],
        ),
      ),
    );
  }
}