import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const PreciseTelemetryApp());
}

class PreciseTelemetryApp extends StatelessWidget {
  const PreciseTelemetryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Position Telemetry',
      theme: ThemeData.dark().copyWith(
        primaryColor: const Color(0xFF0D47A1), // Deep Blue base
        scaffoldBackgroundColor: Colors.transparent, // Let gradient show through
      ),
      home: const TelemetryScreen(),
    );
  }
}

class TelemetryScreen extends StatefulWidget {
  const TelemetryScreen({super.key});

  @override
  State<TelemetryScreen> createState() => _TelemetryScreenState();
}

class _TelemetryScreenState extends State<TelemetryScreen> {
  // Logic Variables: Initialized with placeholders
  String _latitude = "0.0000";
  String _longitude = "0.0000";
  String _status = "Standby";
  Color _statusColor = Colors.grey;

  // STEP 5: Logic Function (Permission checks and fetching)
  Future<void> _determinePosition() async {
    setState(() {
      _status = "Updating...";
      _statusColor = Colors.orange;
    });

    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _status = "GPS Disabled.";
        _statusColor = Colors.red;
      });
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _status = "Permissions Denied.";
          _statusColor = Colors.red;
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _status = "Permissions Locked.";
        _statusColor = Colors.red;
      });
      return;
    }

    // Success: Get position and update state variables
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      setState(() {
        // Output formatting: 4 decimal places
        _latitude = position.latitude.toStringAsFixed(4);
        _longitude = position.longitude.toStringAsFixed(4);
        _status = "Active";
        _statusColor = Colors.greenAccent;
      });
    } catch (e) {
      setState(() {
        _status = "Fetch Error.";
        _statusColor = Colors.red;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // We use a Stack to layer the gradient background and the content
    return Container(
      decoration: const BoxDecoration(
        // DESIGN: Background Gradient (Deep Blue to Cyan-Teal)
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF011627), // Deepest dark blue
            Color(0xFF01579B), // Rich Blue
            Color(0xFF00E5FF), // Bright Cyan-Teal
          ],
          stops: [0.0, 0.6, 1.0],
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'PRECISE POSITION',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent, // AppBar over gradient
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // DESIGN: Central Telemetry Card (Glassmorphic look)
              Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4), // Semitranslucent background
                  borderRadius: BorderRadius.circular(20),
                  // DESIGN: Glowing Border
                  border: Border.all(
                    color: const Color(0xFF00E5FF).withOpacity(0.8), // Cyan border
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E5FF).withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // DESIGN: Target Icon (Stylized)
                    Icon(
                      Icons.location_searching,
                      size: 60,
                      color: const Color(0xFF00E5FF),
                    ),
                    const SizedBox(height: 30),

                    // STEP 6: Displaying Lat/Lng variables in styled widgets
                    _buildDataRow('LATITUDE', _latitude),
                    const SizedBox(height: 20),
                    _buildDataRow('LONGITUDE', _longitude),
                    
                    const SizedBox(height: 30),

                    // DESIGN: Status Indicator Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _status.toUpperCase(),
                          style: TextStyle(
                            color: _statusColor,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 60), // Space before FAB area
            ],
          ),
        ),
        // DESIGN: Floating Action Button (FAB)
        floatingActionButton: FloatingActionButton.large(
          onPressed: _determinePosition, // Triggers STEP 5 Logic
          backgroundColor: const Color(0xFF00E5FF),
          foregroundColor: const Color(0xFF011627),
          child: const Icon(Icons.sync_rounded),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }

  // Helper function to build a styled data row
  Widget _buildDataRow(String label, String value) {
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: Color(0xFFE0F7FA), // Light Cyan text
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF00E5FF), // Bright Cyan value
            fontSize: 48,
            fontWeight: FontWeight.w900, // Very Bold
            fontFamily: 'Monospace', // Aligns numbers well
          ),
        ),
      ],
    );
  }
}