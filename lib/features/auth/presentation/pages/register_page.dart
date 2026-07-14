import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../bloc/auth_bloc.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(
          AuthRegisterRequested(
            fullName: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 768;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is RegisterSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Akun berhasil dibuat. Silakan masuk.')),
          );
          context.goNamed(AppRouteName.login);
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: isWide ? _wideLayout() : _narrowLayout(),
        ),
      ),
    );
  }

  Widget _wideLayout() => Row(
        children: [
          const Expanded(flex: 5, child: _BrandPanel()),
          Expanded(
            flex: 7,
            child: _FormPanel(
              formKey: _formKey,
              nameController: _nameController,
              emailController: _emailController,
              passwordController: _passwordController,
              confirmController: _confirmController,
              onSubmit: _submit,
            ),
          ),
        ],
      );

  Widget _narrowLayout() => SingleChildScrollView(
        child: Column(
          children: [
            const _BrandPanel(),
            _FormPanel(
              formKey: _formKey,
              nameController: _nameController,
              emailController: _emailController,
              passwordController: _passwordController,
              confirmController: _confirmController,
              onSubmit: _submit,
            ),
          ],
        ),
      );
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      color: AppColors.surfaceVariant,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book, size: 64, color: AppColors.primary),
            const SizedBox(height: AppSpacing.lg),
            Text('PustakaLite',
                style: textTheme.headlineLarge?.copyWith(
                    color: AppColors.primary,
                    fontSize: 57,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.25),
                textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Gerbang Anda menuju ribuan koleksi digital. Bergabunglah hari ini dan mulailah membaca.',
              style: textTheme.bodyLarge
                  ?.copyWith(color: AppColors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _FormPanel extends StatelessWidget {
  const _FormPanel({
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.confirmController,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmController;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.xl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 448),
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            final isLoading = state is AuthLoading;
            return Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Buat Akun Baru', style: textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text('Isi detail di bawah ini untuk mendaftar.',
                      style: textTheme.bodyMedium
                          ?.copyWith(color: AppColors.onSurfaceVariant)),
                  const SizedBox(height: AppSpacing.xl),
                  _M3TextField(
                    controller: nameController,
                    label: 'Nama Lengkap',
                    icon: Icons.person_outline,
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Nama lengkap wajib diisi' : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _M3TextField(
                    controller: emailController,
                    label: 'Alamat Email',
                    icon: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
                      if (!v.contains('@')) return 'Format email tidak valid';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _PasswordM3Field(
                    controller: passwordController,
                    label: 'Kata Sandi',
                    icon: Icons.lock_outline,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Kata sandi wajib diisi';
                      if (v.length < 6) return 'Minimal 6 karakter';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _PasswordM3Field(
                    controller: confirmController,
                    label: 'Konfirmasi Kata Sandi',
                    icon: Icons.key_outlined,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Konfirmasi kata sandi wajib diisi';
                      if (v != passwordController.text) return 'Kata sandi tidak cocok';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: isLoading ? null : onSubmit,
                      icon: isLoading
                          ? const SizedBox(
                              width: 20, height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: AppColors.onPrimary))
                          : const Icon(Icons.arrow_forward, size: 20),
                      label: const Text('Daftar'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Sudah memiliki akun? ',
                            style: textTheme.bodyMedium
                                ?.copyWith(color: AppColors.onSurfaceVariant)),
                        GestureDetector(
                          onTap: () => context.goNamed(AppRouteName.login),
                          child: Text('Masuk di sini',
                              style: textTheme.labelLarge?.copyWith(
                                  color: AppColors.primary,
                                  decoration: TextDecoration.underline,
                                  decorationColor: AppColors.primary,
                                  decorationThickness: 2)),
                        ),
                      ],
                    ),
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

class _M3TextField extends StatefulWidget {
  const _M3TextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.textInputAction,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;

  @override
  State<_M3TextField> createState() => _M3TextFieldState();
}

class _M3TextFieldState extends State<_M3TextField> {
  final _focusNode = FocusNode();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(() {
      final h = widget.controller.text.isNotEmpty;
      if (h != _hasText) setState(() => _hasText = h);
    });
    _focusNode.addListener(() => setState(() {}));
  }

  bool get _active => _focusNode.hasFocus || _hasText;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: _focusNode.hasFocus
            ? AppColors.surfaceContainer
            : AppColors.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        border: Border(
          bottom: BorderSide(
            color: _focusNode.hasFocus ? AppColors.primary : AppColors.outline,
            width: _focusNode.hasFocus ? 2 : 1,
          ),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 48, top: _active ? 6 : 16,
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    fontSize: _active ? 12 : 16,
                    color: _focusNode.hasFocus
                        ? AppColors.primary
                        : AppColors.onSurfaceVariant,
                  ),
              child: Text(widget.label),
            ),
          ),
          Positioned(
            left: 0, right: 0, bottom: 0, top: _active ? 16 : 0,
            child: TextFormField(
              controller: widget.controller,
              focusNode: _focusNode,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              validator: widget.validator,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.fromLTRB(52, 0, 16, 8),
                errorStyle: TextStyle(height: 0, fontSize: 0),
              ),
            ),
          ),
          Positioned(
            left: 16, top: 16,
            child: Icon(widget.icon, size: 24,
                color: _focusNode.hasFocus
                    ? AppColors.primary
                    : AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _PasswordM3Field extends StatefulWidget {
  const _PasswordM3Field({
    required this.controller,
    required this.label,
    required this.icon,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final FormFieldValidator<String>? validator;

  @override
  State<_PasswordM3Field> createState() => _PasswordM3FieldState();
}

class _PasswordM3FieldState extends State<_PasswordM3Field> {
  final _focusNode = FocusNode();
  bool _hasText = false;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(() {
      final h = widget.controller.text.isNotEmpty;
      if (h != _hasText) setState(() => _hasText = h);
    });
    _focusNode.addListener(() => setState(() {}));
  }

  bool get _active => _focusNode.hasFocus || _hasText;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: _focusNode.hasFocus
            ? AppColors.surfaceContainer
            : AppColors.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        border: Border(
          bottom: BorderSide(
            color: _focusNode.hasFocus ? AppColors.primary : AppColors.outline,
            width: _focusNode.hasFocus ? 2 : 1,
          ),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 48, top: _active ? 6 : 16,
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    fontSize: _active ? 12 : 16,
                    color: _focusNode.hasFocus
                        ? AppColors.primary
                        : AppColors.onSurfaceVariant,
                  ),
              child: Text(widget.label),
            ),
          ),
          Positioned(
            left: 0, right: 48, bottom: 0, top: _active ? 16 : 0,
            child: TextFormField(
              controller: widget.controller,
              focusNode: _focusNode,
              obscureText: _obscure,
              textInputAction: TextInputAction.next,
              validator: widget.validator,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.fromLTRB(52, 0, 0, 8),
                errorStyle: TextStyle(height: 0, fontSize: 0),
              ),
            ),
          ),
          Positioned(
            left: 16, top: 16,
            child: Icon(widget.icon, size: 24,
                color: _focusNode.hasFocus
                    ? AppColors.primary
                    : AppColors.onSurfaceVariant),
          ),
          Positioned(
            right: 4, top: 12,
            child: IconButton(
              onPressed: () => setState(() => _obscure = !_obscure),
              icon: Icon(
                  _obscure ? Icons.visibility_off : Icons.visibility,
                  size: 20,
                  color: AppColors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
