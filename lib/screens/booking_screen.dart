
import 'package:flutter/material.dart';

import '../contract/service_scope.dart';
import '../contract/keys.dart';
import '../models/appointment.dart';
import '../utils/validators.dart';
import 'appointments_screen.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.city,
  });

  final int doctorId;
  final String doctorName;
  final String city;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final formKey = GlobalKey<FormState>();

  final patientNameController = TextEditingController();
  final phoneController = TextEditingController();
  final dateController = TextEditingController();
  final timeController = TextEditingController();

  bool isSaving = false;

  Future<void> selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date == null) return;

    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    dateController.text = '${date.year}-$month-$day';
  }

  Future<void> selectTime() async {
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.now(),
    builder: (context, child) {
      return Transform.scale(
        scale: 0.85,
        child: child!,
      );
    },
  );

  if (time == null) return;

  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');

  timeController.text = '$hour:$minute';
}

  Future<void> saveBooking() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    final services = ServiceScope.of(context);

    try {
      final appointment = Appointment(
        doctorId: widget.doctorId,
        doctorName: widget.doctorName,
        patientName: patientNameController.text.trim(),
        phone: phoneController.text.trim(),
        date: dateController.text,
        time: timeController.text,
        userEmail: services.auth.currentEmail ?? '',
      );

      await services.store.insert(appointment);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking saved')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const AppointmentsScreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save booking. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    patientNameController.dispose();
    phoneController.dispose();
    dateController.dispose();
    timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teal = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                key: K.bookingDoctorCard,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.doctorName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.city,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF757575),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              TextFormField(
                key: K.patientName,
                controller: patientNameController,
                decoration: const InputDecoration(
                  labelText: 'Patient name',
                  border: OutlineInputBorder(),
                ),
                validator: validatePatientName,
              ),

              const SizedBox(height: 16),

              TextFormField(
                key: K.phone,
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  border: OutlineInputBorder(),
                ),
                validator: validatePhone,
              ),

              const SizedBox(height: 16),

              TextFormField(
                key: K.date,
                controller: dateController,
                readOnly: true,
                onTap: selectDate,
                decoration: const InputDecoration(
                  labelText: 'Date',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                validator: validateDate,
              ),

              const SizedBox(height: 16),

              TextFormField(
                key: K.time,
                controller: timeController,
                readOnly: true,
                onTap: selectTime,
                decoration: const InputDecoration(
                  labelText: 'Time',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.access_time),
                ),
                validator: validateTime,
              ),

              const SizedBox(height: 24),

              SizedBox(
                height: 48,
                child: ElevatedButton(
                  key: K.confirm,
                  onPressed: isSaving ? null : saveBooking,
                  child: Text(isSaving ? 'Saving...' : 'Confirm'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
