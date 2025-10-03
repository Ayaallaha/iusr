import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_provider.dart';
import 'home_screen.dart';

class SignupScreen extends StatefulWidget {
  @override
  _SignupScreenState createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  
  bool hidePassword = true;
  String nameError = '';
  String phoneError = '';
  String emailError = '';
  String passwordError = '';
  String dobError = '';

  void validateName(String value) {
    setState(() {
      if (value.length < 3) {
        nameError = 'الاسم يجب أن يكون 3 أحرف على الأقل';
      } else {
        nameError = '';
      }
    });
  }

  void validatePhone(String value) {
    setState(() {
      if (value.length != 10) {
        phoneError = 'رقم الهاتف يجب أن يكون 10 أرقام';
      } else {
        phoneError = '';
      }
    });
  }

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

  void validateDob(String value) {
    setState(() {
      if (value.isEmpty) {
        dobError = 'تاريخ الميلاد إجباري';
      } else {
        dobError = '';
      }
    });
  }

  void handleSignup() async {
    if (nameError.isEmpty &&
        phoneError.isEmpty &&
        emailError.isEmpty &&
        passwordError.isEmpty &&
        dobError.isEmpty &&
        nameController.text.isNotEmpty &&
        phoneController.text.isNotEmpty &&
        emailController.text.isNotEmpty &&
        passwordController.text.isNotEmpty &&
        dobController.text.isNotEmpty) {
      
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      bool success = await authProvider.signup(
        nameController.text,
        phoneController.text,
        emailController.text,
        passwordController.text,
        dobController.text,
      );

      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل التسجيل. حاول مرة أخرى')),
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
            Text(
              'إنشاء حساب',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xff2A629A),
              ),
            ),
            SizedBox(height: 20),
            
            // حقل الاسم
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'الاسم الكامل',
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
              onChanged: validateName,
            ),
            if (nameError.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(nameError, style: TextStyle(color: Colors.red, fontSize: 12)),
              ),
            
            SizedBox(height: 16),
            
            // حقل الهاتف
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'رقم الهاتف',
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
              onChanged: validatePhone,
            ),
            if (phoneError.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(phoneError, style: TextStyle(color: Colors.red, fontSize: 12)),
              ),
            
            SizedBox(height: 16),
            
            // حقل البريد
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
            
            SizedBox(height: 16),
            
            // حقل تاريخ الميلاد
            TextField(
              controller: dobController,
              decoration: InputDecoration(
                labelText: 'تاريخ الميلاد (dd/mm/yyyy)',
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
              onChanged: validateDob,
            ),
            if (dobError.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(dobError, style: TextStyle(color: Colors.red, fontSize: 12)),
              ),
            
            SizedBox(height: 20),
            
            // زر التسجيل
            Consumer<AuthProvider>(
              builder: (context, authProvider, child) {
                if (authProvider.isLoading) {
                  return CircularProgressIndicator();
                }
                
                return ElevatedButton(
                  onPressed: handleSignup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xff2A629A),
                    minimumSize: Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text('إنشاء حساب', style: TextStyle(color: Colors.white)),
                );
              },
            ),
            
            SizedBox(height: 60),
            
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: TextButton.styleFrom(
                foregroundColor: Color(0xff2A629A),
              ),
              child: Text('لديك حساب؟ تسجيل الدخول'),
            ),
          ],
        ),
      ),
    );
  }
}