import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../bloc/calculator/calculator_bloc.dart';
import '../../../theme/apple_colors.dart';
import '../../../theme/apple_text_styles.dart';

class ExpressionDisplay extends StatelessWidget {
  const ExpressionDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CalculatorBloc, CalculatorState>(
      builder: (context, state) {
        String expression = '';
        
        if (state is CalculatorEditing) {
          expression = state.expression;
        } else if (state is CalculatorLoading) {
          expression = state.expression;
        } else if (state is CalculatorSuccess) {
          expression = state.expression;
        } else if (state is CalculatorError) {
          expression = state.expression;
        }
        
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          alignment: Alignment.bottomRight,
          child: Text(
            expression.isEmpty ? '' : expression,
            style: TextStyle(
              fontSize: 20.sp,
              color: AppleColors.textSecondary,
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
