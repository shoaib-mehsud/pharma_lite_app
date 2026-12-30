import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/widgets/pharma_app_bar.dart';
import '../../core/widgets/pharma_card.dart';
import '../../core/widgets/pharma_primary_button.dart';
import '../../core/widgets/pharma_status_badge.dart';
import '../../core/widgets/pharma_text_field.dart';
import '../../core/widgets/pharma_toast.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/empty_state_view.dart';

/// Owner-only staff account directory and in-app staff creation screen.
class StaffManagementScreen extends StatelessWidget {
  const StaffManagementScreen({super.key});

  void _openCreateStaffModal(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _CreateStaffSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final staffList = auth.staffMembers;

    if (!auth.isOwner) {
      return Scaffold(
        backgroundColor: AppTokens.scaffoldBg,
        appBar: AppBar(
          backgroundColor: AppTokens.scaffoldBg,
          scrolledUnderElevation: 0,
          leading: const PharmaBackButton(),
          title: Text(
            'Staff Management',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTokens.textPrimary,
            ),
          ),
        ),
        body: const EmptyStateView(
          icon: Icons.lock_outline_rounded,
          title: 'Owner Access Only',
          subtitle: 'Only pharmacy owners can view or manage staff accounts.',
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTokens.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppTokens.scaffoldBg,
        scrolledUnderElevation: 0,
        leading: const PharmaBackButton(),
        title: Text(
          'Staff Management',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTokens.textPrimary,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: SizedBox(
                height: 36,
                child: FilledButton.icon(
                  onPressed: () => _openCreateStaffModal(context),
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
                  label: Text(
                    'Add Staff',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTokens.primary,
                    foregroundColor: AppTokens.onPrimary,
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: staffList.isEmpty
            ? EmptyStateView(
                icon: Icons.group_outlined,
                title: 'No staff accounts yet',
                subtitle: 'Create a counter staff login to assign POS shifts.',
                actionLabel: 'Create Staff Account',
                onAction: () => _openCreateStaffModal(context),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: staffList.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final staff = staffList[index];
                  return PharmaCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: staff.isActive
                              ? AppTokens.primarySoft
                              : AppTokens.surfaceMuted,
                          child: Text(
                            staff.initials,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: staff.isActive
                                  ? AppTokens.primary
                                  : AppTokens.textSecondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                staff.name,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppTokens.textPrimary,
                                ),
                              ),
                              Text(
                                staff.email,
                                style: GoogleFonts.inter(
                                  fontSize: 12.5,
                                  color: AppTokens.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              staff.isActive
                                  ? const PharmaStatusBadge.active()
                                  : const PharmaStatusBadge.expired(
                                      label: 'Inactive',
                                    ),
                            ],
                          ),
                        ),
                        Switch(
                          value: staff.isActive,
                          activeThumbColor: AppTokens.primary,
                          onChanged: (_) async {
                            final err = await auth.toggleStaffActiveAsync(
                              staff.uid,
                            );
                            if (err != null && context.mounted) {
                              PharmaToast.showError(context, err);
                            }
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _CreateStaffSheet extends StatefulWidget {
  const _CreateStaffSheet();

  @override
  State<_CreateStaffSheet> createState() => _CreateStaffSheetState();
}

class _CreateStaffSheetState extends State<_CreateStaffSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleCreate() async {
    if (!_formKey.currentState!.validate()) return;

    final staffName = _nameController.text.trim();
    final error = await context.read<AuthProvider>().createStaffAsync(
      name: staffName,
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;
    if (error != null) {
      PharmaToast.showError(context, error);
      return;
    }

    Navigator.of(context).pop();
    PharmaToast.showSuccess(context, 'Staff account created for $staffName.');
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTokens.inputBorder,
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Create Staff Account',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppTokens.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              PharmaTextField(
                label: 'Full Name',
                controller: _nameController,
                hintText: 'e.g. Ayesha Siddiqui',
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) {
                    return 'Full name is required.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              PharmaTextField(
                label: 'Email Address',
                controller: _emailController,
                hintText: 'staff2@pharmalite.pk',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                prefixIcon: const Icon(Icons.mail_outline_rounded, size: 20),
                validator: (value) {
                  final text = (value ?? '').trim();
                  if (text.isEmpty) return 'Email is required.';
                  if (!text.contains('@') || !text.contains('.')) {
                    return 'Enter a valid email address.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              PharmaTextField(
                label: 'Password',
                controller: _passwordController,
                hintText: 'Minimum 6 characters',
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _handleCreate(),
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                  ),
                ),
                validator: (value) {
                  if ((value ?? '').trim().length < 6) {
                    return 'Password must be at least 6 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              PharmaPrimaryButton(
                label: 'Create Staff Login',
                leadingIcon: Icons.person_add_alt_1_rounded,
                trailingIcon: null,
                isLoading: context.watch<AuthProvider>().isLoading,
                onPressed: _handleCreate,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
