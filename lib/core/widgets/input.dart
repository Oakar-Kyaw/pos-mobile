import 'package:flutter/widgets.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:pos/utils/font-size.dart';
import 'package:pos/utils/app-theme.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

Widget customGap({double height = 20}) => SizedBox(height: height);

Widget customLabel(
  BuildContext context,
  String key,
  Color color, {
  double? fontSize,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Text(
      key.getString(context),
      style: TextStyle(
        fontSize: fontSize ?? FontSizeConfig.body(context),
        fontWeight: FontWeight.bold,
        color: color,
      ),
    ),
  );
}

Widget customInput(
  BuildContext context, {
  required dynamic label,
  required String placeholder,
  required TextEditingController controller,
  required Color labelColor,
  int maxLines = 1,
  TextInputType keyboardType = TextInputType.text,
  bool dialogStyle = false,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    child: ShadInputFormField(
      controller: controller,
      label: customLabel(
        context,
        label,
        dialogStyle ? kHomeGreen : labelColor,
        fontSize: dialogStyle ? 11 : null,
      ),
      maxLines: maxLines,
      keyboardType: keyboardType,
      placeholder: Text(
        placeholder.getString(context),
        style: TextStyle(
          fontSize: dialogStyle ? 12 : FontSizeConfig.body(context),
        ),
      ),
      padding: dialogStyle
          ? const EdgeInsets.symmetric(horizontal: 16, vertical: 14)
          : null,
      decoration: dialogStyle
          ? ShadDecoration(
              border: ShadBorder.all(
                color: const Color(0xFFDCE8D5),
                width: 1,
                radius: BorderRadius.circular(10),
              ),
              focusedBorder: ShadBorder.all(
                color: kHomeGreen,
                width: 1.2,
                radius: BorderRadius.circular(10),
              ),
            )
          : null,
    ),
  );
}
