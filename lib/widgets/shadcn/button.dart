import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

enum ButtonVariant { primary, secondary, outline, ghost, destructive }

enum ButtonSize { sm, md, lg, icon }

class ShadcnButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final ButtonSize size;
  final bool isLoading;

  const ShadcnButton({
    super.key,
    required this.child,
    this.onPressed,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.md,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _getHeight(),
      width: size == ButtonSize.icon ? _getHeight() : null,
      child: _buildButton(),
    );
  }

  double _getHeight() {
    switch (size) {
      case ButtonSize.sm:
        return 32;
      case ButtonSize.md:
        return 40;
      case ButtonSize.lg:
        return 48;
      case ButtonSize.icon:
        return 40;
    }
  }

  Widget _buildButton() {
    final style = _getButtonStyle();

    if (variant == ButtonVariant.outline || variant == ButtonVariant.ghost) {
      return OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: style,
        child: _buildContent(),
      );
    }

    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: style,
      child: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
      );
    }
    return child;
  }

  ButtonStyle _getButtonStyle() {
    switch (variant) {
      case ButtonVariant.primary:
        return ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.primaryForeground,
          elevation: 0,
          padding: _getPadding(),
          shape: _getShape(),
        );
      case ButtonVariant.secondary:
        return ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondary,
          foregroundColor: AppColors.secondaryForeground,
          elevation: 0,
          padding: _getPadding(),
          shape: _getShape(),
        );
      case ButtonVariant.destructive:
        return ElevatedButton.styleFrom(
          backgroundColor: AppColors.destructive,
          foregroundColor: AppColors.destructiveForeground,
          elevation: 0,
          padding: _getPadding(),
          shape: _getShape(),
        );
      case ButtonVariant.outline:
        return OutlinedButton.styleFrom(
          foregroundColor: AppColors.secondaryForeground,
          side: const BorderSide(color: AppColors.border),
          padding: _getPadding(),
          shape: _getShape(),
        );
      case ButtonVariant.ghost:
        return OutlinedButton.styleFrom(
          foregroundColor: AppColors.secondaryForeground,
          side: BorderSide.none,
          padding: _getPadding(),
          shape: _getShape(),
        );
    }
  }

  EdgeInsets _getPadding() {
    if (size == ButtonSize.icon) return EdgeInsets.zero;
    switch (size) {
      case ButtonSize.sm:
        return const EdgeInsets.symmetric(horizontal: 12);
      case ButtonSize.md:
        return const EdgeInsets.symmetric(horizontal: 16);
      case ButtonSize.lg:
        return const EdgeInsets.symmetric(horizontal: 32);
      default:
        return const EdgeInsets.symmetric(horizontal: 16);
    }
  }

  OutlinedBorder _getShape() {
    return RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
  }
}
