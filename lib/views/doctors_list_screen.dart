import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/doctor_provider.dart';
import '../controllers/auth_provider.dart';
import '../models/doctor.dart';
import 'book_appointment_screen.dart';

class DoctorsListScreen extends StatefulWidget {
  final String? specialty;

  DoctorsListScreen({this.specialty});

  @override
  _DoctorsListScreenState createState() => _DoctorsListScreenState();
}

class _DoctorsListScreenState extends State<DoctorsListScreen> {
  List<Doctor> doctors = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadDoctors();
  }

  Future<void> loadDoctors() async {
    final doctorProvider = Provider.of<DoctorProvider>(context, listen: false);
    
    if (widget.specialty != null) {
      List<Doctor> result = await doctorProvider.fetchDoctorsBySpecialty(widget.specialty!);
      setState(() {
        doctors = result;
        isLoading = false;
      });
    } else {
      await doctorProvider.fetchDoctors();
      setState(() {
        doctors = doctorProvider.doctors;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xff2A629A),
        title: Text(
          widget.specialty ?? 'قائمة الأطباء',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: doctors.length,
              itemBuilder: (context, index) {
                final doctor = doctors[index];
                return Card(
                  child: Container(
                    decoration: BoxDecoration(color: Colors.white),
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(63),
                                child: Image.asset(
                                  'assets/doctor_photo.jpeg',
                                  width: 126,
                                  height: 126,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      doctor.name,
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    Text(doctor.specialty),
                                    Row(
                                      children: List.generate(
                                        5,
                                        (i) => Icon(
                                          Icons.star,
                                          size: 16,
                                          color: i < doctor.rating.floor()
                                              ? Colors.yellow
                                              : Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 5),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                ElevatedButton(
                                  onPressed: () {
                                    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
                                    if (user != null) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => BookAppointmentScreen(doctor: doctor),
                                        ),
                                      );
                                    }
                                  },
                                  child: Text('حجز', style: TextStyle(color: Colors.white)),
                                  style: ElevatedButton.styleFrom(
                                    minimumSize: Size(
                                        (MediaQuery.of(context).size.width - 36) / 2 - 1.5,
                                        36),
                                    backgroundColor: Color(0xff72C1BC),
                                  ),
                                ),
                                SizedBox(width: 3),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Color(0xffF5F5F5),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  constraints: BoxConstraints(
                                    minWidth:
                                        (MediaQuery.of(context).size.width - 36) / 2 - 1.5,
                                  ),
                                  child: Text(
                                    doctor.workingHours,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}