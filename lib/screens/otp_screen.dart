import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';
import '../services/firebase_service.dart';
import 'student_dashboard_screen.dart';
import 'staff_dashboard_screen.dart';
import 'admin_dashboard_screen.dart';

class OTPScreen extends StatefulWidget {
  final String phone;
  final String role;
  const OTPScreen({super.key, required this.phone, required this.role});

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  bool _isVerifying = false;
  int _resendSeconds = 30;
  String? _verificationId;

  @override
  void initState() {
    super.initState();
    _sendOTP();
    _startResendTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[0].requestFocus();
    });
  }

  void _sendOTP() async {
    String? id = await FirebaseService.sendOTP(widget.phone);
    setState(() => _verificationId = id);
  }

  void _startResendTimer() async {
    while (_resendSeconds > 0 && mounted) {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) setState(() => _resendSeconds--);
    }
  }

  void _resendOTP() {
    setState(() => _resendSeconds = 30);
    _sendOTP();
    _startResendTimer();
    for (var c in _controllers) c.clear();
    _focusNodes[0].requestFocus();
  }

  void _verifyOTP() async {
    final otp = _controllers.map((c) => c.text).join();
    if (otp.length != 6) {
      _showError('Please enter complete 6-digit OTP');
      return;
    }

    setState(() => _isVerifying = true);

    bool success = false;
    if (_verificationId != null) {
      success =
          await FirebaseService.verifyOTP(_verificationId!, otp);
    } else {
      // For testing without Firebase phone auth
      success = otp == '123456';
    }

    setState(() => _isVerifying = false);

    if (success && mounted) {
      _navigateToDashboard();
    } else {
      _showError('Invalid OTP. Please try again.');
    }
  }

  void _navigateToDashboard() {
    Widget dashboard;
    switch (widget.role) {
      case 'admin':
        dashboard = const AdminDashboardScreen();
        break;
      case 'teacher':
        dashboard = const StaffDashboardScreen();
        break;
      default:
        dashboard = const StudentDashboardScreen();
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => dashboard),
      (route) => false,
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.lato()),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  void dispose() {
    for (var c in _controllers) c.dispose();
    for (var f in _focusNodes) f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.navyDark, AppColors.navy],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                // Back button
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.navyLight.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: AppColors.white.withOpacity(0.1)),
                    ),
                    child: const Icon(Icons.arrow_back_ios_rounded,
                        color: AppColors.white, size: 18),
                  ),
                ),
                const SizedBox(height: 40),
                // Icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.gold.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: AppColors.gold.withOpacity(0.3)),
                  ),
                  child: const Icon(Icons.lock_rounded,
                      color: AppColors.gold, size: 32),
                ),
                const SizedBox(height: 24),
                Text(
                  AppStrings.get('verify_otp'),
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.get('otp_sent'),
                  style: GoogleFonts.lato(
                      fontSize: 14, color: AppColors.grey),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '+91 ${widget.phone}',
                      style: GoogleFonts.lato(
                        fontSize: 16,
                        color: AppColors.gold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Text(
                        'Change',
                        style: GoogleFonts.lato(
                          fontSize: 13,
                          color: AppColors.tealLight,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.tealLight,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 48),
                // OTP boxes
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (i) {
                    return SizedBox(
                      width: 46,
                      height: 56,
                      child: TextField(
                        controller: _controllers[i],
                        focusNode: _focusNodes[i],
                        keyboardType: TextInputType.number,
                        maxLength: 1,
                        textAlign: TextAlign.center,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        style: GoogleFonts.lato(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                        ),
                        decoration: InputDecoration(
                          counterText: '',
                          filled: true,
                          fillColor: AppColors.navyLight.withOpacity(0.4),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: AppColors.white.withOpacity(0.1)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: AppColors.white.withOpacity(0.1)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: AppColors.gold, width: 2),
                          ),
                        ),
                        onChanged: (val) {
                          if (val.isNotEmpty && i < 5) {
                            _focusNodes[i + 1].requestFocus();
                          } else if (val.isEmpty && i > 0) {
                            _focusNodes[i - 1].requestFocus();
                          }
                          // Auto verify when all 6 digits entered
                          if (i == 5 && val.isNotEmpty) {
                            _verifyOTP();
                          }
                        },
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 32),
                // Resend
                Center(
                  child: _resendSeconds > 0
                      ? RichText(
                          text: TextSpan(
                            style: GoogleFonts.lato(
                                color: AppColors.grey, fontSize: 14),
                            children: [
                              TextSpan(
                                  text: AppStrings.get('resend_in') + ' '),
                              TextSpan(
                                text: '${_resendSeconds}s',
                                style: const TextStyle(
                                    color: AppColors.gold,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        )
                      : GestureDetector(
                          onTap: _resendOTP,
                          child: Text(
                            AppStrings.get('resend_otp'),
                            style: GoogleFonts.lato(
                              color: AppColors.gold,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.gold,
                            ),
                          ),
                        ),
                ),
                const Spacer(),
                // Verify button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isVerifying ? null : _verifyOTP,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      foregroundColor: AppColors.navyDark,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 8,
                      shadowColor: AppColors.gold.withOpacity(0.4),
                    ),
                    child: _isVerifying
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                                color: AppColors.navyDark,
                                strokeWidth: 2.5))
                        : Text(
                            AppStrings.get('verify_login'),
                            style: GoogleFonts.lato(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}