import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/doctor.dart';
import '../models/appointment.dart';
import '../controllers/appointment_provider.dart';
import '../controllers/auth_provider.dart';
import '../controllers/notification_provider.dart';

class BookAppointmentScreen extends StatefulWidget {
  final Doctor doctor;

  BookAppointmentScreen({required this.doctor});

  @override
  _BookAppointmentScreenState createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final List<String> days = ['الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];
  String? selectedTime;
  String? selectedDay;
  
  final TextEditingController patientNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  bool isProxyBooking = false;

  List<String> generateTimeSlots() {
    List<String> slots = [];
    for (int i = 0; i < 36; i++) {
      final hour = 8 + (i ~/ 2);
      final minute = i % 2 == 0 ? '00' : '30';
      slots.add('ص $hour:$minute');
    }
    return slots;
  }

  void bookAppointment() async {
    if (patientNameController.text.isEmpty || phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('يرجى ملء جميع الحقول')),
      );
      return;
    }

    if (selectedTime == null || selectedDay == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('يرجى اختيار الوقت والتاريخ')),
      );
      return;
    }

    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('يرجى تسجيل الدخول أولاً')),
      );
      return;
    }

    final appointment = Appointment(
      doctorName: widget.doctor.name,
      specialty: widget.doctor.specialty,
      time: selectedTime!,
      date: selectedDay!,
      patientName: patientNameController.text,
      phone: phoneController.text,
      userId: user.id,
    );

    final appointmentProvider = Provider.of<AppointmentProvider>(context, listen: false);
    bool success = await appointmentProvider.bookAppointment(appointment);

    if (success) {
      // إضافة إشعار
      final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
      await notificationProvider.addNotification(
        'موعد جديد',
        'تم حجز موعد مع ${widget.doctor.name} يوم $selectedDay الساعة $selectedTime',
        user.id!,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم حجز الموعد بنجاح')),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل في حجز الموعد')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xff2A629A),
        title: Text(
          'حجز موعد مع ${widget.doctor.name}',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              // معلومات الطبيب
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
                  ],
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: AssetImage('assets/doctor_photo.jpeg'),
                    ),
                    SizedBox(height: 8),
                    Text(
                      widget.doctor.name,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff2A629A),
                      ),
                    ),
                    Text(
                      widget.doctor.specialty,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 16),
              
              // اختيار اليوم
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'اختر اليوم:',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    DropdownButton<String>(
                      isExpanded: true,
                      value: selectedDay,
                      hint: Text('اختر اليوم'),
                      items: days.map((day) {
                        return DropdownMenuItem(
                          value: day,
                          child: Text(day),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedDay = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 16),
              
              // اختيار الوقت
              if (selectedDay != null)
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'اختر الوقت:',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 2,
                        ),
                        itemCount: generateTimeSlots().length,
                        itemBuilder: (context, index) {
                          final time = generateTimeSlots()[index];
                          final isSelected = selectedTime == time;
                          
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedTime = time;
                              });
                            },
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.green : Color(0xff2A629A),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                time,
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              
              SizedBox(height: 16),
              
              // معلومات المريض
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: isProxyBooking,
                          onChanged: (value) {
                            setState(() {
                              isProxyBooking = value!;
                            });
                          },
                        ),
                        Expanded(
                          child: Text('أنا أقوم بالحجز نيابة عن مريض آخر'),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    TextField(
                      controller: patientNameController,
                      decoration: InputDecoration(
                        labelText: 'اسم المريض',
                        labelStyle: TextStyle(color: Color(0xffA6A6A6)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Color(0xff858585)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Color(0xff2A629A), width: 1.5),
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'رقم الهاتف',
                        labelStyle: TextStyle(color: Color(0xffA6A6A6)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Color(0xff858585)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Color(0xff2A629A), width: 1.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 20),
              
              ElevatedButton(
                onPressed: bookAppointment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xff2A629A),
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 32),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  minimumSize: Size(double.infinity, 50),
                ),
                child: Text(
                  'تأكيد الحجز',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}