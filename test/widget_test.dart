import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexgo_mob/main.dart';

void main() {
  group('Tests NEXGo MobiL Pro', () {
    
    testWidgets('Vérification des éléments essentiels de la UI', (WidgetTester tester) async {
      // Chargement complet du widget de l'application
      await tester.pumpWidget(const NexgoApp());

      // Vérification que le nom de la marque est affiché dans l'AppBar
      expect(find.text('NEXGo MobiL'), findsWidgets);

      // Vérification de la présence du bouton de réservation via WhatsApp
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('Validation du formulaire vide', (WidgetTester tester) async {
      await tester.pumpWidget(const NexgoApp());

      // On clique sur le bouton sans remplir les champs
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump(); // Déclenche le re-render pour voir l'erreur

      // Vérification que les messages d'erreur de validation s'affichent bien
      expect(find.text('Veuillez saisir votre nom'), findsOneWidget);
    });
  });
}