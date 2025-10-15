import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';

import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shimmer/shimmer.dart';
import '../models/profile.dart';
import '../services/profile_service.dart';

class ProfileFormPage extends StatefulWidget {
  final Future<void> Function()? refreshProfile;

  const ProfileFormPage({super.key, this.refreshProfile});

  @override
  State<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends State<ProfileFormPage> {
  List<Profile> profiles = [];
  Uint8List? profileImageBytes;
  String? base64Image;
  File? _pickedImageFile;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _companyController = TextEditingController();
  final _mobileController = TextEditingController();
  final _websiteController = TextEditingController();
  final _jobTitleController = TextEditingController();
  List<Map<String, dynamic>> states = [];
  List<Map<String, dynamic>> countries = [];
  final _picker = ImagePicker();
  bool isEdited = false;
  final _street1Controller = TextEditingController();
  final _street2Controller = TextEditingController();
  int? selectedStateId;
  Map<String, dynamic>? selectedState;
  int? selectedCountryId;
  Map<String, dynamic>? selectedCountry;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final profileService = ProfileService();
    await profileService.initializeClient();
    profiles = await profileService.loadProfile();

    countries = await profileService.fetchCountries();
    states = await profileService.fetchStates();
    if (profiles.isNotEmpty) {
      final profile = profiles.first;
      _nameController.text = profile.name;
      _emailController.text = profile.mail;
      _phoneController.text = profile.phone;
      _addressController.text = profile.address;
      _companyController.text = profile.company;
      _mobileController.text = profile.mobile;
      _websiteController.text = profile.website;
      _jobTitleController.text = profile.jobTitle;
      _street1Controller.text = profile.street;
      _street2Controller.text = profile.street2;
      selectedState = {'id': profile.stateId, 'name': profile.state};

      selectedCountry = {'id': profile.countryId, 'name': profile.country};
      print("profile.image${profile.image}");

      if (profile.image.isNotEmpty) {
        setState(() {
          profileImageBytes = base64Decode(profile.image);
        });
        print(profileImageBytes);
        base64Image = profile.image;
      }
    }
    setState(() {
      isLoading = false;
    });
  }

  Future<void> _pickImage() async {
    final profileService = ProfileService();
    await profileService.initializeClient();
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await File(image.path).readAsBytes();
      final base64String = base64Encode(bytes);
      setState(() {
        profileImageBytes = bytes;
        base64Image = base64String;
        isEdited = true;
      });
      await profileService.updateUserProfile({'image_1920': base64String});
    }
  }

  Future<void> _saveProfile() async {
    final profileService = ProfileService();
    await profileService.initializeClient();
    print("_addressController$base64Image");
    final updateData = {
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'contact_address': _addressController.text.trim(),
      'mobile': _mobileController.text.trim(),
      'image_1920': base64Image ?? _pickedImageFile ?? "",
    };

    print('Saving profile data: $updateData');
    final success = await profileService.updateUserProfile(updateData);

    if (success) {
      setState(() {
        isEdited = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            'Profile saved successfully',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    } else {
      setState(() {
        isEdited = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            'Failed to save profile',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _companyController.dispose();
    super.dispose();
  }

  // @override
  // Widget build(BuildContext context) {
  //
  //   double fieldWidth = MediaQuery.of(context).size.width * 0.9;
  //   final isDark = Theme.of(context).brightness == Brightness.dark;
  //
  //   return Scaffold(
  //     appBar: AppBar(
  //       leading: IconButton(
  //         icon: const Icon(
  //           HugeIcons.strokeRoundedArrowLeft01,
  //           color: Color(0xFFBB2649),
  //           size: 28,
  //         ),
  //         onPressed: () => Navigator.of(context).pop(),
  //       ),
  //       title: Text(
  //         'Profile Details',
  //         style: GoogleFonts.manrope(
  //           fontWeight: FontWeight.w400,
  //           letterSpacing: 0.5,
  //           color: isDark ? Colors.white : Color(0xFFBB2649),
  //         ),
  //       ),
  //       automaticallyImplyLeading: false,
  //     ),
  //     body: isLoading
  //         ? _buildShimmerLoading()
  //         : SingleChildScrollView(
  //             padding: const EdgeInsets.all(16),
  //             child: Column(
  //               children: [
  //                 GestureDetector(
  //                   onTap: _pickImage,
  //                   child: CircleAvatar(
  //                     radius: 50,
  //                     backgroundImage: profileImageBytes != null
  //                         ? MemoryImage(profileImageBytes!)
  //                         : null,
  //                     child: profileImageBytes == null
  //                         ? const Icon(Icons.person, size: 50)
  //                         : null,
  //                   ),
  //                 ),
  //                 const SizedBox(height: 20),
  //                 _buildTextField(_nameController, 'Name'),
  //                 const SizedBox(height: 12),
  //                 _buildEditableDetailField(
  //                   'Address',
  //                   _addressController,
  //                   width: fieldWidth,
  //                   maxLines: 5,
  //                 ),
  //                 const SizedBox(height: 12),
  //                 _buildTextField(
  //                   _emailController,
  //                   'Email',
  //                   keyboardType: TextInputType.emailAddress,
  //                 ),
  //                 const SizedBox(height: 12),
  //                 _buildTextField(
  //                   _phoneController,
  //                   'Phone',
  //                   keyboardType: TextInputType.phone,
  //                 ),
  //                 const SizedBox(height: 12),
  //                 _buildReadOnlyTextField(_companyController, 'Company'),
  //                 const SizedBox(height: 20),
  //                 ElevatedButton(
  //                   onPressed: isEdited ? _saveProfile : null,
  //                   style: ElevatedButton.styleFrom(
  //                     backgroundColor: const Color(0xFFBB2649),
  //                     foregroundColor: Colors.white,
  //                     minimumSize: const Size.fromHeight(45),
  //                   ),
  //                   child: Text(
  //                     'Save Profile',
  //                     style: TextStyle(
  //                       fontWeight: FontWeight.bold,
  //                       color: Colors.white,
  //                       fontFamily: 'Roboto',
  //                     ),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return WillPopScope(
      onWillPop: () async {
        await widget.refreshProfile?.call();
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(
              HugeIcons.strokeRoundedArrowLeft01,
              color: isDark ? Colors.white : Colors.black,
              size: 28,
            ),
            onPressed: () {
              Navigator.of(context).pop();
              widget.refreshProfile!();
            },
          ),
          title: Text(
            'Profile Details',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              // letterSpacing: 0.5,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          automaticallyImplyLeading: false,
          actions: [
            if (isEdited == false)
              TextButton(
                onPressed: () {
                  setState(() => isEdited = true);
                },
                child: Text(
                  "Edit",
                  style: GoogleFonts.inter(
                    color: isDark ? Colors.white : Colors.black,
                    fontWeight: FontWeight.w500,
                    fontSize: 17,
                  ),
                ),
              )
            else ...[
              Row(
                children: [
                  TextButton(
                    onPressed: () {
                      setState(() => isEdited = false);
                    },
                    child: Text(
                      "cancel",
                      style: GoogleFonts.inter(
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                        fontWeight: FontWeight.w500,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: isEdited ? _saveProfile : null,
                    child: Text(
                      "Save",
                      style: GoogleFonts.inter(
                        color: isDark ? Colors.white : Colors.black,
                        fontWeight: FontWeight.w500,
                        fontSize: 17,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        body: isLoading
            ? _buildShimmerLoading()
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: GestureDetector(
                        onTap: isEdited ? _pickImage : null,
                        // Only allow picking if editing
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            // CircleAvatar(
                            //   radius: 50,
                            //   backgroundImage: profileImageBytes != null
                            //       ? MemoryImage(profileImageBytes!)
                            //       : null,
                            //   child: profileImageBytes == null
                            //       ? Icon(
                            //           Icons.person,
                            //           size: 50,
                            //           color: Colors.grey,
                            //         )
                            //       : null,
                            // ),
                            CircleAvatar(
                              radius: 50,
                              backgroundImage: _pickedImageFile != null
                                  ? FileImage(_pickedImageFile!)
                                  : (profileImageBytes != null
                                  ? MemoryImage(profileImageBytes!)
                                  : null),
                              child: _pickedImageFile == null && profileImageBytes == null
                                  ? Icon(
                                Icons.person,
                                size: 50,
                                color: Colors.grey,
                              )
                                  : null,
                            ),
                            if (isEdited)
                              Positioned(
                                child: InkWell(
                                  onTap:
                                      _showImageSourceActionSheet, // or _pickImage
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: Color(0xFFC03355),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isDark
                                            ? Colors.grey[900]!
                                            : Colors.white,
                                        width: 3,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      HugeIcons.strokeRoundedCamera02,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                    Text(
                      "Personal Information",
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFC03355),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoField(
                      Icons.person_outline,
                      "Full Name",
                      _nameController,
                    ),
                    const SizedBox(height: 8),
                    _buildInfoField(
                      Icons.email_outlined,
                      "Email",
                      _emailController,
                    ),
                    const SizedBox(height: 8),

                    _buildInfoField(
                      Icons.phone_outlined,
                      "Phone",
                      _phoneController,
                    ),
                    const SizedBox(height: 8),

                    _buildInfoField(
                      Icons.phone_android_outlined,
                      "Mobile",
                      _mobileController,
                    ),
                    const SizedBox(height: 8),
                    _buildInfoField(
                      Icons.language_outlined,
                      "Website",
                      _websiteController,
                      editable: false,
                    ),
                    const SizedBox(height: 8),

                    _buildInfoField(
                      Icons.work_outline,
                      "Job Title",
                      _jobTitleController,
                      editable: false,
                    ),
                    const SizedBox(height: 8),
                    _buildReadOnlyTextField(
                      Icons.apartment_outlined,
                      "Company",
                      _companyController,
                    ),
                    const SizedBox(height: 8),
                    _buildEditableDetailField(
                      Icons.home,
                      'Address',
                      _addressController,
                      onEdit: () => _showEditPopup(),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  void _showImageSourceActionSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[700] : Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            InkWell(
              onTap: () {
                Navigator.pop(context);
                _pickImageFromSource(ImageSource.camera);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Icon(
                      HugeIcons.strokeRoundedCamera02,
                      size: 24,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Take Photo',
                      style: GoogleFonts.inter(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            Divider(
              height: 1,
              thickness: 1,
              color: isDark ? Colors.grey[800] : Colors.grey[200],
            ),
            InkWell(
              onTap: () {
                Navigator.pop(context);
                _pickImageFromSource(ImageSource.gallery);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Icon(
                      HugeIcons.strokeRoundedImageCrop,
                      size: 24,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Choose from Gallery',
                      style: GoogleFonts.inter(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImageFromSource(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 600,
      );
      if (picked == null || !mounted) return;

      setState(() => _pickedImageFile = File(picked.path));
      final bytes = await picked.readAsBytes();
      if (!mounted) return;

      setState(() => base64Image = base64Encode(bytes));

      if (mounted) {
        _showSuccessSnackBar('Image updated successfully');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Failed to update image: $e');
      }
    }
  }

  void _showSuccessSnackBar(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));
  }

  void _showErrorSnackBar(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  Widget _buildInfoField(
    IconData icon,
    String label,
    TextEditingController controller, {
    bool editable = true, // 👈 default editable
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayValue = (controller.text.isEmpty)
        ? "Not set"
        : controller.text;

    if (isEdited && editable) {
      // Editable mode
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: GoogleFonts.inter(
                fontWeight: FontWeight.w400,
              ).fontFamily,
              color: isDark ? Colors.white70 : const Color(0xff7F7F7F),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: isDark ? const Color(0xFF2A2A2A) : const Color(0xffF8FAFB),
              border: Border.all(color: Colors.transparent, width: 1),
            ),
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: TextFormField(
              controller: controller,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                hintText: controller.text.isEmpty ? 'Enter $label' : null,
                hintStyle: TextStyle(
                  fontFamily: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                  ).fontFamily,
                  color: isDark ? Colors.grey[500] : Colors.grey[500],
                  fontStyle: FontStyle.italic,
                  fontSize: 14,
                  height: 1.0,
                  letterSpacing: 0.0,
                ),
                prefixIcon: Icon(
                  icon,
                  color: isDark ? Colors.white70 : const Color(0xff7F7F7F),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: Colors.transparent,
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: Color(0xFFC03355),
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: GoogleFonts.inter(
                fontWeight: FontWeight.w400,
              ).fontFamily,
              color: isDark ? Colors.white70 : const Color(0xff7F7F7F),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: isDark ? const Color(0xFF2A2A2A) : const Color(0xffF8FAFB),
              border: Border.all(color: Colors.transparent, width: 1),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isDark ? Colors.white70 : const Color(0xff7F7F7F),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    displayValue,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      color: displayValue == 'Not set'
                          ? (isDark ? Colors.grey[500] : Colors.grey[500])
                          : (isDark ? Colors.white70 : const Color(0xff000000)),
                      fontWeight: displayValue == "Not set"
                          ? FontWeight.w400
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
  }

  Widget _buildReadOnlyTextField(
    IconData icon,
    String label,
    TextEditingController controller,
  ) {
    final displayValue = (controller.text.isEmpty)
        ? "Not set"
        : controller.text;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: GoogleFonts.inter(
              fontWeight: FontWeight.w400,
            ).fontFamily,
            color: isDark ? Colors.white70 : const Color(0xff7F7F7F),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: isDark ? const Color(0xFF2A2A2A) : const Color(0xffF8FAFB),
            border: Border.all(color: Colors.transparent, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    icon,
                    color: isDark ? Colors.white70 : const Color(0xff7F7F7F),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayValue,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            color: displayValue == 'Not set'
                                ? (isDark ? Colors.grey[500] : Colors.grey[500])
                                : (isDark
                                      ? Colors.white70
                                      : const Color(0xff000000)),
                            fontStyle: displayValue == 'Not set'
                                ? FontStyle.italic
                                : FontStyle.normal,
                            fontWeight: displayValue == "Not set"
                                ? FontWeight.w400
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      onChanged: (_) => setState(() => isEdited = true),
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(
          color: Color(0xFFC03355),
          fontWeight: FontWeight.bold,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xF7C55C76), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFC03355), width: 2),
        ),
      ),
    );
  }

  Widget _buildEditableDetailField(
    IconData icon,
    String label,
    TextEditingController controller, {
    double width = double.infinity,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    required VoidCallback onEdit, // Pass popup callback
  }) {
    final value = controller.text.isNotEmpty
        ? controller.text
        : 'Tap to add $label';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: GoogleFonts.inter(
                fontWeight: FontWeight.w400,
              ).fontFamily,
              color: isDark ? Colors.white70 : const Color(0xff7F7F7F),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: isDark ? const Color(0xFF2A2A2A) : const Color(0xffF8FAFB),
              border: Border.all(color: Colors.transparent, width: 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  color: isDark ? Colors.white70 : const Color(0xff7F7F7F),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: onEdit,
                    child: Text(
                      value,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        color: controller.text.isNotEmpty
                            ? (isDark ? Colors.white70 : Colors.black)
                            : Colors.grey,
                        fontWeight: controller.text.isNotEmpty
                            ? FontWeight.w500
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onEdit,
                  icon: Icon(
                    Icons.edit,
                    size: 18,
                    color: isDark ? Colors.white70 : Color(0xFFC03355),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditPopup() async {
    await showDialog(
      context: context,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Edit Address Details',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: isDark ? Colors.white70 : Color(0xFFC03355),
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.close,
                  color: isDark ? Colors.white70 : Color(0xFFC03355),
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          content: Container(
            height: MediaQuery.of(context).size.height * 0.40,
            width: MediaQuery.of(context).size.width * 0.95,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Street 1',
                    style: GoogleFonts.inter(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _street1Controller,
                    style: GoogleFonts.inter(fontWeight: FontWeight.w400),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Enter Street 1',
                      hintStyle: GoogleFonts.inter(color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Street 2',
                    style: GoogleFonts.inter(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _street2Controller,
                    style: GoogleFonts.inter(fontWeight: FontWeight.w400),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Enter Street 2',
                      hintStyle: GoogleFonts.inter(color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('State', style: GoogleFonts.inter(color: Colors.grey)),
                  const SizedBox(height: 8),
                  DropdownSearch<Map<String, dynamic>>(
                    popupProps: PopupProps.menu(
                      showSearchBox: true,
                      searchFieldProps: TextFieldProps(
                        style: GoogleFonts.inter(fontWeight: FontWeight.w400),
                        decoration: InputDecoration(
                          labelText: "Search State",
                          labelStyle: GoogleFonts.inter(color: Colors.grey),
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    items: states,
                    itemAsString: (item) => item['name'] ?? '',
                    selectedItem: selectedState,
                    onChanged: (value) {
                      setState(() {
                        selectedState = value;
                        selectedStateId = value?['id'];
                      });
                    },
                    dropdownDecoratorProps: DropDownDecoratorProps(
                      dropdownSearchDecoration: InputDecoration(
                        hintText: 'Select State',
                        prefixIcon: Icon(Icons.map, color: isDark ? Colors.white70 : Color(0xFFC03355)),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Country',
                    style: GoogleFonts.inter(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  DropdownSearch<Map<String, dynamic>>(
                    popupProps: PopupProps.menu(
                      showSearchBox: true,
                      searchFieldProps: TextFieldProps(
                        style: GoogleFonts.inter(fontWeight: FontWeight.w400),
                        decoration: InputDecoration(
                          labelText: "Search Country",
                          labelStyle: GoogleFonts.inter(color: Colors.grey),
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    items: countries,
                    itemAsString: (item) => item['name'] ?? '',
                    selectedItem: selectedCountry,
                    onChanged: (value) {
                      setState(() {
                        selectedCountry = value;
                        selectedCountryId = value?['id'];
                      });
                    },
                    dropdownDecoratorProps: DropDownDecoratorProps(
                      dropdownSearchDecoration: InputDecoration(
                        hintText: 'Select Country',
                        prefixIcon: Icon(
                          Icons.public,
                          color: isDark ? Colors.white70 : Color(0xFFC03355),
                        ),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final profileService = ProfileService();
                  await profileService.initializeClient();
                  final updateData = {
                    'street': _street1Controller.text,
                    'street2': _street2Controller.text,
                    'state_id': selectedStateId,
                    'country_id': selectedCountryId,
                  };
                  final success = await profileService.updateUserAddress(
                    updateData,
                  );
                  if (success) {
                    profiles = await profileService.loadProfile();
                    final profile = profiles.first;

                    setState(() {
                      _nameController.text = profile.name;
                      _emailController.text = profile.mail;
                      _phoneController.text = profile.phone;
                      _addressController.text = profile.address;
                      _companyController.text = profile.company;
                      _street1Controller.text = profile.street;
                      _street2Controller.text = profile.street2;
                      selectedState = {
                        'id': profile.stateId,
                        'name': profile.state,
                      };

                      selectedCountry = {
                        'id': profile.countryId,
                        'name': profile.country,
                      };
                      isEdited = true;
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: Colors.green,
                        content: Text(
                          'Address updated successfully',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: Colors.red,
                        content: Text(
                          'Failed to update address',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC03355),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'SAVE',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildShimmerLoading() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          _shimmerBox(height: 50),
          const SizedBox(height: 12),
          _shimmerBox(height: 80),
          const SizedBox(height: 12),
          _shimmerBox(height: 50),
          const SizedBox(height: 12),
          _shimmerBox(height: 50),
          const SizedBox(height: 12),
          _shimmerBox(height: 50),
        ],
      ),
    );
  }

  Widget _shimmerBox({double height = 50}) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
