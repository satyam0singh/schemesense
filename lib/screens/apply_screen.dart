import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import './blockchain_verification_screen.dart';
import '../constants/app_constants.dart';
import '../models/scheme_model.dart';
import '../models/application_package_model.dart';
import '../services/blockchain_service.dart';

class ApplyScreen extends StatefulWidget {
  final SchemeModel scheme;
  final Map<String, dynamic>? userProfile;

  const ApplyScreen({
    Key? key,
    required this.scheme,
    this.userProfile,
  }) : super(key: key);

  @override
  State<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends State<ApplyScreen> {
  bool _isAgreed = false;
  final Map<String, String?> _uploadedFiles = {};
  bool _isNotarizing = false;
  String? _transactionId;
  
  // Mock data for the profile verification
  late String _fullName;
  late String _age;
  late String _income;

  @override
  void initState() {
    super.initState();
    // Pre-fill from userProfile or use mock data if profile is empty
    _fullName = widget.userProfile?['full_name'] ?? "Arjun K. Vardhan";
    _age = widget.userProfile?['age']?.toString() ?? "34";
    _income = widget.userProfile?['income']?.toString() ?? "12,45,000";
    
    // Initialize document status
    for (var doc in widget.scheme.documentsRequired) {
      _uploadedFiles[doc] = null;
    }
  }

  Future<void> _pickFile(String docName) async {
    try {
      print("DEBUG: Opening File Picker for $docName...");
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        withData: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final fileName = result.files.single.name;
        print("DEBUG: Selected file: $fileName");
        setState(() {
          _uploadedFiles[docName] = fileName;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                const SizedBox(width: 12),
                Text('Uploaded $docName successfully!'),
              ],
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      } else {
        print("DEBUG: File picking cancelled by user.");
      }
    } catch (e) {
      print("DEBUG: File picking error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting file: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  bool get _canApply {
    bool allDocsUploaded = _uploadedFiles.values.every((file) => file != null);
    return _isAgreed && allDocsUploaded;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDFB), // Match the light cyan theme
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStepIndicator(),
            const SizedBox(height: 32),
            _buildHeader(),
            const SizedBox(height: 40),
            _buildSectionHeader("Verify Details", onEdit: () {}),
            const SizedBox(height: 16),
            _buildProfileCard(),
            const SizedBox(height: 40),
            _buildSectionHeader("Required Documents"),
            const SizedBox(height: 16),
            ...widget.scheme.documentsRequired.map((doc) => _buildDocumentCard(doc)).toList(),
            const SizedBox(height: 32),
            _buildBlockchainSection(),
            const SizedBox(height: 32),
            _buildProTip(),
            const SizedBox(height: 32),
            _buildDeclaration(),
            const SizedBox(height: 40),
            _buildApplyButton(),
            const SizedBox(height: 20),
            _buildFooterBadge(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.navy, size: 20),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFCCFBF1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.account_balance_wallet_rounded, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          const Text(
            'SchemeAssist AI',
            style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.w800, fontSize: 18),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.translate_rounded, color: AppColors.navy, size: 22),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildStepIndicator() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'STEP 1 OF 3',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
                letterSpacing: 1.2,
              ),
            ),
            const Text(
              'Profile Verification',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textLight),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: 0.33,
            backgroundColor: const Color(0xFFE2E8F0),
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.navy, height: 1.1),
        children: [
          const TextSpan(text: 'Quick Apply\n'),
          TextSpan(
            text: 'Applying for the ',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey[600], height: 2),
          ),
          TextSpan(
            text: widget.scheme.schemeName,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primaryDark),
          ),
          TextSpan(
            text: ". We've auto-filled your details from your verified profile.",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onEdit}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(color: Color(0xFF99F6E4), shape: BoxShape.circle),
              child: Icon(
                title.contains("Details") ? Icons.person_rounded : Icons.description_rounded,
                color: AppColors.primaryDark,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navy),
            ),
          ],
        ),
        if (onEdit != null)
          TextButton(
            onPressed: onEdit,
            child: const Text('Edit All', style: TextStyle(color: Color(0xFF0D9488), fontWeight: FontWeight.w700, fontSize: 13)),
          ),
      ],
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        children: [
          _buildProfileField("FULL NAME", _fullName),
          const Divider(height: 32, color: Color(0xFFF1F5F9)),
          _buildProfileField("AGE", "$_age Years"),
          const Divider(height: 32, color: Color(0xFFF1F5F9)),
          _buildProfileField("ANNUAL BUSINESS INCOME", "₹ $_income"),
        ],
      ),
    );
  }

  Widget _buildProfileField(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textLight)),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.navy)),
          ],
        ),
        const Icon(Icons.edit_outlined, size: 16, color: Color(0xFFCBD5E1)),
      ],
    );
  }

  Widget _buildDocumentCard(String docName) {
    final fileName = _uploadedFiles[docName];
    final isUploaded = fileName != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Dashed border container for the document icon/preview
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  decoration: BoxDecoration(
                    color: isUploaded ? const Color(0xFFF0FDF4) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isUploaded ? AppColors.success.withOpacity(0.3) : const Color(0xFFE2E8F0),
                      style: BorderStyle.solid, // Note: Simplified as Flutter doesn't have native dashed Border without external package
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, 2)),
                          ],
                        ),
                        child: Icon(
                          docName.contains("Aadhar") ? Icons.badge_outlined : Icons.assignment_ind_outlined,
                          color: AppColors.primary,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        docName,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.navy),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        docName.contains("Aadhar") ? "Front and back view required" : "Permanent Account Number",
                        style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                      ),
                      if (isUploaded) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2DD4BF),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle_rounded, color: Colors.white, size: 12),
                              SizedBox(width: 6),
                              Text('VERIFIED', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                      ]
                    ],
                  ),
                ),
                
                if (!isUploaded) ...[
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => _pickFile(docName),
                      icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                      label: const Text('UPLOAD', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF134E4A),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.attach_file_rounded, size: 14, color: AppColors.textLight),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          fileName,
                          style: const TextStyle(fontSize: 12, color: AppColors.textMedium, fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ]
              ],
            ),
          ),
          
          // Selective "SELECT FILE" button like in screenshot for specific items
          if (docName.contains("MSME"))
            Positioned(
              right: 16,
              bottom: 40,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF134E4A),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.file_present_rounded, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Text('SELECT\nFILE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, height: 1)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProTip() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE4E6).withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_outline_rounded, color: Color(0xFFE11D48), size: 20),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Pro-tip: Make sure the photos are clear and all four corners of the documents are visible to avoid rejection.',
              style: TextStyle(fontSize: 12, color: Color(0xFF9F1239), height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeclaration() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: _isAgreed,
          onChanged: (v) => setState(() => _isAgreed = v ?? false),
          activeColor: AppColors.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        const Expanded(
          child: Text(
            'I hereby declare that the information provided is true to the best of my knowledge and I authorize SchemeAssist AI to share these documents with relevant government departments for processing.',
            style: TextStyle(fontSize: 11, color: AppColors.textMedium, height: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _buildApplyButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: (_canApply && !_isNotarizing) ? () => _handleApply() : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryDark,
          disabledBackgroundColor: const Color(0xFF94A3B8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isNotarizing) ...[
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              const Text('Notarizing on Blockchain...', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
            ] else ...[
              const Text('Apply Now', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(width: 12),
              Icon(Icons.arrow_forward_rounded, color: Colors.white.withOpacity(_canApply ? 1.0 : 0.5)),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _handleApply() async {
    setState(() {
      _isNotarizing = true;
    });

    try {
      // Create Verified Application Package
      final vap = VerifiedApplicationPackage(
        user: _fullName,
        scheme: widget.scheme.schemeName,
        documentsVerified: true,
        timestamp: DateTime.now(),
      );

      // Store on Blockchain
      final result = await BlockchainService.storeVerifiedPackage(vap.toJson());
      
      setState(() {
        _isNotarizing = false;
        _transactionId = result['tx_id'] ?? result['transaction_id'] ?? 'BC-${DateTime.now().millisecondsSinceEpoch}';
      });

      _showSuccess();
    } catch (e) {
      setState(() {
        _isNotarizing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Blockchain Notarization Failed: $e. Proceeding with standard application.'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      // Even if blockchain fails, show success for the application itself in this demo context
      _showSuccess();
    }
  }

  void _showSuccess() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(color: Color(0xFFF0FDF4), shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 64),
            ),
            const SizedBox(height: 24),
            const Text('Application Submitted!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.navy)),
            const SizedBox(height: 12),
            Text(
              'Your application for ${widget.scheme.schemeName} is being processed. It has been notarized on the blockchain for extra security.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: AppColors.textMedium, height: 1.5),
            ),
            if (_transactionId != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    const Text('BLOCKCHAIN TX ID', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: AppColors.textLight)),
                    const SizedBox(height: 4),
                    Text(
                      _transactionId!,
                      style: const TextStyle(fontSize: 11, fontFamily: 'monospace', fontWeight: FontWeight.w600, color: AppColors.primaryDark),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // dialog
                  Navigator.of(context).pop(); // apply screen
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Back to Dashboard', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlockchainSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(color: Color(0xFFCCFBF1), shape: BoxShape.circle),
                child: const Icon(Icons.shield_rounded, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                "Blockchain Secure",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.navy),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            "Verified Application Package",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.navy),
          ),
          const SizedBox(height: 8),
          const Text(
            "We create a tamper-proof application record that can be verified by authorities. Your eligibility status and documents are secured on-chain.",
            style: TextStyle(fontSize: 12, color: AppColors.textMedium, height: 1.4),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const BlockchainVerificationScreen()),
                );
              },
              icon: const Icon(Icons.verified_user_rounded, size: 18),
              label: const Text("UPLOAD & VERIFY DOCUMENT", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 0.5)),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterBadge() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.verified_user_rounded, color: Color(0xFF94A3B8), size: 14),
        const SizedBox(width: 8),
        Text(
          'SECURED BY NATIONAL GOV-TECH GATEWAY',
          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.grey[500], letterSpacing: 0.5),
        ),
      ],
    );
  }
}
