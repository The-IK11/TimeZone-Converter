import 'package:flutter/material.dart';
import '../models/flight_timezone_model.dart';
import '../widgets/animated_app_bar.dart';

class TimeZoneConverterScreen extends StatefulWidget {
  const TimeZoneConverterScreen({super.key});

  @override
  State<TimeZoneConverterScreen> createState() => _TimeZoneConverterScreenState();
}

class _TimeZoneConverterScreenState extends State<TimeZoneConverterScreen>
    with TickerProviderStateMixin {
  late AnimationController _toggleController;
  
  bool isLocalTime = true;
  
  // Sample flight data
  late List<FlightTimezone> flights;

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controller for smooth transitions
    _toggleController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    // Initialize sample flight data
    final now = DateTime.now();
    flights = [
      FlightTimezone(
        departureAirport: 'EMA',
        arrivalAirport: 'KRK',
        flightCode: 'FR 3473',
        departureTime: now.add(const Duration(hours: 4, minutes: 10)),
        arrivalTime: now.add(const Duration(hours: 7, minutes: 20)),
      ),
      FlightTimezone(
        departureAirport: 'KRK',
        arrivalAirport: 'EMA',
        flightCode: 'FR 3473',
        departureTime: now.add(const Duration(hours: 4, minutes: 10)),
        arrivalTime: now.add(const Duration(hours: 7, minutes: 20)),
      ),
    ];
  }

  @override
  void dispose() {
    _toggleController.dispose();
    super.dispose();
  }

  void _toggleTimeFormat() {
    setState(() {
      isLocalTime = !isLocalTime;
      if (isLocalTime) {
        _toggleController.reverse();
      } else {
        _toggleController.forward();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: const AnimatedAppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with Title
                Padding(
                  padding: const EdgeInsets.only(top: 16.0, bottom: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Today's Flights",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Toggle Button with Animation
                      _buildAnimatedToggleButton(),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Flight Cards with Staggered Animation
                ..._buildFlightCards(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedToggleButton() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: const Color(0xFF444444),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleOption(
            label: 'Local',
            isSelected: isLocalTime,
            onTap: () {
              if (!isLocalTime) _toggleTimeFormat();
            },
          ),
          const SizedBox(width: 8),
          _buildToggleOption(
            label: 'UTC',
            isSelected: !isLocalTime,
            onTap: () {
              if (isLocalTime) _toggleTimeFormat();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildToggleOption({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF8B6F47) : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF888888),
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFlightCards() {
    return List.generate(
      flights.length,
      (index) => Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: _FlightCard(
          flight: flights[index],
          isLocalTime: isLocalTime,
          delayDuration: Duration(milliseconds: index * 100),
        ),
      ),
    );
  }
}

class _FlightCard extends StatefulWidget {
  final FlightTimezone flight;
  final bool isLocalTime;
  final Duration delayDuration;

  const _FlightCard({
    required this.flight,
    required this.isLocalTime,
    required this.delayDuration,
  });

  @override
  State<_FlightCard> createState() => _FlightCardState();
}

class _FlightCardState extends State<_FlightCard> with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _scaleController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    // Slide animation
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.5, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));
    
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOut),
    );
    
    // Scale animation for entrance
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );
    
    // Start animations with delay
    Future.delayed(widget.delayDuration, () {
      if (mounted) {
        _slideController.forward();
        _scaleController.forward();
      }
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: _buildCardContent(),
        ),
      ),
    );
  }

  Widget _buildCardContent() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF2A2A2A).withOpacity(0.9),
            const Color(0xFF1F1F1F).withOpacity(0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF8B6F47).withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Flight Code
            Text(
              widget.flight.flightCode,
              style: const TextStyle(
                color: Color(0xFF888888),
                fontSize: 12,
                fontWeight: FontWeight.w500,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 12),
            // Route with arrow
            Row(
              children: [
                Text(
                  widget.flight.departureAirport,
                  style: const TextStyle(
                    color: Color(0xFFFFA500),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.arrow_forward,
                        color: Color(0xFF8B6F47),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF8B6F47).withOpacity(0.5),
                                const Color(0xFF8B6F47).withOpacity(0.1),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  widget.flight.arrivalAirport,
                  style: const TextStyle(
                    color: Color(0xFFFFA500),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Time Display with Animation
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: Text(
                widget.flight.getTimeRange(widget.isLocalTime),
                key: ValueKey<bool>(widget.isLocalTime),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}