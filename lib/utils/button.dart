import 'package:flutter/material.dart';
import 'package:pos/component/loading-component.dart';
import 'package:pos/utils/app-theme.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class GradientSubmitButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final double width;
  final BoxDecoration decoration;
  double circularNo;
  bool isSubmitting;

  GradientSubmitButton({
    super.key,
    required this.onPressed,
    required this.text,
    required this.width,
    BoxDecoration? decoration,
    this.circularNo = 10,
    this.isSubmitting = false,
  }) : decoration =
           decoration ??
           BoxDecoration(
             gradient: const LinearGradient(
               colors: [kHomeGreen, kHomeInk],
               begin: Alignment.centerLeft,
               end: Alignment.centerRight,
             ),
             borderRadius: BorderRadius.circular(circularNo),
             boxShadow: [
               BoxShadow(
                 color: kHomeGreen.withOpacity(.22),
                 blurRadius: 10,
                 offset: const Offset(0, 4),
               ),
             ],
           );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: decoration,
        child: ShadButton(
          backgroundColor: Colors.transparent,
          onPressed: isSubmitting ? null : onPressed,
          child: isSubmitting
              ? const LoadingWidget(color: Colors.white)
              : Text(text, style: const TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}
