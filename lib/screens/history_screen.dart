import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/database_helper.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _courses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _chargerHistorique();
  }

  Future<void> _chargerHistorique() async {
    final lesDonnees = await DatabaseHelper.instance.queryAllCourses();
    if (mounted) {
      setState(() {
        _courses = lesDonnees;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: NexgoTheme.primaryColor))
          : _courses.isEmpty
              ? const Center(child: Text("Aucune course dans votre historique."))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _courses.length,
                  itemBuilder: (context, index) {
                    final course = _courses[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            const Hero(
                              tag: 'logo_app_mini',
                              child: CircleAvatar(
                                backgroundColor: NexgoTheme.secondaryColor,
                                child: Icon(Icons.history, color: NexgoTheme.primaryColor),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "${course['depart']} ➔ ${course['destination']}",
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Date : ${course['date']}",
                                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                            Chip(
                              label: Text(course['tarif']),
                              backgroundColor: NexgoTheme.primaryColor.withValues(alpha: 0.2),
                              labelStyle: const TextStyle(color: NexgoTheme.secondaryColor, fontWeight: FontWeight.bold),
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}