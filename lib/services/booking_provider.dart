import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class BookingProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<String?> obtenirLienLocalisation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    
    if (permission == LocationPermission.deniedForever) return null;

    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
        ),
      ).timeout(const Duration(seconds: 7));
      
      // CORRECTION DU SCRIPT : Remplacement du { erroné par le signe dollar $ pour injecter les coordonnées réelles
      return "https://www.google.com/maps/search/?api=1&query=${position.latitude},${position.longitude}";
    } catch (_) {
      final lastPos = await Geolocator.getLastKnownPosition();
      if (lastPos != null) {
        return "https://www.google.com/maps/search/?api=1&query=${lastPos.latitude},${lastPos.longitude}";
      }
      return null;
    }
  }
}