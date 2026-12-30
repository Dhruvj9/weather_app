import 'package:flutter/material.dart';

class SearchCityBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSubmit;
  final bool enabled;

  const SearchCityBar({
    super.key,
    required this.controller,
    required this.onSubmit,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => onSubmit(),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: 'Search city (e.g. Ahmedabad, Mumbai)',
        hintStyle: const TextStyle(color: Colors.white60),
        prefixIcon: const Icon(Icons.search, color: Colors.white70),
        suffixIcon: IconButton(
          icon: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
          onPressed: enabled ? onSubmit : null,
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.12),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}