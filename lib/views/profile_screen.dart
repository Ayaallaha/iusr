import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isEditing = false;
  
  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController emailController;
  late TextEditingController passwordController;
  late TextEditingController dobController;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    
    nameController = TextEditingController(text: user?.name ?? '');
    phoneController = TextEditingController(text: user?.phone ?? '');
    emailController = TextEditingController(text: user?.email ?? '');
    passwordController = TextEditingController(text: user?.password ?? '');
    dobController = TextEditingController(text: user?.dob ?? '');
  }

  void updateProfile() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    bool success = await authProvider.updateProfile(
      nameController.text,
      phoneController.text,
      emailController.text,
      passwordController.text,
      dobController.text,
    );

    if (success) {
      setState(() {
        isEditing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم تحديث الملف الشخصي بنجاح')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل في تحديث الملف الشخصي')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xff2A629A),
        title: Text('حسابي', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(isEditing ? Icons.close : Icons.edit, color: Colors.white),
            onPressed: () {
              setState(() {
                isEditing = !isEditing;
              });
            },
          ),
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          final user = authProvider.currentUser;
          
          if (user == null) {
            return Center(child: Text('يرجى تسجيل الدخول'));
          }

          return SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildField('الاسم الكامل', nameController, isEditing),
                SizedBox(height: 16),
                buildField('رقم الهاتف', phoneController, isEditing),
                SizedBox(height: 16),
                buildField('البريد الإلكتروني', emailController, isEditing),
                SizedBox(height: 16),
                buildField('كلمة المرور', passwordController, isEditing, obscureText: true),
                SizedBox(height: 16),
                buildField('تاريخ الميلاد', dobController, isEditing),
                
                if (isEditing) ...[
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: updateProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xff2A629A),
                      minimumSize: Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text('حفظ التغييرات', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget buildField(String label, TextEditingController controller, bool enabled, {bool obscureText = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 16, color: Colors.grey[600])),
        SizedBox(height: 4),
        TextField(
          controller: controller,
          enabled: enabled,
          obscureText: obscureText && !enabled,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Color(0xff2A629A)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Color(0xff2A629A), width: 1.5),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Color(0xff2A629A)),
            ),
          ),
          style: TextStyle(color: Color(0xff2A629A)),
        ),
      ],
    );
  }
}