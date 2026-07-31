import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/tooltip_models.dart';
import '../widgets/highlighted_target.dart';
import '../widgets/tooltip_overlay.dart';
import '../data/sample_tooltip_data.dart';
import 'second_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Map<String, GlobalKey> _targetRegistry = {};
  String _dropdownValue = 'Red';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startTooltipCampaign();
    });
  }

  void _startTooltipCampaign() {
    final campaign = TooltipCampaign.fromJson(jsonDecode(sampleTooltipJson));

    TooltipOverlayManager.show(
      context: context,
      steps: campaign.details.tooltips,
      targetRegistry: _targetRegistry,
      onFinished: () {
        debugPrint('Tooltip campaign finished');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SecondScreen()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.camera_alt), label: 'Second'),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Hi, Prem',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Target 1: feedback_input
              TooltipTarget(
                targetId: 'feedback_input',
                registry: _targetRegistry,
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Feedback',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Center(
                child: OutlinedButton(
                  onPressed: () {},
                  child: const Text('Click Event'),
                ),
              ),
              const SizedBox(height: 24),

              // Target 2: dropdown
              Center(
                child: TooltipTarget(
                  targetId: 'dropdown',
                  registry: _targetRegistry,
                  child: DropdownButton<String>(
                    value: _dropdownValue,
                    items: ['Red', 'Green', 'Blue']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (val) {
                      setState(() => _dropdownValue = val ?? _dropdownValue);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Slider(value: 0.3, onChanged: (_) {}),
              const SizedBox(height: 24),

              Center(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SecondScreen()),
                    );
                  },
                  child: const Text('Go to Second Page'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}