import 'package:echoes_of_india_client/echoes_of_india_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../core/labels.dart';
import '../core/theme.dart';
import '../data/providers.dart';
import '../widgets/common.dart';

/// Full-screen sign-in / registration flow backed by Serverpod's email IDP.
///
/// In local development the verification code is printed in the Serverpod
/// server console. No credentials are bundled in the app.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key, this.reason});

  /// Short explanation of why the visitor is being asked to sign in.
  final String? reason;

  static Future<bool> open(BuildContext context, {String? reason}) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => SignInScreen(reason: reason),
      ),
    );
    return result == true;
  }

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  EmailFlowScreen _mode = EmailFlowScreen.login;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final client = ref.watch(clientProvider);
    final isWide = MediaQuery.sizeOf(context).width >= 820;
    return Scaffold(
      backgroundColor: EchoColors.ivory,
      appBar: AppBar(
        title: const EchoWordmark(compact: true, onDark: false),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isWide ? 960 : 480),
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildIntro(isWide: true)),
                      const SizedBox(width: 36),
                      Expanded(child: _buildCard(client)),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildIntro(isWide: false),
                      const SizedBox(height: 18),
                      _buildCard(client),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildIntro({required bool isWide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Overline('Your account'),
        const SizedBox(height: 10),
        Text(
          'Sign in to share a story or open the review desk.',
          style: EchoTheme.serif(
            isWide ? 38 : 28,
            FontWeight.w600,
            height: 1.06,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          widget.reason ??
              'Browsing the map and reading published stories needs no account. '
                  'An account is only used to attach your name to a submission '
                  'and to keep the review desk protected.',
          style: EchoTheme.sans(
            14,
            FontWeight.w400,
            height: 1.6,
            color: EchoColors.stoneDeep,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: EchoColors.goldSoft.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: EchoColors.gold.withValues(alpha: 0.35)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.mark_email_read_outlined,
                  size: 17,
                  color: EchoColors.goldDeep,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Local development: the email verification code is printed in '
                  'the Serverpod server console window. No email is sent.',
                  style: EchoTheme.sans(
                    12.5,
                    FontWeight.w500,
                    height: 1.5,
                    color: EchoColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCard(Client client) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
      decoration: BoxDecoration(
        color: EchoColors.ivoryRaised,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: EchoColors.line),
        boxShadow: [
          BoxShadow(
            color: EchoColors.ink.withValues(alpha: 0.08),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: EchoColors.ivory,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: EchoColors.line),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _ModeTab(
                    label: 'Sign in',
                    selected: _mode == EmailFlowScreen.login,
                    onTap: () => setState(() {
                      _mode = EmailFlowScreen.login;
                      _error = null;
                    }),
                  ),
                ),
                Expanded(
                  child: _ModeTab(
                    label: 'Create account',
                    selected: _mode == EmailFlowScreen.startRegistration,
                    onTap: () => setState(() {
                      _mode = EmailFlowScreen.startRegistration;
                      _error = null;
                    }),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (_error != null) ...[
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: EchoColors.rustSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: EchoColors.rust.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                _error!,
                style: EchoTheme.sans(
                  12.5,
                  FontWeight.w500,
                  height: 1.45,
                  color: EchoColors.rust,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          EmailSignInWidget(
            key: ValueKey(_mode),
            client: client,
            startScreen: _mode,
            onAuthenticated: () {
              if (mounted) Navigator.of(context).pop(true);
            },
            onError: (error) {
              if (!mounted) return;
              setState(() => _error = friendlyError(error));
            },
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? EchoColors.charcoal : Colors.transparent,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: EchoTheme.sans(
              12.5,
              FontWeight.w600,
              height: 1.2,
              letterSpacing: 0.3,
              color: selected ? EchoColors.ivory : EchoColors.stoneDeep,
            ),
          ),
        ),
      ),
    );
  }
}
