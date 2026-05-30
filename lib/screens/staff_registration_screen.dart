import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';
import '../services/firebase_service.dart';

class StaffRegistrationScreen extends StatefulWidget {
  const StaffRegistrationScreen({super.key});

  @override
  State<StaffRegistrationScreen> createState() =>
      _StaffRegistrationScreenState();
}

class _StaffRegistrationScreenState extends State<StaffRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isSubmitting = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  File? _staffPhoto;
  File? _aadharImage;

  // Controllers
  final _fullName = TextEditingController();
  final _dob = TextEditingController();
  final _aadhar = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _phone = TextEditingController();
  final _whatsapp = TextEditingController();
  final _qualification = TextEditingController();
  final _experience = TextEditingController();
  final _joiningDate = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  // Dropdowns
  String? _selectedGender;
  String? _selectedRole;
  List<String> _selectedSubjects = [];
  List<String> _selectedClasses = [];

  final classes = [
    'Nursery', 'Jr KG', 'Sr KG',
    'Class 1', 'Class 2', 'Class 3', 'Class 4', 'Class 5',
    'Class 6', 'Class 7', 'Class 8', 'Class 9', 'Class 10',
  ];

  final subjects = [
    'Mathematics', 'Science', 'English', 'Hindi', 'Gujarati',
    'Social Science', 'Computer', 'Sanskrit', 'Drawing', 'Physical Education',
  ];

  final staffRoles = ['Teacher', 'Assistant Teacher', 'Admin Staff', 'Peon'];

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
            ? (val) => val == null ? 'Please select an option' : null
            : null,
        decoration: const InputDecoration(
            border: InputBorder.none, counterText: ''),
        style: GoogleFonts.lato(fontSize: 15, color: AppColors.navy),
        dropdownColor: AppColors.white,
        isExpanded: true,
      ),
    );
  }

  Widget _buildMultiSelect(
    String title,
    List<String> options,
    List<String> selected,
    Function(List<String>) onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: options.map((opt) {
              final isSelected = selected.contains(opt);
              return GestureDetector(
                onTap: () {
                  List<String> updated = List.from(selected);
                  if (isSelected) {
                    updated.remove(opt);
                  } else {
                    updated.add(opt);
                  }
                  onChanged(updated);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.navy : AppColors.offWhite,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.navy
                          : AppColors.grey.withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    opt,
                    style: GoogleFonts.lato(
                      fontSize: 13,
                      color: isSelected ? AppColors.white : AppColors.navy,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final XFile? image = await ImagePicker().pickImage(
        source: source, imageQuality: 70, maxWidth: 800);
    if (image != null) setState(() => _staffPhoto = File(image.path));
  }

  Future<void> _pickAadhar() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );
    if (result != null) {
      setState(() => _aadharImage = File(result.files.single.path!));
    }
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
    if (_password.text != _confirmPassword.text) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Passwords do not match', style: GoogleFonts.lato()),
        backgroundColor: AppColors.error,
      ));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      String? photoUrl;
      String? aadharUrl;

      if (_staffPhoto != null) {
        photoUrl = await FirebaseService.uploadFile(_staffPhoto!,
            'staff/photos/${DateTime.now().millisecondsSinceEpoch}.jpg');
      }
      if (_aadharImage != null) {
        aadharUrl = await FirebaseService.uploadFile(_aadharImage!,
            'staff/aadhar/${DateTime.now().millisecondsSinceEpoch}.jpg');
      }

      bool success = await FirebaseService.registerStaff({
        'fullName': _fullName.text.trim(),
        'dob': _dob.text.trim(),
        'gender': _selectedGender,
        'aadhar': _aadhar.text.trim(),
        'aadharImageUrl': aadharUrl,
        'address': _address.text.trim(),
        'city': _city.text.trim(),
        'phone': _phone.text.trim(),
        'whatsapp': _whatsapp.text.trim(),
        'qualification': _qualification.text.trim(),
        'experience': _experience.text.trim(),
        'joiningDate': _joiningDate.text.trim(),
        'subjects': _selectedSubjects,
        'classes': _selectedClasses,
        'role': _selectedRole ?? 'teacher',
        'photoUrl': photoUrl,
        'password': _password.text.trim(),
      });

      setState(() => _isSubmitting = false);

      if (success && mounted) {
        _showSuccessDialog();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:
              Text('Registration failed. Try again.', style: GoogleFonts.lato()),
          backgroundColor: AppColors.error,
        ));
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: ${e.toString()}', style: GoogleFonts.lato()),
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
            const Icon(Icons.check_circle_rounded,
                color: AppColors.success, size: 72),
            const SizedBox(height: 16),
            Text('Registration Successful!',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy)),
            const SizedBox(height: 8),
            Text('Your account has been created. Login to continue.',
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
    _dob.dispose();
    _aadhar.dispose();
    _address.dispose();
    _city.dispose();
    _phone.dispose();
    _whatsapp.dispose();
    _qualification.dispose();
    _experience.dispose();
    _joiningDate.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        title: Text(AppStrings.get('register_staff'),
            style: GoogleFonts.playfairDisplay(
                color: AppColors.gold,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
        iconTheme: const IconThemeData(color: AppColors.white),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Progress bar
            Container(
              color: AppColors.navy,
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                children: List.generate(3, (i) {
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(right: 4),
                      height: 4,
                      decoration: BoxDecoration(
                        color: i <= _currentPage
                            ? AppColors.gold
                            : AppColors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
            ),
            // Page labels
            Container(
              color: AppColors.navy,
              padding:
                  const EdgeInsets.only(left: 24, right: 24, bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _pageLabel('Personal Info', 0),
                  _pageLabel('Professional', 1),
                  _pageLabel('Security', 2),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  _buildPage1(),
                  _buildPage2(),
                  _buildPage3(),
                ],
              ),
            ),
            // Navigation
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              color: AppColors.white,
              child: Row(
                children: [
                  if (_currentPage > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _pageController.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.navy,
                          side: const BorderSide(color: AppColors.navy),
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text('Back',
                            style: GoogleFonts.lato(
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                  if (_currentPage > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _isSubmitting
                          ? null
                          : () {
                              if (_currentPage < 2) {
                                _pageController.nextPage(
                                    duration:
                                        const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut);
                              } else {
                                _submitForm();
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.navy,
                        foregroundColor: AppColors.white,
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  color: AppColors.white, strokeWidth: 2))
                          : Text(
                              _currentPage < 2
                                  ? 'Next'
                                  : AppStrings.get('submit'),
                              style: GoogleFonts.lato(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pageLabel(String label, int index) {
    return Text(label,
        style: GoogleFonts.lato(
            fontSize: 11,
            color: _currentPage == index
                ? AppColors.gold
                : AppColors.white.withOpacity(0.5),
            fontWeight: _currentPage == index
                ? FontWeight.bold
                : FontWeight.normal));
  }

  // PAGE 1 - Personal Info
  Widget _buildPage1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Photo
          Center(
            child: GestureDetector(
              onTap: _showPhotoOptions,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.greyLight,
                  border: Border.all(color: AppColors.navy, width: 2),
                  image: _staffPhoto != null
                      ? DecorationImage(
                          image: FileImage(_staffPhoto!),
                          fit: BoxFit.cover)
                      : null,
                ),
                child: _staffPhoto == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.camera_alt_rounded,
                              color: AppColors.navy, size: 28),
                          Text('Photo',
                              style: GoogleFonts.lato(
                                  fontSize: 11,
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.bold)),
                        ],
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildLabel(AppStrings.get('full_name'), required: true),
          _buildTextField(_fullName, 'Enter full name', required: true),
          _buildLabel(AppStrings.get('dob'), required: true),
          GestureDetector(
            onTap: () async {
              DateTime? picked = await showDatePicker(
                context: context,
                initialDate: DateTime(1990),
                firstDate: DateTime(1960),
                lastDate: DateTime.now(),
                builder: (context, child) => Theme(
                  data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                          primary: AppColors.navy,
                          onPrimary: AppColors.white)),
                  child: child!,
                ),
              );
              if (picked != null) {
                _dob.text = '${picked.day}/${picked.month}/${picked.year}';
              }
            },
            child: AbsorbPointer(
                child: _buildTextField(_dob, 'DD/MM/YYYY',
                    required: true)),
          ),
          _buildLabel(AppStrings.get('gender'), required: true),
          _buildDropdown('Select Gender', _selectedGender,
              ['Male', 'Female', 'Other'],
              (val) => setState(() => _selectedGender = val),
              required: true),
          _buildLabel(AppStrings.get('aadhar')),
          _buildTextField(_aadhar, 'Enter Aadhar number',
              keyboardType: TextInputType.number, maxLength: 12),
          // Aadhar image upload
          _buildLabel(AppStrings.get('upload_aadhar')),
          GestureDetector(
            onTap: _pickAadhar,
            child: Container(
              width: double.infinity,
              height: 100,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.offWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.grey.withOpacity(0.3),
                    style: _aadharImage == null
                        ? BorderStyle.solid
                        : BorderStyle.solid),
              ),
              child: _aadharImage != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(_aadharImage!, fit: BoxFit.cover))
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.upload_file_rounded,
                            color: AppColors.teal, size: 32),
                        const SizedBox(height: 6),
                        Text('Tap to upload Aadhar card image',
                            style: GoogleFonts.lato(
                                color: AppColors.grey, fontSize: 13)),
                      ],
                    ),
            ),
          ),
          _buildLabel(AppStrings.get('address'), required: true),
          _buildTextField(_address, 'Enter full address',
              required: true),
          _buildLabel(AppStrings.get('city'), required: true),
          _buildTextField(_city, 'City / Village', required: true),
          _buildLabel(AppStrings.get('mobile_number'), required: true),
          _buildTextField(_phone, '10-digit mobile number',
              keyboardType: TextInputType.phone,
              maxLength: 10,
              required: true),
          _buildLabel('WhatsApp Number'),
          _buildTextField(_whatsapp, 'WhatsApp number',
              keyboardType: TextInputType.phone, maxLength: 10),
        ],
      ),
    );
  }

  // PAGE 2 - Professional Info
  Widget _buildPage2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel('Staff Role', required: true),
          _buildDropdown('Select Role', _selectedRole, staffRoles,
              (val) => setState(() => _selectedRole = val),
              required: true),
          _buildLabel(AppStrings.get('qualification'), required: true),
          _buildTextField(_qualification, 'e.g. B.Ed, M.Sc',
              required: true),
          _buildLabel(AppStrings.get('experience')),
          _buildTextField(_experience, 'Years of experience',
              keyboardType: TextInputType.number),
          _buildLabel(AppStrings.get('joining_date'), required: true),
          GestureDetector(
            onTap: () async {
              DateTime? picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
                builder: (context, child) => Theme(
                  data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                          primary: AppColors.navy,
                          onPrimary: AppColors.white)),
                  child: child!,
                ),
              );
              if (picked != null) {
                _joiningDate.text =
                    '${picked.day}/${picked.month}/${picked.year}';
              }
            },
            child: AbsorbPointer(
                child: _buildTextField(_joiningDate, 'DD/MM/YYYY',
                    required: true)),
          ),
          _buildLabel(AppStrings.get('subjects_taught')),
          _buildMultiSelect(
            'Subjects',
            subjects,
            _selectedSubjects,
            (val) => setState(() => _selectedSubjects = val),
          ),
          _buildLabel(AppStrings.get('classes_handled')),
          _buildMultiSelect(
            'Classes',
            classes,
            _selectedClasses,
            (val) => setState(() => _selectedClasses = val),
          ),
        ],
      ),
    );
  }

  // PAGE 3 - Security (Password)
  Widget _buildPage3() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: AppColors.teal.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.teal.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_rounded,
                    color: AppColors.teal, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Set a strong password. You will use this to login with your mobile number.',
                    style: GoogleFonts.lato(
                        fontSize: 13, color: AppColors.teal),
                  ),
                ),
              ],
            ),
          ),
          _buildLabel(AppStrings.get('password'), required: true),
          _buildTextField(
            _password,
            'Enter password (min 6 characters)',
            obscure: !_showPassword,
            showToggle: true,
            onToggle: () => setState(() => _showPassword = !_showPassword),
            required: true,
            validator: (val) {
              if (val == null || val.isEmpty) return 'Password is required';
              if (val.length < 6) return 'Password must be at least 6 characters';
              return null;
            },
          ),
          _buildLabel(AppStrings.get('confirm_password'), required: true),
          _buildTextField(
            _confirmPassword,
            'Re-enter password',
            obscure: !_showConfirmPassword,
            showToggle: true,
            onToggle: () => setState(
                () => _showConfirmPassword = !_showConfirmPassword),
            required: true,
            validator: (val) {
              if (val == null || val.isEmpty) return 'Please confirm password';
              if (val != _password.text) return 'Passwords do not match';
              return null;
            },
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.navy.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Password Requirements:',
                    style: GoogleFonts.lato(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navy)),
                const SizedBox(height: 8),
                _passwordRule('At least 6 characters'),
                _passwordRule('Use letters and numbers'),
                _passwordRule('Avoid using your phone number'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _passwordRule(String rule) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline_rounded,
              color: AppColors.teal, size: 16),
          const SizedBox(width: 8),
          Text(rule,
              style: GoogleFonts.lato(
                  fontSize: 12, color: AppColors.grey)),
        ],
      ),
    );
  }
}