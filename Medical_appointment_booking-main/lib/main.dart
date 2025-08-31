import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MediBook',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: FirebaseAuth.instance.currentUser == null
          ? const LoginScreen()
          : const HomeScreen(),
    );
  }
}

// Login Screen
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Future<void> login() async {
    try {
      if (emailController.text.trim() == "admin" && passwordController.text.trim() == "admin") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AdminDashboard()),
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Login failed: $e")),
      );
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      await googleSignIn.signOut();
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) return;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sign-In Failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.teal.shade200, Colors.teal.shade700],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Card(
                elevation: 12,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "MediBook",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal.shade700,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: emailController,
                        decoration: InputDecoration(
                          labelText: "Email or Admin ID",
                          prefixIcon: Icon(Icons.email),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: Colors.grey[200],
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: "Password",
                          prefixIcon: Icon(Icons.lock),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: Colors.grey[200],
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: login,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          backgroundColor: Colors.teal.shade600,
                        ),
                        child: Text("Login", style: TextStyle(fontSize: 16, color: Colors.white)),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: signInWithGoogle,
                        icon: Icon(Icons.g_mobiledata, color: Colors.red),
                        label: Text("Sign in with Google"),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterScreen())),
                        child: Text("Create an Account", style: TextStyle(color: Colors.teal.shade700)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Register Screen
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Future<void> register() async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
        'email': emailController.text.trim(),
        'role': 'Patient',
        'createdAt': FieldValue.serverTimestamp(),
      });
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Registration failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Register"), backgroundColor: Colors.teal),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[200],
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[200],
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: register,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal.shade600,
                padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
              ),
              child: Text("Register", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

// Home Screen
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    await GoogleSignIn().signOut();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text("Welcome, ${user?.displayName ?? user?.email?.split('@')[0] ?? "User"}"),
        backgroundColor: Colors.teal.shade600,
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => signOut(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Book an Appointment", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal.shade800)),
            SizedBox(height: 16),
            Expanded(child: DoctorSelection()),
          ],
        ),
      ),
    );
  }
}

// Doctor Selection
class DoctorSelection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('doctors').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
        final doctors = snapshot.data!.docs;
        return ListView.builder(
          itemCount: doctors.length,
          itemBuilder: (context, index) {
            final doctor = doctors[index].data() as Map<String, dynamic>;
            return Card(
              elevation: 6,
              margin: EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                title: Text(doctor["name"], style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal.shade700)),
                subtitle: Text("Available: ${(doctor["days"] as List).join(", ")}", style: TextStyle(color: Colors.grey[600])),
                trailing: Icon(Icons.arrow_forward_ios, color: Colors.teal),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => BookingScreen(doctor: doctor)),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// Booking Screen
class BookingScreen extends StatefulWidget {
  final Map<String, dynamic> doctor;

  const BookingScreen({super.key, required this.doctor});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String? selectedDay;
  String? selectedSlot;

  Future<int> getSlotCount(String day, String slot) async {
    final query = await FirebaseFirestore.instance
        .collection('appointments')
        .where('doctor', isEqualTo: widget.doctor["name"])
        .where('day', isEqualTo: day)
        .where('slot', isEqualTo: slot)
        .get();
    return query.docs.length;
  }

  Future<void> bookAppointment() async {
    if (selectedDay == null || selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Please select day and slot")));
      return;
    }

    final count = await getSlotCount(selectedDay!, selectedSlot!);
    if (count >= 25) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Slot is full")));
      return;
    }

    final user = FirebaseAuth.instance.currentUser!;
    await FirebaseFirestore.instance.collection('appointments').add({
      'doctor': widget.doctor["name"],
      'day': selectedDay,
      'slot': selectedSlot,
      'patientId': user.uid,
      'patientName': user.displayName ?? user.email?.split('@')[0],
      'timestamp': FieldValue.serverTimestamp(),
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConfirmationScreen(doctor: widget.doctor["name"], day: selectedDay!, slot: selectedSlot!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Book with ${widget.doctor["name"]}"), backgroundColor: Colors.teal.shade600),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Select Day", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal.shade800)),
            DropdownButton<String>(
              value: selectedDay,
              hint: Text("Choose a day"),
              isExpanded: true,
              items: (widget.doctor["days"] as List).map<DropdownMenuItem<String>>((day) {
                return DropdownMenuItem<String>(value: day, child: Text(day));
              }).toList(),
              onChanged: (value) => setState(() => selectedDay = value),
            ),
            SizedBox(height: 16),
            Text("Select Slot", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal.shade800)),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('appointments').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return CircularProgressIndicator();
                return DropdownButton<String>(
                  value: selectedSlot,
                  hint: Text("Choose a slot"),
                  isExpanded: true,
                  items: (widget.doctor["slots"] as List).map<DropdownMenuItem<String>>((slot) {
                    final count = snapshot.data!.docs
                        .where((doc) => doc['doctor'] == widget.doctor["name"] && doc['day'] == selectedDay && doc['slot'] == slot)
                        .length;
                    return DropdownMenuItem<String>(value: slot, child: Text("$slot ($count/25 booked)"));
                  }).toList(),
                  onChanged: (value) => setState(() => selectedSlot = value),
                );
              },
            ),
            SizedBox(height: 24),
            Center(
              child: ElevatedButton(
                onPressed: bookAppointment,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  backgroundColor: Colors.teal.shade600,
                ),
                child: Text("Book Now", style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ),
            SizedBox(height: 16),
            Expanded(child: MyAppointments()),
          ],
        ),
      ),
    );
  }
}

// My Appointments
class MyAppointments extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('appointments').where('patientId', isEqualTo: user.uid).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
        final appointments = snapshot.data!.docs;
        if (appointments.isEmpty) return Text("No appointments booked yet.");
        return ListView.builder(
          itemCount: appointments.length,
          itemBuilder: (context, index) {
            final appointment = appointments[index].data() as Map<String, dynamic>;
            return Card(
              margin: EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                title: Text("Doctor: ${appointment['doctor']}"),
                subtitle: Text("Day: ${appointment['day']} | Slot: ${appointment['slot']}"),
                trailing: IconButton(
                  icon: Icon(Icons.cancel, color: Colors.red),
                  onPressed: () async {
                    await FirebaseFirestore.instance.collection('appointments').doc(appointments[index].id).delete();
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Appointment cancelled")));
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// Confirmation Screen
class ConfirmationScreen extends StatelessWidget {
  final String doctor;
  final String day;
  final String slot;

  const ConfirmationScreen({super.key, required this.doctor, required this.day, required this.slot});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Appointment Confirmed"), backgroundColor: Colors.teal.shade600),
      body: Center(
        child: Card(
          elevation: 12,
          margin: EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 80),
                SizedBox(height: 16),
                Text("Appointment Booked!", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.teal.shade700)),
                SizedBox(height: 16),
                Text("Doctor: $doctor", style: TextStyle(fontSize: 16)),
                Text("Day: $day", style: TextStyle(fontSize: 16)),
                Text("Time: $slot", style: TextStyle(fontSize: 16)),
                SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal.shade600,
                    padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                  ),
                  child: Text("Back to Home", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Admin Dashboard
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final TextEditingController doctorNameController = TextEditingController();
  final TextEditingController daysController = TextEditingController();
  final TextEditingController slotsController = TextEditingController();

  Future<void> addDoctor() async {
    final days = daysController.text.split(',').map((e) => e.trim()).toList();
    final slots = slotsController.text.split(',').map((e) => e.trim()).toList();
    await FirebaseFirestore.instance.collection('doctors').add({
      'name': doctorNameController.text.trim(),
      'days': days,
      'slots': slots,
    });
    doctorNameController.clear();
    daysController.clear();
    slotsController.clear();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Doctor added successfully")));
  }

  Future<void> signOut(BuildContext context) async {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Admin Dashboard"),
        backgroundColor: Colors.teal.shade600,
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => signOut(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Add New Doctor", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            TextField(
              controller: doctorNameController,
              decoration: InputDecoration(labelText: "Doctor Name", border: OutlineInputBorder()),
            ),
            SizedBox(height: 16),
            TextField(
              controller: daysController,
              decoration: InputDecoration(labelText: "Days (comma-separated)", border: OutlineInputBorder()),
            ),
            SizedBox(height: 16),
            TextField(
              controller: slotsController,
              decoration: InputDecoration(labelText: "Slots (comma-separated)", border: OutlineInputBorder()),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: addDoctor,
              child: Text("Add Doctor"),
            ),
            SizedBox(height: 24),
            Text("All Appointments", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('appointments').orderBy('timestamp').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
                  final appointments = snapshot.data!.docs;
                  if (appointments.isEmpty) return Text("No appointments yet.");
                  return ListView.builder(
                    itemCount: appointments.length,
                    itemBuilder: (context, index) {
                      final appointment = appointments[index].data() as Map<String, dynamic>;
                      return Card(
                        margin: EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          title: Text("Doctor: ${appointment['doctor']}"),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Patient: ${appointment['patientName']}"),
                              Text("Day: ${appointment['day']} | Slot: ${appointment['slot']}"),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}