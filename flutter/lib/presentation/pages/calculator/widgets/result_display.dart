import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../bloc/calculator/calculator_bloc.dart';
import '../../../theme/apple_colors.dart';
import '../../../theme/apple_text_styles.dart';

class ResultDisplay extends StatelessWidget {
  const ResultDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CalculatorBloc, CalculatorState>(
      builder: (context, state) {
        String result = '0';
        bool isError = false;
        
        if (state is CalculatorSuccess) {
          result = state.result.toString();
        } else if (state is CalculatorError) {
          result = 'خطأ';
          isError = true;
        } else if (state is CalculatorLoading) {
          result = 'جاري...';
        }
        
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          alignment: Alignment.bottomRight,
          child: Text(
            result,
            style: TextStyle(
              fontSize: 38.sp,
              fontWeight: FontWeight.bold,
              color: isError ? Colors.red : AppleColors.textPrimary,
            ),
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }
}
