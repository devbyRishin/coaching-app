import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';
import '../services/firebase_service.dart';

class StudentAdmissionScreen extends StatefulWidget {
  const StudentAdmissionScreen({super.key});

  @override
  State<StudentAdmissionScreen> createState() => _StudentAdmissionScreenState();
}

class _StudentAdmissionScreenState extends State<StudentAdmissionScreen> {
  final _formKey = GlobalKey<FormState>();
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isSubmitting = false;
  File? _studentPhoto;

  // Controllers
  final _fullName = TextEditingController();
  final _dob = TextEditingController();
  final _aadhar = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _pincode = TextEditingController();
  final _prevSchool = TextEditingController();
  final _fatherName = TextEditingController();
  final _fatherPhone = TextEditingController();
  final _fatherOccupation = TextEditingController();
  final _motherName = TextEditingController();
  final _motherPhone = TextEditingController();
  final _whatsapp = TextEditingController();

  // Dropdowns
  String? _selectedGender;
  String? _selectedClass;
  String? _selectedMedium;
  String? _selectedPrevClass;

  final classes = [
    'Nursery', 'Jr KG', 'Sr KG',
    'Class 1', 'Class 2', 'Class 3', 'Class 4', 'Class 5',
    'Class 6', 'Class 7', 'Class 8', 'Class 9', 'Class 10',
  ];

  final mediums = ['English', 'Hindi', 'Gujarati'];

  Widget _buildLabel(String text, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            text,
            style: GoogleFonts.lato(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.teal,
              letterSpacing: 0.5,
            ),
          ),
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
    int maxLength = 100,
    String? Function(String?)? validator,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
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
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: AppColors.teal, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.error),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        validator: validator ??
            (required
                ? (val) => val?.isEmpty == true ? 'This field is required' : null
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
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        hint: Text(hint,
            style: GoogleFonts.lato(color: AppColors.grey, fontSize: 14)),
        items: items
            .map((item) => DropdownMenuItem(
                  value: item,
                  child: Text(item, style: GoogleFonts.lato(fontSize: 15)),
                ))
            .toList(),
        onChanged: onChanged,
        validator: required
            ? (val) => val == null ? 'Please select an option' : null
            : null,
        decoration: const InputDecoration(
          border: InputBorder.none,
          counterText: '',
        ),
        style: GoogleFonts.lato(fontSize: 15, color: AppColors.navy),
        dropdownColor: AppColors.white,
        isExpanded: true,
      ),
    );
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: source,
      imageQuality: 70,
      maxWidth: 800,
    );
    if (image != null) {
      setState(() => _studentPhoto = File(image.path));
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStrings.get('upload_photo'),
              style: GoogleFonts.playfairDisplay(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
              ),
            ),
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
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.camera_alt_rounded,
                              color: AppColors.gold, size: 36),
                          const SizedBox(height: 8),
                          Text(
                            AppStrings.get('take_selfie'),
                            style: GoogleFonts.lato(
                              color: AppColors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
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
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.photo_library_rounded,
                              color: AppColors.white, size: 36),
                          const SizedBox(height: 8),
                          Text(
                            'Gallery',
                            style: GoogleFonts.lato(
                              color: AppColors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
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
    if (_studentPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please take a student photo',
              style: GoogleFonts.lato()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // Upload photo
      String? photoUrl;
      if (_studentPhoto != null) {
        photoUrl = await FirebaseService.uploadFile(
          _studentPhoto!,
          'students/photos/${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
      }

      // Submit admission
      String? admissionNo = await FirebaseService.submitAdmission({
        'fullName': _fullName.text.trim(),
        'dob': _dob.text.trim(),
        'gender': _selectedGender,
        'aadhar': _aadhar.text.trim(),
        'address': _address.text.trim(),
        'city': _city.text.trim(),
        'pincode': _pincode.text.trim(),
        'className': _selectedClass,
        'medium': _selectedMedium,
        'prevSchool': _prevSchool.text.trim(),
        'prevClass': _selectedPrevClass,
        'fatherName': _fatherName.text.trim(),
        'fatherPhone': _fatherPhone.text.trim(),
        'fatherOccupation': _fatherOccupation.text.trim(),
        'motherName': _motherName.text.trim(),
        'motherPhone': _motherPhone.text.trim(),
        'whatsapp': _whatsapp.text.trim(),
        'photoUrl': photoUrl,
      });

      setState(() => _isSubmitting = false);

      if (admissionNo != null && mounted) {
        _showSuccessDialog(admissionNo);
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}',
                style: GoogleFonts.lato()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showSuccessDialog(String admissionNo) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_rounded,
                color: AppColors.success, size: 72),
            const SizedBox(height: 16),
            Text(
              AppStrings.get('admission_success'),
              style: GoogleFonts.playfairDisplay(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Admission No: $admissionNo',
              style: GoogleFonts.lato(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.teal,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'SMS confirmation sent to registered mobile number.',
              textAlign: TextAlign.center,
              style: GoogleFonts.lato(
                  fontSize: 13, color: AppColors.grey),
            ),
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
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text('Done',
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
    _pincode.dispose();
    _prevSchool.dispose();
    _fatherName.dispose();
    _fatherPhone.dispose();
    _fatherOccupation.dispose();
    _motherName.dispose();
    _motherPhone.dispose();
    _whatsapp.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        title: Text(
          AppStrings.get('new_admission'),
          style: GoogleFonts.playfairDisplay(
            color: AppColors.gold,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.white),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Progress indicator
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
              padding: const EdgeInsets.only(left: 24, right: 24, bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _pageLabel('Personal Info', 0),
                  _pageLabel('Class Info', 1),
                  _pageLabel('Parent Info', 2),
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
            // Navigation buttons
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              color: AppColors.white,
              child: Row(
                children: [
                  if (_currentPage > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          _pageController.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.navy,
                          side: const BorderSide(color: AppColors.navy),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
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
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              } else {
                                _submitForm();
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.navy,
                        foregroundColor: AppColors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: AppColors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              _currentPage < 2
                                  ? 'Next'
                                  : AppStrings.get('submit'),
                              style: GoogleFonts.lato(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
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
    return Text(
      label,
      style: GoogleFonts.lato(
        fontSize: 11,
        color: _currentPage == index
            ? AppColors.gold
            : AppColors.white.withOpacity(0.5),
        fontWeight: _currentPage == index
            ? FontWeight.bold
            : FontWeight.normal,
      ),
    );
  }

  // PAGE 1 - Personal Info
  Widget _buildPage1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Photo section
          Center(
            child: GestureDetector(
              onTap: _showPhotoOptions,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.greyLight,
                  border: Border.all(color: AppColors.navy, width: 2),
                  image: _studentPhoto != null
                      ? DecorationImage(
                          image: FileImage(_studentPhoto!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: _studentPhoto == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.camera_alt_rounded,
                              color: AppColors.navy, size: 32),
                          const SizedBox(height: 4),
                          Text(
                            'Add Photo *',
                            style: GoogleFonts.lato(
                              fontSize: 11,
                              color: AppColors.navy,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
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
                initialDate: DateTime(2010),
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
                builder: (context, child) => Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: const ColorScheme.light(
                      primary: AppColors.navy,
                      onPrimary: AppColors.white,
                    ),
                  ),
                  child: child!,
                ),
              );
              if (picked != null) {
                _dob.text =
                    '${picked.day}/${picked.month}/${picked.year}';
              }
            },
            child: AbsorbPointer(
              child: _buildTextField(
                _dob,
                'DD/MM/YYYY',
                required: true,
              ),
            ),
          ),
          _buildLabel(AppStrings.get('gender'), required: true),
          _buildDropdown(
            'Select Gender',
            _selectedGender,
            ['Male', 'Female', 'Other'],
            (val) => setState(() => _selectedGender = val),
            required: true,
          ),
          _buildLabel(AppStrings.get('aadhar')),
          _buildTextField(
            _aadhar,
            'Enter Aadhar number',
            keyboardType: TextInputType.number,
            maxLength: 12,
          ),
          _buildLabel(AppStrings.get('address'), required: true),
          _buildTextField(_address, 'Enter full address', required: true),
          _buildLabel(AppStrings.get('city'), required: true),
          _buildTextField(_city, 'City / Village', required: true),
          _buildLabel(AppStrings.get('pincode')),
          _buildTextField(
            _pincode,
            '6-digit pincode',
            keyboardType: TextInputType.number,
            maxLength: 6,
          ),
        ],
      ),
    );
  }

  // PAGE 2 - Class Info
  Widget _buildPage2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel(AppStrings.get('select_class'), required: true),
          _buildDropdown(
            'Select Class',
            _selectedClass,
            classes,
            (val) => setState(() => _selectedClass = val),
            required: true,
          ),
          _buildLabel(AppStrings.get('medium'), required: true),
          _buildDropdown(
            'Select Medium',
            _selectedMedium,
            mediums,
            (val) => setState(() => _selectedMedium = val),
            required: true,
          ),
          _buildLabel(AppStrings.get('prev_school')),
          _buildTextField(_prevSchool, 'Previous school name'),
          _buildLabel(AppStrings.get('prev_class')),
          _buildDropdown(
            'Previous Class',
            _selectedPrevClass,
            classes,
            (val) => setState(() => _selectedPrevClass = val),
          ),
        ],
      ),
    );
  }

  // PAGE 3 - Parent Info
  Widget _buildPage3() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Father info
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppColors.navy.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppColors.navy.withOpacity(0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Father\'s Information',
                  style: GoogleFonts.lato(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 16),
                _buildLabel(AppStrings.get('father_name'),
                    required: true),
                _buildTextField(_fatherName, 'Father\'s full name',
                    required: true),
                _buildLabel(AppStrings.get('father_phone'),
                    required: true),
                _buildTextField(
                  _fatherPhone,
                  '10-digit mobile number',
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  required: true,
                  validator: (val) {
                    if (val == null || val.isEmpty) {
                      return 'Father\'s phone is required';
                    }
                    if (val.length != 10) {
                      return 'Enter valid 10-digit number';
                    }
                    return null;
                  },
                ),
                _buildLabel(AppStrings.get('father_occupation')),
                _buildTextField(
                    _fatherOccupation, 'Occupation'),
              ],
            ),
          ),
          // Mother info
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppColors.teal.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppColors.teal.withOpacity(0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mother\'s Information (Optional)',
                  style: GoogleFonts.lato(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.teal,
                  ),
                ),
                const SizedBox(height: 16),
                _buildLabel(AppStrings.get('mother_name')),
                _buildTextField(
                    _motherName, 'Mother\'s full name'),
                _buildLabel(AppStrings.get('mother_phone')),
                _buildTextField(
                  _motherPhone,
                  '10-digit mobile number',
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                ),
              ],
            ),
          ),
          _buildLabel(AppStrings.get('whatsapp')),
          _buildTextField(
            _whatsapp,
            'WhatsApp number for alerts',
            keyboardType: TextInputType.phone,
            maxLength: 10,
          ),
        ],
      ),
    );
  }
}