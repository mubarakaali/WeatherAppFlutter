import 'package:flutter/material.dart';

class SaveCityButton extends StatelessWidget {
  const SaveCityButton({
    super.key,
    required this.isSaved,
    required this.onPressed,
  });

  final bool isSaved;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: FilledButton.tonalIcon(
        onPressed: onPressed,
        icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
        label: Text(isSaved ? 'Saved' : 'Save city'),
      ),
    );
  }
}
