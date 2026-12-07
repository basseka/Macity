import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pulz_app/core/config/supabase_config.dart';
import 'package:pulz_app/core/l10n/locale_provider.dart';
import 'package:pulz_app/core/theme/design_tokens.dart';
import 'package:pulz_app/features/city/state/city_provider.dart';

/// Encart « Deviens partenaire MaCity » posé dans une rubrique (ou une
/// sélection) encore vide : Évasion à Carcassonne, une catégorie Food sans
/// adresse… Un tap ouvre un formulaire (nom de l'établissement + email),
/// envoyé à contact@macity.app par la fonction `partner-request`.
class BecomePartnerCard extends ConsumerWidget {
  /// Rubrique d'où vient la demande (evasion, food, night…), dans le mail.
  final String rubrique;
  final EdgeInsets margin;

  const BecomePartnerCard({
    super.key,
    required this.rubrique,
    this.margin = const EdgeInsets.fromLTRB(18, 4, 18, 24),
  });

  static const _pink = Color(0xFFFF1E8E);
  static const _night = Color(0xFF1A0F2E);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ville = ref.watch(selectedCityProvider);
    return Padding(
      padding: margin,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => BecomePartnerSheet.show(context, rubrique: rubrique, ville: ville),
          child: Ink(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_night, Color(0xFF3A1250)],
              ),
              boxShadow: const [
                BoxShadow(color: Color(0x33000000), blurRadius: 14, offset: Offset(0, 6)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(color: _pink, shape: BoxShape.circle),
                      child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.l10n.bpTitle,
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  context.l10n.bpBody(ville),
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.78),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    gradient: AppGradients.primary,
                    borderRadius: BorderRadius.circular(21),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.l10n.bpCta,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Formulaire : nom de l'établissement + email, puis envoi.
class BecomePartnerSheet extends StatefulWidget {
  final String rubrique;
  final String ville;
  const BecomePartnerSheet({super.key, required this.rubrique, required this.ville});

  static Future<void> show(
    BuildContext context, {
    required String rubrique,
    required String ville,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BecomePartnerSheet(rubrique: rubrique, ville: ville),
    );
  }

  @override
  State<BecomePartnerSheet> createState() => _BecomePartnerSheetState();
}

class _BecomePartnerSheetState extends State<BecomePartnerSheet> {
  static const _pink = Color(0xFFFF1E8E);
  static final _emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  final _nom = TextEditingController();
  final _email = TextEditingController();
  bool _sending = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _nom.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final nom = _nom.text.trim();
    final email = _email.text.trim();
    if (nom.length < 2 || !_emailRe.hasMatch(email)) {
      setState(() => _error = context.l10n.bpInvalid);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _sending = true;
      _error = null;
    });
    var ok = false;
    try {
      final res = await Dio().post<dynamic>(
        '${SupabaseConfig.supabaseUrl}/functions/v1/partner-request',
        data: {
          'nom': nom,
          'email': email,
          'rubrique': widget.rubrique,
          'ville': widget.ville,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${SupabaseConfig.supabaseAnonKey}',
            'apikey': SupabaseConfig.supabaseAnonKey,
          },
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
          validateStatus: (_) => true,
        ),
      );
      ok = res.statusCode == 200;
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      _sent = ok;
      if (!ok) _error = context.l10n.bpError;
    });
  }

  InputDecoration _deco(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _pink, width: 2),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final l = context.l10n;
    return Container(
      padding: EdgeInsets.fromLTRB(22, 14, 22, 22 + bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0x22000000),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (_sent) ...[
              const Icon(Icons.check_circle_rounded, color: _pink, size: 56),
              const SizedBox(height: 12),
              Text(
                l.bpSent,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 18),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(MaterialLocalizations.of(context).closeButtonLabel),
              ),
            ] else ...[
              Text(
                l.bpSheetTitle,
                style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                l.bpSheetBody,
                style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF6B6F66), height: 1.4),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _nom,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: _deco(l.bpName, Icons.storefront_rounded),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: _deco(l.bpEmail, Icons.alternate_email_rounded),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: GoogleFonts.poppins(fontSize: 12.5, color: const Color(0xFFDC2626))),
              ],
              const SizedBox(height: 18),
              SizedBox(
                height: 50,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppGradients.primary,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: TextButton(
                    onPressed: _sending ? null : _send,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                    child: _sending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(
                            l.bpSend,
                            style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
