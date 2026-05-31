import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AttendanceActionButton extends StatefulWidget {
  const AttendanceActionButton({
    super.key,
    required this.isLoading,
    required this.isCheckedIn,
    required this.canSubmit,
    required this.onTap,
  });

  final bool isLoading;
  final bool isCheckedIn;
  final bool canSubmit;
  final VoidCallback? onTap;

  @override
  State<AttendanceActionButton> createState() => _AttendanceActionButtonState();
}

class _AttendanceActionButtonState extends State<AttendanceActionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 90),
      reverseDuration: const Duration(milliseconds: 220),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.94).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.isCheckedIn
        ? [AppColors.error, const Color(0xFFE57373)]
        : [AppColors.success, const Color(0xFF66BB6A)];

    final bool active = widget.canSubmit && !widget.isLoading;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: widget.canSubmit ? 1.0 : 0.52,
      child: GestureDetector(
        onTapDown: active ? (_) => _ctrl.forward() : null,
        onTapUp: (_) => _ctrl.reverse(),
        onTapCancel: () => _ctrl.reverse(),
        onTap: active ? widget.onTap : null,
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, child) =>
              Transform.scale(scale: _scale.value, child: child),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: 58,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: colors),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: colors.first.withValues(alpha: 0.30),
                  blurRadius: 16,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Center(
              child: widget.isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.4,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.isCheckedIn
                              ? Icons.logout_rounded
                              : Icons.login_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          widget.isCheckedIn ? 'Check Out' : 'Check In',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
