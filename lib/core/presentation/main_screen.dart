import 'package:flutter/material.dart';
import 'package:opennutritracker/features/home/presentation/widgets/new_home_page.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // The new home page has its own navigation built-in
    return const NewHomePage();
  }
}
