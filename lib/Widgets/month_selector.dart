import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Import pour le retour haptique
import 'package:intl/intl.dart';
import 'package:calendrier_autonomie/utils/seasonal_colors.dart';

class MonthSelector extends StatefulWidget {
  final DateTime focusedDate;
  final ValueChanged<DateTime> onMonthSelected;

  const MonthSelector({
    super.key,
    required this.focusedDate,
    required this.onMonthSelected,
  });

  @override
  State<MonthSelector> createState() => _MonthSelectorState();
}

class _MonthSelectorState extends State<MonthSelector> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelectedMonth());
  }

  @override
  void didUpdateWidget(covariant MonthSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusedDate.month != widget.focusedDate.month || oldWidget.focusedDate.year != widget.focusedDate.year) {
      _scrollToSelectedMonth();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSelectedMonth() {
    if (_scrollController.hasClients) {
      final double monthWidth = 90.0;
      final double screenWidth = MediaQuery.of(context).size.width;
      final double targetOffset = (monthWidth * (widget.focusedDate.month - 1)) - (screenWidth / 2) + (monthWidth / 2);

      _scrollController.animateTo(
        targetOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final monthFormat = DateFormat.MMM('fr_FR');
    final currentTheme = seasonalThemes[getSeason(widget.focusedDate)]!;

    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: currentTheme.scaffoldBackgroundColor,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        itemCount: 12,
        itemBuilder: (context, index) {
          final month = index + 1;
          final monthDate = DateTime(widget.focusedDate.year, month);
          final isSelected = month == widget.focusedDate.month;

          return GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact(); // Vibration subtile
              widget.onMonthSelected(monthDate);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 90,
              margin: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 10.0),
              decoration: BoxDecoration(
                color: isSelected ? currentTheme.primaryColor : Colors.white,
                borderRadius: BorderRadius.circular(30.0),
                border: Border.all(
                  color: isSelected ? currentTheme.primaryColor : Colors.grey.shade300,
                  width: 1.5,
                ),
                boxShadow: isSelected
                    ? [BoxShadow(color: currentTheme.primaryColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))]
                    : [],
              ),
              alignment: Alignment.center,
              child: Text(
                toBeginningOfSentenceCase(monthFormat.format(monthDate))!,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 14,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
