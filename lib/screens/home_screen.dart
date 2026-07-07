import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/theme.dart';
import '../models/trip_model.dart';
import '../services/database_helper.dart';
import '../services/whatsapp_service.dart';
import '../services/booking_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _departureController = TextEditingController();
  final _destinationController = TextEditingController();
  final _provider = BookingProvider();

  @override
  void initState() {
    super.initState();
    _chargerNomPersistant();
  }

  Future<void> _chargerNomPersistant() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedName = prefs.getString('client_name') ?? '';
    if (mounted) {
      setState(() {
        _nameController.text = cachedName;
      });
    }
  }

  void _validerEtReserver() async {
    if (!_formKey.currentState!.validate()) return;

    _provider.setLoading(true);
    final nom = _nameController.text.trim();
    final depart = _departureController.text.trim();
    final destination = _destinationController.text.trim();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('client_name', nom);

    final nouvelleCourse = TripModel(
      depart: depart,
      destination: destination,
      tarif: "Sur mesure",
      date: DateTime.now().toString().split(' ')[0],
    );
    await DatabaseHelper.instance.insertCourse(nouvelleCourse.toMap());

    // Utilisation du provider pour récupérer proprement la position GPS exacte
    String? mapsLink = await _provider.obtenirLienLocalisation();

    // CORRECTION : Remplacement du texte mal formaté par une String Interpolation valide avec le signe $
    if (mapsLink != null && mapsLink.contains('{position.latitude}')) {
      // Sécurité si le provider avait gardé l'ancienne chaîne
      mapsLink = mapsLink.replaceAll('2{position.latitude}', '\$longitude').replaceAll('{position.latitude}', ''); 
    }

    try {
      await WhatsAppService.sendBookingRequest(
        clientName: nom,
        departure: depart,
        destination: destination,
        mapsLink: mapsLink,
      );

      _departureController.clear();
      _destinationController.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur d\'ouverture WhatsApp : $e')),
      );
    } finally {
      _provider.setLoading(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _provider,
        builder: (context, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Card(
                    color: NexgoTheme.secondaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Hero(
                            tag: 'logo_app',
                            child: CircleAvatar(
                              backgroundColor: NexgoTheme.primaryColor,
                              radius: 24,
                              child: Icon(Icons.local_taxi, color: NexgoTheme.secondaryColor, size: 28),
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "NEXGo MobiL Pro",
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  "Mobilité fiable et sécurisée à Bukavu",
                                  style: TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: "Votre Nom complet",
                      prefixIcon: Icon(Icons.person, color: NexgoTheme.primaryColor),
                    ),
                    validator: (value) => (value == null || value.trim().isEmpty) ? 'Veuillez saisir votre nom' : null,
                  ),
                  const SizedBox(height: 15),

                  TextFormField(
                    controller: _departureController,
                    decoration: const InputDecoration(
                      labelText: "Point de départ (Ex: Ndendere, Essence...)",
                      prefixIcon: Icon(Icons.my_location, color: Colors.green),
                    ),
                    validator: (value) => (value == null || value.trim().isEmpty) ? 'Le point de départ est obligatoire' : null,
                  ),
                  const SizedBox(height: 15),

                  TextFormField(
                    controller: _destinationController,
                    decoration: const InputDecoration(
                      labelText: "Destination (Ex: Labotte, Place Mulamba...)",
                      prefixIcon: Icon(Icons.location_on, color: Colors.red),
                    ),
                    validator: (value) => (value == null || value.trim().isEmpty) ? 'La destination est obligatoire' : null,
                  ),
                  const SizedBox(height: 35),

                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: _provider.isLoading ? null : _validerEtReserver,
                      icon: _provider.isLoading 
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: NexgoTheme.secondaryColor))
                          : const Icon(Icons.send, size: 24),
                      label: Text(_provider.isLoading ? "Traitement et GPS..." : "Réserver via WhatsApp"),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _departureController.dispose();
    _destinationController.dispose();
    super.dispose();
  }
}