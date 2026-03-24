import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


class CustomTextField extends StatefulWidget {
  final TextEditingController? controller;
  final Function(String value) onChange;
  final String topHeading;
  final String hintText;
  final Color bgColor;
  final bool isEnabled;
  final Widget? rightIcon;
  final bool showTopHeading;
  final FontWeight topHeadingFontWeight;
  final Color? topHeadingTextColor;
  final int maxLines;
  final double? height;
  final Color? textFieldTextColor;
  final double? textFieldTextSize;
  final FontWeight? textFieldFontWeight;
  final bool isNumeric;
  final bool showError;
  final String? errorMessage;
  final bool isCommaRequired;
  final double? borderWidth;
  final bool isReadOnly;
  final bool isTextFieldActive;
  final Function() onTap;

  const CustomTextField(
      {super.key,
        this.isNumeric = false,
        this.bgColor = Colors.transparent,
        this.showTopHeading = true,
        required this.onTap,
        required this.isTextFieldActive,
        this.topHeadingFontWeight = FontWeight.w700,
        this.topHeadingTextColor = Colors.transparent,
        this.height,
        this.maxLines = 1,
        this.controller,
        this.rightIcon,
        this.isEnabled = true,
        this.textFieldTextColor = const Color(0xffffb7b7b7),
        this.textFieldTextSize,
        this.textFieldFontWeight,
        this.showError = false,
        this.errorMessage,
        this.isCommaRequired = false,
        required this.onChange,
        required this.topHeading,
        this.borderWidth,
        this.isReadOnly=false,
        required this.hintText});

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showTopHeading)
          RichText(
            text: TextSpan(
              children: <TextSpan>[
                TextSpan(
                  text: "${widget.topHeading} ",
                  style: TextStyle(
                      color: widget.topHeadingTextColor,
                      fontWeight: widget.topHeadingFontWeight,
                      fontSize:14),
                ),
                if (widget.isCommaRequired)
                  TextSpan(
                    text: "*",
                    style: TextStyle(
                        color: Colors.red,
                        fontWeight: widget.topHeadingFontWeight,
                        fontSize:  size.width * 0.009),
                  ),
              ],
            ),
          ),
        if (widget.showTopHeading)
          const SizedBox(
            height: 5,
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: widget.height??(size.height *0.075),
              // width: size.width * 0.4,
              padding:  EdgeInsets
                  .symmetric(
                  horizontal: size.width *
                      0.01),

              decoration: BoxDecoration(
                color:Colors.white,
                  borderRadius: BorderRadius.circular(8),border: Border.all(width:1,color:!(widget.isTextFieldActive)?const Color(0xffE8E8E8): const Color(0xff4D1277))
              ),
              child: TextField(
                controller: widget.controller,
onTap: widget.onTap,

                readOnly: widget.isReadOnly,
                keyboardType: widget.isNumeric
                    ? TextInputType.number
                    : TextInputType.name,
                inputFormatters: widget.isNumeric
                    ? <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                ]
                    : <TextInputFormatter>[],
                maxLines: widget.maxLines,
                enabled: widget.isEnabled,
                style: TextStyle(
                    color: widget.textFieldTextColor,
                    fontSize: widget.textFieldTextSize ?? size.width * 0.015,
                    fontWeight:
                    widget.textFieldFontWeight ?? FontWeight.normal),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: widget.hintText,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12,vertical:16),
                  hintStyle: const TextStyle(
                    color: Color(0xffffb7b7b7),
                    fontWeight: FontWeight.w400,
                    fontSize:14
                  ),
                  suffixIcon: widget.rightIcon ?? const SizedBox(),
                ),
                onChanged: (value) {
                  widget.onChange(value);
                },
              ),
            ),
            widget.showError
                ? Row(
              mainAxisAlignment: MainAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    widget.errorMessage ?? "Error Occurred!",
                    maxLines: 2,
                    overflow: TextOverflow.visible,
                    style:  TextStyle(
                      color: const Color(0xFFFF0000),
                      fontSize: size.width *0.0095,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            )
                : const SizedBox(),
          ],
        ),
      ],
    );
  }
}
