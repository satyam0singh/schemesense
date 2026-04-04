import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_constants.dart';
import '../services/blockchain_service.dart';

class BlockchainVerificationScreen extends StatefulWidget {
  const BlockchainVerificationScreen({Key? key}) : super(key: key);

  @override
  State<BlockchainVerificationScreen> createState() => _BlockchainVerificationScreenState();
}

class _BlockchainVerificationScreenState extends State<BlockchainVerificationScreen> {
  File? _selectedFile;
  bool _isLoading = false;
  String _loadingText = "Generating secure hash...";
  
  // Store Notch details (Notarization Details)
  Map<String, dynamic>? _notarizationData;
  // Store Verification Result
  Map<String, dynamic>? _verificationData;

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.any,
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _selectedFile = File(result.files.single.path!);
          _notarizationData = null; // Reset previous results
          _verificationData = null;
        });
        _storeHashOnBlockchain();
      }
    } catch (e) {
      _showErrorSnackBar("File picking error: $e");
    }
  }

  Future<void> _storeHashOnBlockchain() async {
    if (_selectedFile == null) return;

    setState(() {
      _isLoading = true;
      _loadingText = "Generating secure hash...";
    });

    try {
      // Simulate/Trigger second stage for UX
      await Future.delayed(const Duration(milliseconds: 800));
      setState(() => _loadingText = "Storing on blockchain...");

      final result = await BlockchainService.storeHash(_selectedFile!);
      
      setState(() {
        _notarizationData = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar("Blockchain store failed: $e");
    }
  }

  Future<void> _verifyDocument() async {
    if (_selectedFile == null || _notarizationData == null) return;

    setState(() {
      _isLoading = true;
      _loadingText = "Verifying document integrity...";
    });

    try {
      final txId = _notarizationData!['tx_id'] ?? _notarizationData!['transaction_id'];
      final result = await BlockchainService.verifyDocument(_selectedFile!, txId);
      
      setState(() {
        _verificationData = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar("Verification failed: $e");
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDFB),
      appBar: AppBar(
        title: const Text("Blockchain Verification", style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.navy, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          children: [
            _buildIntroduction(),
            const SizedBox(height: 32),
            if (_isLoading) _buildLoadingUI(),
            if (!_isLoading && _selectedFile == null) _buildEmptyState(),
            if (!_isLoading && _notarizationData != null && _verificationData == null) _buildNotarizationCard(),
            if (!_isLoading && _verificationData != null) _buildVerificationResultCard(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildIntroduction() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 20)],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(color: Color(0xFFE0F2F1), shape: BoxShape.circle),
            child: const Icon(Icons.shield_rounded, color: AppColors.primary, size: 40),
          ),
          const SizedBox(height: 20),
          const Text(
            "Verified Application Package",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navy),
          ),
          const SizedBox(height: 8),
          const Text(
            "Every application record and document hash is permanently notarized on the Algorand blockchain to prevent tampering.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: AppColors.textMedium, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      children: [
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 60,
          child: ElevatedButton.icon(
            onPressed: _pickFile,
            icon: const Icon(Icons.upload_file_rounded),
            label: const Text("Upload & Notarize Document", style: TextStyle(fontWeight: FontWeight.w800)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text("Supports PDF, JPG, PNG", style: TextStyle(fontSize: 12, color: AppColors.textLight)),
      ],
    );
  }

  Widget _buildLoadingUI() {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary)),
          const SizedBox(height: 24),
          Text(
            _loadingText,
            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildNotarizationCard() {
    final hash = _notarizationData!['hash'] ?? "Unavailable";
    final txId = _notarizationData!['tx_id'] ?? _notarizationData!['transaction_id'] ?? "Unavailable";
    final timestamp = _notarizationData!['timestamp'] ?? "Now";
    final explorerUrl = _notarizationData!['explorer_url'];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.success.withOpacity(0.3), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_rounded, color: AppColors.success, size: 28),
              const SizedBox(width: 12),
              const Text("Blockchain Verified", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navy)),
            ],
          ),
          const SizedBox(height: 8),
          const Text("Status: Document notarized successfully", style: TextStyle(fontSize: 14, color: AppColors.success, fontWeight: FontWeight.w600)),
          const Divider(height: 32),
          _buildDetailRow("FILE NAME", _selectedFile!.path.split(Platform.pathSeparator).last),
          _buildDetailRow("HASH PREVIEW", "${hash.substring(0, 10)}..."),
          _buildDetailRow("TIMESTAMP", timestamp),
          _buildDetailRow("TRANSACTION ID", txId.length > 12 ? "${txId.substring(0, 12)}..." : txId),
          if (_notarizationData!['package'] != null) ...[
            const Divider(height: 24),
            const Text("PACKAGE DETAILS", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textLight)),
            const SizedBox(height: 8),
            _buildDetailRow("USER", _notarizationData!['package']['user'] ?? "N/A"),
            _buildDetailRow("SCHEME", _notarizationData!['package']['scheme'] ?? "N/A"),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickFile(),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text("New File"),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _verifyDocument,
                  child: const Text("Verify Again"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
          if (explorerUrl != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () => launchUrl(Uri.parse(explorerUrl)),
                icon: const Icon(Icons.explore_outlined, size: 18),
                label: const Text("View on Blockchain Explorer", style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVerificationResultCard() {
    final isValid = _verificationData!['is_valid'] ?? false;
    final storedHash = _verificationData!['stored_hash'] ?? "N/A";
    final currentHash = _verificationData!['current_hash'] ?? "N/A";

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isValid ? AppColors.success : AppColors.error, width: 2),
      ),
      child: Column(
        children: [
          Icon(
            isValid ? Icons.check_circle_rounded : Icons.report_problem_rounded,
            color: isValid ? AppColors.success : AppColors.error,
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            isValid ? "Document Authentic" : "Document Modified",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navy),
          ),
          const SizedBox(height: 8),
          Text(
            isValid 
                ? "This document has not been tampered with." 
                : "This file does not match the original blockchain record.",
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: AppColors.textMedium, height: 1.4),
          ),
          const Divider(height: 40),
          _buildHashComparison("Stored Hash", storedHash),
          const SizedBox(height: 16),
          _buildHashComparison("Current Hash", currentHash),
          const SizedBox(height: 32),
          if (isValid)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(100),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified_user_rounded, color: AppColors.success, size: 16),
                  SizedBox(width: 8),
                  Text("TRUST SCORE: 100% VERIFIED", style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w800, fontSize: 12)),
                ],
              ),
            ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => setState(() => _verificationData = null),
              child: const Text("Back To Details"),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.navy,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textLight)),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navy)),
        ],
      ),
    );
  }

  Widget _buildHashComparison(String label, String hash) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textLight)),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Text(
            hash,
            style: const TextStyle(fontSize: 11, fontFamily: 'Courier', overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
    );
  }
}
