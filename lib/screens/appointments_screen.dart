
import 'package:flutter/material.dart';

import '../contract/service_scope.dart';
import '../contract/keys.dart';
import '../models/appointment.dart';
import '../variant.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() =>
      _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  List<Appointment> appointments = [];
  bool isLoading = true;
  bool startedLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!startedLoading) {
      startedLoading = true;
      loadAppointments();
    }
  }

  Future<void> loadAppointments() async {
    final store = ServiceScope.of(context).store;

    try {
      final result = await store.getAll();

      result.sort((a, b) {
        final comparison = a.date.compareTo(b.date);

        if (comparison != 0) {
          return Variant.sortNewestFirst ? -comparison : comparison;
        }

        return Variant.sortNewestFirst
            ? (b.id ?? 0).compareTo(a.id ?? 0)
            : (a.id ?? 0).compareTo(b.id ?? 0);
      });

      if (!mounted) return;

      setState(() {
        appointments = result;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> deleteAppointment(Appointment appointment) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete appointment'),
        content: const Text(
          'Are you sure you want to delete this appointment?',
        ),
        actions: [
          TextButton(
            key: K.cancelDelete,
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: K.confirmDelete,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (confirm == true) {
      await ServiceScope.of(context).store.delete(appointment.id!);
      if (!mounted) return;
      await loadAppointments();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My appointments'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : appointments.isEmpty
                ? const Center(
                    child: Text(
                      'No bookings yet.',
                      key: K.emptyAppointments,
                    ),
                  )
                : ListView.separated(
                    itemCount: appointments.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final appointment = appointments[index];

                      return Card(
                        key: K.appointmentCard(appointment.id!),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      appointment.patientName,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      appointment.doctorName,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF757575),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      appointment.date,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF757575),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                key: K.appointmentDelete(appointment.id!),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                onPressed: () =>
                                    deleteAppointment(appointment),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
