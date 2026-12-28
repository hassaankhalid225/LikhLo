import 'package:material_ui/material_ui.dart';

import '../../core/ui.dart';
import 'privacy_policy.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.privacyPolicy)),
      body: PageBody(
        children: [
          for (final (title, body) in privacyPolicy) ...[
            Semantics(
              header: true,
              child: Text(title, style: context.text.titleLarge),
            ),
            const SizedBox(height: 6),
            Text(body, style: context.text.bodyLarge),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }
}
