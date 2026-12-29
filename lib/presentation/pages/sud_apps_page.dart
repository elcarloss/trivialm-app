import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_constants.dart';

/// Lista de otras aplicaciones SUD enlazadas a sus URLs en Play Store.
class SudAppsPage extends StatelessWidget {
  const SudAppsPage({super.key});

  Future<void> _launch(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      var ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        ok = await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
      if (!ok && messenger.mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('No se pudo abrir el enlace.')),
        );
      }
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Error al abrir enlace: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Otras Aplicaciones SUD')),
      body: ListView.separated(
        itemCount: AppConstants.sudApps.length,
        separatorBuilder: (_, __) =>
            const Divider(height: 1, color: Colors.black12),
        itemBuilder: (context, i) {
          final app = AppConstants.sudApps[i];
          return ListTile(
            leading: const Icon(Icons.android, color: Colors.green),
            title: Text(app.name),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => _launch(context, Uri.parse(app.url)),
          );
        },
      ),
    );
  }
}
