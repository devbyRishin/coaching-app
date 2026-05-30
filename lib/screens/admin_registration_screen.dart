import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';
import '../services/firebase_service.dart';

class AdminRegistrationScreen extends StatefulWidget {
  const AdminRegistrationScreen({super.key});

  @override
  State<AdminRegistrationScreen> createState() =>
      _AdminRegistrationScreenState();
}

class _AdminRegistrationScreenState extends State<AdminRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  File? _adminPhoto;

  // Controllers
  final _fullName = TextEditingController();
  final _phone = TextEditingController();
  final _instituteName = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _secretCode = TextEditingController();

  String? _selectedRole;
  final adminRoles = ['Owner', 'Principal', 'Manager', 'Co-ordinator'];

  Widget _buildLabel(String text, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(text,
              style: GoogleFonts.lato(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.teal,
                  letterSpacing: 0.5)),
          if (required)
            const Text(' *',
                style: TextStyle(color: AppColors.error, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
    bool required = false,
    bool obscure = false,
    bool showToggle = false,
    VoidCallback? onToggle,
    int maxLength = 100,
    String? Function(String?)? validator,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscure,
        maxLength: maxLength,
        style: GoogleFonts.lato(fontSize: 15, color: AppColors.navy),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.lato(color: AppColors.grey, fontSize: 14),
          filled: true,
          fillColor: AppColors.offWhite,
          counterText: '',
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.teal, width: 1.5)),
          errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.error)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          suffixIcon: showToggle
              ? IconButton(
                  icon: Icon(
                      obscure
                          ? Icons.visibility_rounded
                          : Icons.visibility_off_rounded,
                      color: AppColors.grey),
                  onPressed: onToggle)
              : null,
        ),
        validator: validator ??
            (required
                ? (val) =>
                    val?.isEmpty == true ? 'This field is required' : null
                : null),
      ),
    );
  }

  Widget _buildDropdown(
    String hint,
    String? value,
    List<String> items,
    Function(String?) onChanged, {
    bool required = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
          color: AppColors.offWhite,
          borderRadius: BorderRadius.circular(12)),
      child: DropdownButtonFormField<String>(
        value: value,
        hint: Text(hint,
            style: GoogleFonts.lato(color: AppColors.grey, fontSize: 14)),
        items: items
            .map((item) => DropdownMenuItem(
                value: item,
                child: Text(item,
                    style: GoogleFonts.lato(fontSize: 15))))
            .toList(),
        onChanged: onChanged,
        validator: required
            ? (val) => val == null ? 'Please select a role' : null
            : null,
        decoration: const InputDecoration(
            border: InputBorder.none, counterText: ''),
        style: GoogleFonts.lato(fontSize: 15, color: AppColors.navy),
        dropdownColor: AppColors.white,
        isExpanded: true,
      ),
    );
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final XFile? image = await ImagePicker().pickImage(
        source: source, imageQuality: 70, maxWidth: 800);
    if (image != null) setState(() => _adminPhoto = File(image.path));
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Upload Photo',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      _pickPhoto(ImageSource.camera);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                          color: AppColors.navy,
                          borderRadius: BorderRadius.circular(16)),
                      child: Column(children: [
                        const Icon(Icons.camera_alt_rounded,
                            color: AppColors.gold, size: 36),
                        const SizedBox(height: 8),
                        Text('Camera',
                            style: GoogleFonts.lato(
                                color: AppColors.white,
                                fontWeight: FontWeight.bold)),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      _pickPhoto(ImageSource.gallery);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                          color: AppColors.teal,
                          borderRadius: BorderRadius.circular(16)),
                      child: Column(children: [
                        const Icon(Icons.photo_library_rounded,
                            color: AppColors.white, size: 36),
                        const SizedBox(height: 8),
                        Text('Gallery',
                            style: GoogleFonts.lato(
                                color: AppColors.white,
                                fontWeight: FontWeight.bold)),
                      ]),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    // Verify secret admin code
    if (_secretCode.text.trim() != 'SHYAM2024') {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Invalid admin secret code!',
            style: GoogleFonts.lato()),
        backgroundColor: AppColors.error,
      ));
      return;
    }

    if (_password.text != _confirmPassword.text) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content:
            Text('Passwords do not match', style: GoogleFonts.lato()),
        backgroundColor: AppColors.error,
      ));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      String? photoUrl;
      if (_adminPhoto != null) {
        photoUrl = await FirebaseService.uploadFile(_adminPhoto!,
            'admins/photos/${DateTime.now().millisecondsSinceEpoch}.jpg');
      }

      bool success = await FirebaseService.registerAdmin({
        'fullName': _fullName.text.trim(),
        'phone': _phone.text.trim(),
        'instituteName': _instituteName.text.trim(),
        'address': _address.text.trim(),
        'city': _city.text.trim(),
        'adminRole': _selectedRole ?? 'Owner',
        'photoUrl': photoUrl,
        'password': _password.text.trim(),
      });

      setState(() => _isSubmitting = false);

      if (success && mounted) {
        _showSuccessDialog();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Registration failed. Try again.',
              style: GoogleFonts.lato()),
          backgroundColor: AppColors.error,
        ));
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content:
            Text('Error: ${e.toString()}', style: GoogleFonts.lato()),
        backgroundColor: AppColors.error,
      ));
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: AppColors.navy),
              child: const Icon(Icons.admin_panel_settings_rounded,
                  color: AppColors.gold, size: 48),
            ),
            const SizedBox(height: 16),
            Text('Admin Account Created!',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy)),
            const SizedBox(height: 8),
            Text(
                'Your admin account has been created successfully. Login to access the admin panel.',
                textAlign: TextAlign.center,
                style: GoogleFonts.lato(
                    fontSize: 13, color: AppColors.grey)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                child: Text('Go to Login',
                    style: GoogleFonts.lato(color: AppColors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _fullName.dispose();
    _phone.dispose();
    _instituteName.dispose();
    _address.dispose();
    _city.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _secretCode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        title: Text('Admin Registration',
            style: GoogleFonts.playfairDisplay(
                color: AppColors.gold,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
        iconTheme: const IconThemeData(color: AppColors.white),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Warning box
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.warning.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: AppColors.warning, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Admin registration requires a secret code. Contact the app developer to get the code.',
                        style: GoogleFonts.lato(
                            fontSize: 13, color: AppColors.warning),
                      ),
                    ),
                  ],
                ),
              ),
              // Photo
              Center(
                child: GestureDetector(
                  onTap: _showPhotoOptions,
                  child: Stack(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.greyLight,
                          border:
                              Border.all(color: AppColors.gold, width: 3),
                          image: _adminPhoto != null
                              ? DecorationImage(
                                  image: FileImage(_adminPhoto!),
                                  fit: BoxFit.cover)
                              : null,
                        ),
                        child: _adminPhoto == null
                            ? const Icon(Icons.person_rounded,
                                color: AppColors.navy, size: 48)
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.gold),
                          child: const Icon(Icons.camera_alt_rounded,
                              color: AppColors.navyDark, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildLabel(AppStrings.get('full_name'), required: true),
              _buildTextField(_fullName, 'Enter full name',
                  required: true),
              _buildLabel(AppStrings.get('mobile_number'), required: true),
              _buildTextField(
                _phone,
                '10-digit mobile number',
                keyboardType: TextInputType.phone,
                maxLength: 10,
                required: true,
                validator: (val) {
                  if (val == null || val.isEmpty)
                    return 'Phone is required';
                  if (val.length != 10)
                    return 'Enter valid 10-digit number';
                  return null;
                },
              ),
              _buildLabel('Institute Name', required: true),
              _buildTextField(
                  _instituteName, 'e.g. Shyam Academy',
                  required: true),
              _buildLabel('Admin Role', required: true),
              _buildDropdown('Select Role', _selectedRole, adminRoles,
                  (val) => setState(() => _selectedRole = val),
                  required: true),
              _buildLabel(AppStrings.get('address')),
              _buildTextField(_address, 'Enter address'),
              _buildLabel(AppStrings.get('city')),
              _buildTextField(_city, 'City / Village'),
              const Divider(height: 32),
              _buildLabel(AppStrings.get('password'), required: true),
              _buildTextField(
                _password,
                'Set a strong password',
                obscure: !_showPassword,
                showToggle: true,
                onToggle: () =>
                    setState(() => _showPassword = !_showPassword),
                required: true,
                validator: (val) {
                  if (val == null || val.isEmpty)
                    return 'Password is required';
                  if (val.length < 6)
                    return 'Password must be at least 6 characters';
                  return null;
                },
              ),
              _buildLabel(AppStrings.get('confirm_password'),
                  required: true),
              _buildTextField(
                _confirmPassword,
                'Re-enter password',
                obscure: !_showConfirmPassword,
                showToggle: true,
                onToggle: () => setState(
                    () => _showConfirmPassword = !_showConfirmPassword),
                required: true,
                validator: (val) {
                  if (val == null || val.isEmpty)
                    return 'Please confirm password';
                  if (val != _password.text)
                    return 'Passwords do not match';
                  return null;
                },
              ),
              const Divider(height: 32),
              _buildLabel('Admin Secret Code', required: true),
              _buildTextField(
                _secretCode,
                'Enter secret code provided by developer',
                required: true,
                validator: (val) {
                  if (val == null || val.isEmpty)
                    return 'Secret code is required';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              // Submit button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 4,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                              color: AppColors.white, strokeWidth: 2.5))
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                                Icons.admin_panel_settings_rounded,
                                size: 20),
                            const SizedBox(width: 8),
                            Text('Create Admin Account',
                                style: GoogleFonts.lato(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}