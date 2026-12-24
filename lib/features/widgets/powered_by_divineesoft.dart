import 'package:divineesoft_gym_pro_app/app/app_colors.dart';
import 'package:divineesoft_gym_pro_app/app/app_theme.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class PoweredByDivineeSoft extends StatefulWidget {
  const PoweredByDivineeSoft({super.key, this.url = 'https://divineesoft.com'});

  final String url;

  @override
  State<PoweredByDivineeSoft> createState() => _PoweredByDivineeSoftState();
}

class _PoweredByDivineeSoftState extends State<PoweredByDivineeSoft> {
  late final TapGestureRecognizer _tap;

  @override
  void initState() {
    super.initState();
    _tap = TapGestureRecognizer()..onTap = _openWebsite;
  }

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  Future<void> _openWebsite() async {
    final uri = Uri.tryParse(widget.url);
    if (uri == null) return;
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text("Couldn't open ${widget.url}")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final base = AppTheme.bodyStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: AppTheme.mutedText.withValues(alpha: 0.65),
      letterSpacing: 1.0,
    );

    return Text.rich(
      TextSpan(
        style: base,
        children: [
          const TextSpan(text: 'Powered by '),
          TextSpan(
            text: 'DivineeSoft Technologies Pvt.Ltd',
            style: base.copyWith(
              color: AppColors.link,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.link,
              decorationThickness: 1.4,
            ),
            recognizer: _tap,
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
