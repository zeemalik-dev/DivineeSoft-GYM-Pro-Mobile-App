// features/webview/screens/check_person_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CheckPersonDialog extends StatefulWidget {
  const CheckPersonDialog({super.key});

  @override
  State<CheckPersonDialog> createState() => _CheckPersonDialogState();
}

class _CheckPersonDialogState extends State<CheckPersonDialog> {
  final _gymIdController = TextEditingController();
  final _userIdController = TextEditingController();

  String? _gymIdError;
  String? _userIdError;
  String? _generalError;

  @override
  void dispose() {
    _gymIdController.dispose();
    _userIdController.dispose();
    super.dispose();
  }

  void _submit() {
    final gymId = _gymIdController.text.trim();
    final userId = _userIdController.text.trim();

    setState(() {
      _gymIdError = null;
      _userIdError = null;
      _generalError = null;
    });

    // Dono khali → error
    if (gymId.isEmpty && userId.isEmpty) {
      setState(() {
        _generalError = 'Please enter either Gym ID & User ID';
      });
      return;
    }

    // Agar dono bhar diye → ek hi select karne ko bolein
    if (gymId.isNotEmpty && userId.isNotEmpty) {
      setState(() {
        _generalError = 'Please enter only ONE — either Gym ID or User ID';
      });
      return;
    }

    // Jo bhara hai wahi return karein
    final value = gymId.isNotEmpty ? gymId : userId;
    Navigator.of(context).pop(value);
  }

  InputDecoration _decoration({
    required String label,
    required String hint,
    required IconData icon,
    String? errorText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: TextStyle(color: Colors.white.withOpacity(0.25)),
      labelStyle: const TextStyle(color: Colors.white60),
      errorText: errorText,
      prefixIcon: Icon(icon, color: Colors.white54),
      filled: true,
      fillColor: Colors.white.withOpacity(0.05),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE53935),
          width: 1.6,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEF5350)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF141922),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 44,
              height: 4.5,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.22),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 22),

            // Icon badge
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFFE53935), Color(0xFFFF7043)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFE53935).withOpacity(0.4),
                    blurRadius: 22,
                  ),
                ],
              ),
              child: const Icon(
                Icons.person_search_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(height: 18),

            const Text(
              'Check as Person',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Enter both the Gym ID and User ID\nto preview the member\'s profile.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.55),
                fontSize: 13,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),

            // ---- Gym ID field ----
            TextField(
              controller: _gymIdController,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\-]')),
              ],
              decoration: _decoration(
                label: 'Gym ID',
                hint: 'e.g. AGL-882334',
                icon: Icons.badge_outlined,
                errorText: _gymIdError,
              ),
              onChanged: (_) {
                if (_generalError != null) {
                  setState(() => _generalError = null);
                }
              },
            ),
            const SizedBox(height: 14),

            
            const SizedBox(height: 14),

            // ---- User ID field ----
            TextField(
              controller: _userIdController,
              textCapitalization: TextCapitalization.characters,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\-]')),
              ],
              decoration: _decoration(
                label: 'User ID',
                hint: 'e.g. USR-100234',
                icon: Icons.person_outline_rounded,
                errorText: _userIdError,
              ),
              onChanged: (_) {
                if (_generalError != null) {
                  setState(() => _generalError = null);
                }
              },
              onSubmitted: (_) => _submit(),
            ),

            // ---- General error ----
            if (_generalError != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF5350).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFFEF5350).withOpacity(0.4),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: Color(0xFFEF5350),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _generalError!,
                        style: const TextStyle(
                          color: Color(0xFFEF5350),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 22),

            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: BorderSide(
                          color: Colors.white.withOpacity(0.18),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE53935), Color(0xFFFF7043)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE53935).withOpacity(0.4),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: _submit,
                        child: const Center(
                          child: Text(
                            'Preview Profile',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}