import 'package:url_launcher/url_launcher.dart';

class WhatsAppService {
  static const String _companyPhone = "243907407722"; 

  static Future<void> sendBookingRequest({
    required String clientName,
    required String departure,
    required String destination,
    String? mapsLink,
  }) async {
    
    String message = 
        "Bonjour *NEXGo MobiL*, je souhaite réserver une course :\n\n"
        "👤 *Client :* $clientName\n"
        "📍 *Départ :* $departure\n"
        "🏁 *Destination :* $destination\n";

    if (mapsLink != null) {
      message += "🗺️ *Position GPS :* $mapsLink\n";
    }

    message += "\nMerci de me confirmer un chauffeur !";

    final Uri httpsUri = Uri.parse(
      "https://wa.me/$_companyPhone?text=${Uri.encodeComponent(message)}"
    );

    final Uri deeplinkUri = Uri.parse(
      "whatsapp://send?phone=$_companyPhone&text=${Uri.encodeComponent(message)}"
    );

    if (await canLaunchUrl(httpsUri)) {
      await launchUrl(httpsUri, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(deeplinkUri)) {
      await launchUrl(deeplinkUri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Impossible d\'ouvrir WhatsApp';
    }
  }
}