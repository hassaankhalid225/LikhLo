import 'package:material_ui/material_ui.dart';

import '../../core/app_info.dart';
import '../../core/ui.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.about)),
      body: PageBody(
        children: [
          Center(
            child: Image.asset(
              'assets/images/logo.png',
              width: 96,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l.appTitle,
            style: context.text.headlineMedium,
            textAlign: TextAlign.center,
          ),
          Text(l.version(appVersion), textAlign: TextAlign.center),
          const SizedBox(height: 20),
          Text(l.aboutBody, style: context.text.bodyLarge),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.person_outline),
            title: Text(l.developer),
            subtitle: const Text(developerName),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.mail_outline),
            title: Text(l.contact),
            subtitle: const Text(contactEmail),
            trailing: IconButton(
              tooltip: l.copy,
              icon: const Icon(Icons.copy),
              onPressed: () => copyText(context, contactEmail),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.description_outlined),
            title: Text(l.licenses),
            onTap: () => showLicensePage(
              context: context,
              applicationName: l.appTitle,
              applicationVersion: appVersion,
            ),
          ),
        ],
      ),
    );
  }
}
