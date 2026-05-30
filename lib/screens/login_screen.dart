import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';
import '../services/firebase_service.dart';
import 'otp_screen.dart';
import 'student_admission_screen.dart';
import 'staff_registration_screen.dart';
import 'admin_registration_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = 'student';
  bool _isLoading = false;
  bool _showPassword = false;
  bool _isPasswordMode = false;

  late AnimationController _animController;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  final roles = [
    {'key': 'student', 'label': 'Student', 'labelHi': 'विद्यार्थी', 'labelGu': 'વિદ્યાર્થી', 'icon': Icons.school_rounded},
    {'key': 'teacher', 'label': 'Teacher', 'labelHi': 'शिक्षक', 'labelGu': 'શિક્ષક', 'icon': Icons.person_rounded},
    {'key': 'admin', 'label': 'Admin', 'labelHi': 'एडमिन', 'labelGu': 'એડમિન', 'icon': Icons.admin_panel_settings_rounded},
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _slideAnim = Tween<Offset>(
            begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(
            parent: _animController, curve: Curves.easeOutCubic));
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  String _getRoleLabel(Map role) {
    if (AppStrings.currentLanguage == 'hi') return role['labelHi'];
    if (AppStrings.currentLanguage == 'gu') return role['labelGu'];
    return role['label'];
  }

  void _sendOTP() async {
    if (_phoneController.text.length != 10) {
      _showError('Please enter valid 10-digit mobile number');
      return;
    }
    setState(() => _isLoading = true);
    // Navigate to OTP screen
    setState(() => _isLoading = false);
    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OTPScreen(
            phone: _phoneController.text.trim(),
            role: _selectedRole,
          ),
        ),
      );
    }
  }

  void _loginWithPassword() async {
    if (_phoneController.text.length != 10) {
      _showError('Please enter valid 10-digit mobile number');
      return;
    }
    if (_passwordController.text.isEmpty) {
      _showError('Please enter password');
      return;
    }
    setState(() => _isLoading = true);
    bool success = await FirebaseService.loginWithPassword(
      _phoneController.text.trim(),
      _passwordController.text.trim(),
    );
    setState(() => _isLoading = false);
    if (success && mounted) {
      _navigateToDashboard();
    } else {
      _showError('Invalid phone or password');
    }
  }

  void _navigateToDashboard() {
    // Will be handled after all dashboards are created
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.lato()),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 32),
                    // Back + Logo row
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.navyLight.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.arrow_back_ios_rounded,
                                color: AppColors.white, size: 18),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          width: 50,
                          height: 50,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.white,
                          ),
                          child: const Center(
                            child: Text('S',
                                style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.navy)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Text(
                      AppStrings.get('welcome_back'),
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppStrings.get('login_subtitle'),
                      style: GoogleFonts.lato(
                          fontSize: 14, color: AppColors.grey),
                    ),
                    const SizedBox(height: 36),
                    // Role selector
                    Text(
                      AppStrings.get('login_as'),
                      style: GoogleFonts.lato(
                        fontSize: 12,
                        color: AppColors.tealLight,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: roles.map((role) {
                        final selected = _selectedRole == role['key'];
                        return Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedRole = role['key'] as String),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.gold
                                    : AppColors.navyLight.withOpacity(0.4),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.gold
                                      : AppColors.white.withOpacity(0.1),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    role['icon'] as IconData,
                                    color: selected
                                        ? AppColors.navyDark
                                        : AppColors.white,
                                    size: 24,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _getRoleLabel(role),
                                    style: GoogleFonts.lato(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: selected
                                          ? AppColors.navyDark
                                          : AppColors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 28),
                    // Phone input
                    Text(
                      AppStrings.get('mobile_number'),
                      style: GoogleFonts.lato(
                        fontSize: 12,
                        color: AppColors.tealLight,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.navyLight.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: AppColors.white.withOpacity(0.1)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 18),
                            decoration: BoxDecoration(
                              border: Border(
                                right: BorderSide(
                                    color: AppColors.white.withOpacity(0.1)),
                              ),
                            ),
                            child: Text('+91',
                                style: GoogleFonts.lato(
                                    color: AppColors.gold,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16)),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              maxLength: 10,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              style: GoogleFonts.lato(
                                  color: AppColors.white, fontSize: 16),
                              decoration: InputDecoration(
                                hintText: AppStrings.get('enter_mobile'),
                                hintStyle: GoogleFonts.lato(
                                    color: AppColors.grey, fontSize: 14),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 18),
                                counterText: '',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Password field (shown only in password mode)
                    if (_isPasswordMode) ...[
                      const SizedBox(height: 16),
                      Text(
                        AppStrings.get('password'),
                        style: GoogleFonts.lato(
                          fontSize: 12,
                          color: AppColors.tealLight,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.navyLight.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: AppColors.white.withOpacity(0.1)),
                        ),
                        child: TextField(
                          controller: _passwordController,
                          obscureText: !_showPassword,
                          style: GoogleFonts.lato(
                              color: AppColors.white, fontSize: 16),
                          decoration: InputDecoration(
                            hintText: 'Enter password',
                            hintStyle: GoogleFonts.lato(
                                color: AppColors.grey, fontSize: 14),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 18),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _showPassword
                                    ? Icons.visibility_off_rounded
                                    : Icons.visibility_rounded,
                                color: AppColors.grey,
                              ),
                              onPressed: () => setState(
                                  () => _showPassword = !_showPassword),
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 28),
                    // Main button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading
                            ? null
                            : _isPasswordMode
                                ? _loginWithPassword
                                : _sendOTP,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.navyDark,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 8,
                          shadowColor: AppColors.gold.withOpacity(0.4),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                    color: AppColors.navyDark,
                                    strokeWidth: 2.5))
                            : Text(
                                _isPasswordMode
                                    ? AppStrings.get('login')
                                    : AppStrings.get('send_otp'),
                                style: GoogleFonts.lato(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Toggle password/OTP
                    Center(
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _isPasswordMode = !_isPasswordMode),
                        child: Text(
                          _isPasswordMode
                              ? AppStrings.get('send_otp')
                              : AppStrings.get('login_password'),
                          style: GoogleFonts.lato(
                            color: AppColors.tealLight,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColors.tealLight,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Divider
                    Row(children: [
                      Expanded(
                          child: Divider(
                              color: AppColors.white.withOpacity(0.1))),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('New here?',
                            style: GoogleFonts.lato(
                                color: AppColors.grey, fontSize: 13)),
                      ),
                      Expanded(
                          child: Divider(
                              color: AppColors.white.withOpacity(0.1))),
                    ]),
                    const SizedBox(height: 20),
                    // Registration buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const StudentAdmissionScreen()),
                            ),
                            icon: const Icon(Icons.school_rounded,
                                size: 18),
                            label: Text('Student\nAdmission',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.lato(fontSize: 12)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.white,
                              side: BorderSide(
                                  color: AppColors.white.withOpacity(0.2)),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const StaffRegistrationScreen()),
                            ),
                            icon: const Icon(Icons.person_add_rounded,
                                size: 18),
                            label: Text('Staff\nRegister',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.lato(fontSize: 12)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.white,
                              side: BorderSide(
                                  color: AppColors.white.withOpacity(0.2)),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const AdminRegistrationScreen()),
                            ),
                            icon: const Icon(
                                Icons.admin_panel_settings_rounded,
                                size: 18),
                            label: Text('Admin\nRegister',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.lato(fontSize: 12)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.white,
                              side: BorderSide(
                                  color: AppColors.white.withOpacity(0.2)),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}