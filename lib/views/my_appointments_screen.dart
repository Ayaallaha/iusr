import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/appointment_provider.dart';
import '../controllers/auth_provider.dart';

class MyAppointmentsScreen extends StatefulWidget {
  @override
  _MyAppointmentsScreenState createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  @override
  void initState() {
    super.initState();
    loadAppointments();
  }

  Future<void> loadAppointments() async {
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user != null) {
      await Provider.of<AppointmentProvider>(context, listen: false)
          .fetchAppointments(user.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xff2A629A),
        title: Text('المواعيد المحجوزة', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<AppointmentProvider>(
        builder: (context, appointmentProvider, child) {
          if (appointmentProvider.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          if (appointmentProvider.appointments.isEmpty) {
            return Center(
              child: Text(
                'لا توجد مواعيد محجوزة',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            itemCount: appointmentProvider.appointments.length,
            itemBuilder: (context, index) {
              final appointment = appointmentProvider.appointments[index];
              return Card(
                margin: EdgeInsets.all(8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: AssetImage('assets/doctor_photo.jpeg'),
                  ),
                  title: Text('موعد مع ${appointment.doctorName}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('الوقت: ${appointment.time}'),
                      Text('التاريخ: ${appointment.date}'),
                      Text('التخصص: ${appointment.specialty}'),
                      Text('المريض: ${appointment.patientName}'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}