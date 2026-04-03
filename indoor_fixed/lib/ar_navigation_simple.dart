// import 'package:flutter/material.dart';
// import 'package:camera/camera.dart';
// import 'package:flutter_tts/flutter_tts.dart';

// class ARNavigationSimple extends StatefulWidget {
//   final String destination;
//   final String startLocation;
  
//   const ARNavigationSimple({
//     Key? key,
//     required this.destination,
//     required this.startLocation,
//   }) : super(key: key);
  
//   @override
//   _ARNavigationSimpleState createState() => _ARNavigationSimpleState();
// }

// class _ARNavigationSimpleState extends State<ARNavigationSimple> with SingleTickerProviderStateMixin {
//   late CameraController _cameraController;
//   late FlutterTts _tts;
//   bool _isCameraInitialized = false;
//   bool _isNavigating = true;
//   int _currentStep = 0;
  
//   final List<Map<String, dynamic>> _navigationSteps = [
//     {
//       'instruction': 'Start walking straight ahead',
//       'icon': Icons.arrow_upward,
//       'distance': '15 meters',
//       'duration': 5,
//       'voice': 'Start walking straight ahead for 15 meters'
//     },
//     {
//       'instruction': 'Turn right at the corridor',
//       'icon': Icons.turn_right,
//       'distance': 'Right turn',
//       'duration': 3,
//       'voice': 'Turn right at the corridor'
//     },
//     {
//       'instruction': 'Continue straight to destination',
//       'icon': Icons.arrow_upward,
//       'distance': '10 meters',
//       'duration': 4,
//       'voice': 'Continue straight for 10 meters'
//     },
//     {
//       'instruction': 'You have arrived!',
//       'icon': Icons.flag,
//       'distance': 'Destination reached',
//       'duration': 2,
//       'voice': 'You have arrived at your destination'
//     }
//   ];
  
//   late AnimationController _animationController;
//   late Animation<double> _animation;
  
//   @override
//   void initState() {
//     super.initState();
//     _initializeCamera();
//     _initializeTTS();
//     _initializeAnimations();
//   }
  
//   void _initializeCamera() async {
//     try {
//       final cameras = await availableCameras();
//       final firstCamera = cameras.firstWhere(
//         (camera) => camera.lensDirection == CameraLensDirection.back,
//         orElse: () => cameras.first,
//       );
      
//       _cameraController = CameraController(
//         firstCamera,
//         ResolutionPreset.medium,
//       );
      
//       await _cameraController.initialize();
      
//       if (mounted) {
//         setState(() {
//           _isCameraInitialized = true;
//         });
//       }
      
//       // Start navigation after camera is ready
//       _startNavigation();
      
//     } catch (e) {
//       print('Camera initialization error: $e');
//       // If camera fails, still start navigation with fallback UI
//       _startNavigation();
//     }
//   }
  
//   void _initializeTTS() async {
//     _tts = FlutterTts();
//     await _tts.setLanguage("en-US");
//     await _tts.setSpeechRate(0.85);
//     await _tts.setVolume(1.0);
//   }
  
//   void _initializeAnimations() {
//     _animationController = AnimationController(
//       duration: const Duration(seconds: 2),
//       vsync: this,
//     )..repeat(reverse: true);
    
//     _animation = Tween<double>(begin: -10, end: 10).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: Curves.easeInOut,
//       ),
//     );
//   }
  
//   void _startNavigation() async {
//     await Future.delayed(Duration(seconds: 2));
    
//     for (int i = 0; i < _navigationSteps.length; i++) {
//       if (!_isNavigating) break;
      
//       setState(() {
//         _currentStep = i;
//       });
      
//       // Speak instruction
//       await _tts.speak(_navigationSteps[i]['voice'] as String);
      
//       // Wait for step duration
//       if (i < _navigationSteps.length - 1) {
//         await Future.delayed(Duration(seconds: _navigationSteps[i]['duration'] as int));
//       } else {
//         // Final step - arrival
//         await Future.delayed(Duration(seconds: 2));
//         _showArrivalDialog();
//       }
//     }
//   }
  
//   void _showArrivalDialog() {
//     _isNavigating = false;
//     _animationController.stop();
    
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         title: Row(
//           children: [
//             Icon(Icons.celebration, color: Colors.green),
//             SizedBox(width: 10),
//             Text('Destination Reached!', style: TextStyle(fontWeight: FontWeight.bold)),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(Icons.check_circle, color: Colors.green, size: 60),
//             SizedBox(height: 20),
//             Text(
//               widget.destination,
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue),
//               textAlign: TextAlign.center,
//             ),
//             SizedBox(height: 10),
//             Text(
//               'Navigation completed successfully',
//               style: TextStyle(color: Colors.grey),
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//         actions: [
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(context); // Close dialog
//               Navigator.pop(context); // Return to home
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.green,
//               foregroundColor: Colors.white,
//             ),
//             child: Text('Finish Navigation'),
//           ),
//         ],
//       ),
//     );
//   }
  
//   void _repeatInstruction() {
//     if (_currentStep < _navigationSteps.length) {
//       _tts.speak(_navigationSteps[_currentStep]['voice'] as String);
//     }
//   }
  
//   @override
//   Widget build(BuildContext context) {
//     final currentStep = _navigationSteps[_currentStep];
    
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('AR Navigation'),
//         backgroundColor: Colors.blue.shade800,
//         centerTitle: true,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back),
//           onPressed: () {
//             _isNavigating = false;
//             _tts.stop();
//             Navigator.pop(context);
//           },
//         ),
//       ),
//       body: Stack(
//         fit: StackFit.expand,
//         children: [
//           // Camera Background (or fallback)
//           if (_isCameraInitialized)
//             CameraPreview(_cameraController)
//           else
//             Container(
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [
//                     Colors.blue.shade900,
//                     Colors.black,
//                   ],
//                 ),
//               ),
//               child: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(Icons.camera_alt, size: 80, color: Colors.white54),
//                     SizedBox(height: 20),
//                     Text(
//                       'Live Camera View\n(AR Mode)',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(color: Colors.white54, fontSize: 18),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
          
//           // AR Overlay
//           Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topCenter,
//                 end: Alignment.bottomCenter,
//                 colors: [
//                   Colors.transparent,
//                   Colors.black.withOpacity(0.1),
//                   Colors.black.withOpacity(0.3),
//                 ],
//               ),
//             ),
//           ),
          
//           // Direction Indicator
//           Positioned(
//             top: MediaQuery.of(context).size.height * 0.3,
//             left: 0,
//             right: 0,
//             child: AnimatedBuilder(
//               animation: _animation,
//               builder: (context, child) {
//                 return Transform.translate(
//                   offset: Offset(0, _animation.value),
//                   child: Column(
//                     children: [
//                       Container(
//                         width: 120,
//                         height: 120,
//                         decoration: BoxDecoration(
//                           color: Colors.black.withOpacity(0.6),
//                           shape: BoxShape.circle,
//                           border: Border.all(color: Colors.green, width: 3),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.green.withOpacity(0.3),
//                               blurRadius: 20,
//                               spreadRadius: 5,
//                             ),
//                           ],
//                         ),
//                         child: Icon(
//                           currentStep['icon'] as IconData,
//                           size: 60,
//                           color: Colors.green,
//                         ),
//                       ),
//                       SizedBox(height: 15),
//                       Container(
//                         padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//                         decoration: BoxDecoration(
//                           color: Colors.black.withOpacity(0.7),
//                           borderRadius: BorderRadius.circular(20),
//                           border: Border.all(color: Colors.blue),
//                         ),
//                         child: Text(
//                           currentStep['distance'] as String,
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//           ),
          
//           // Navigation Info Panel
//           Positioned(
//             top: 50,
//             left: 20,
//             right: 20,
//             child: Container(
//               padding: EdgeInsets.all(15),
//               decoration: BoxDecoration(
//                 color: Colors.black.withOpacity(0.7),
//                 borderRadius: BorderRadius.circular(15),
//                 border: Border.all(color: Colors.blue.shade400),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         'AR Navigation Active',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       Container(
//                         padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                         decoration: BoxDecoration(
//                           color: Colors.blue,
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Text(
//                           'Step ${_currentStep + 1}/${_navigationSteps.length}',
//                           style: TextStyle(color: Colors.white),
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 10),
//                   Row(
//                     children: [
//                       Icon(Icons.location_on, color: Colors.green, size: 16),
//                       SizedBox(width: 8),
//                       Expanded(
//                         child: Text(
//                           'To: ${widget.destination}',
//                           style: TextStyle(color: Colors.white, fontSize: 14),
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
          
//           // Instruction Panel
//           Positioned(
//             bottom: 150,
//             left: 20,
//             right: 20,
//             child: Container(
//               padding: EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: Colors.black.withOpacity(0.8),
//                 borderRadius: BorderRadius.circular(15),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.blue.withOpacity(0.3),
//                     blurRadius: 15,
//                     spreadRadius: 3,
//                   ),
//                 ],
//               ),
//               child: Column(
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(Icons.volume_up, color: Colors.blue.shade300),
//                       SizedBox(width: 8),
//                       Text(
//                         'VOICE GUIDANCE',
//                         style: TextStyle(
//                           color: Colors.blue.shade300,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 10),
//                   Text(
//                     currentStep['instruction'] as String,
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
          
//           // Controls
//           Positioned(
//             bottom: 30,
//             left: 20,
//             right: 20,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 ElevatedButton.icon(
//                   icon: Icon(Icons.replay, size: 20),
//                   label: Text('Repeat'),
//                   onPressed: _repeatInstruction,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blue.shade700,
//                     foregroundColor: Colors.white,
//                     padding: EdgeInsets.symmetric(horizontal: 25, vertical: 15),
//                   ),
//                 ),
//                 ElevatedButton.icon(
//                   icon: Icon(Icons.stop, size: 20),
//                   label: Text('Stop'),
//                   onPressed: () {
//                     _isNavigating = false;
//                     _tts.stop();
//                     Navigator.pop(context);
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red.shade700,
//                     foregroundColor: Colors.white,
//                     padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
//                   ),
//                 ),
//               ],
//             ),
//           ),
          
//           // Progress Bar
//           Positioned(
//             bottom: 100,
//             left: 20,
//             right: 20,
//             child: Container(
//               height: 8,
//               decoration: BoxDecoration(
//                 color: Colors.black.withOpacity(0.5),
//                 borderRadius: BorderRadius.circular(4),
//               ),
//               child: FractionallySizedBox(
//                 alignment: Alignment.centerLeft,
//                 widthFactor: (_currentStep + 1) / _navigationSteps.length,
//                 child: Container(
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [Colors.blue, Colors.green],
//                     ),
//                     borderRadius: BorderRadius.circular(4),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
  
//   @override
//   void dispose() {
//     _animationController.dispose();
//     _tts.stop();
//     if (_isCameraInitialized) {
//       _cameraController.dispose();
//     }
//     super.dispose();
//   }
// }



//--------------------------------------------------------

// import 'package:flutter/material.dart';
// import 'package:camera/camera.dart';
// import 'package:flutter_tts/flutter_tts.dart';

// class ARNavigationSimple extends StatefulWidget {
//   final String destination;
//   final String startLocation;
  
//   const ARNavigationSimple({
//     Key? key,
//     required this.destination,
//     required this.startLocation,
//   }) : super(key: key);
  
//   @override
//   _ARNavigationSimpleState createState() => _ARNavigationSimpleState();
// }

// class _ARNavigationSimpleState extends State<ARNavigationSimple> with SingleTickerProviderStateMixin {
//   late CameraController _cameraController;
//   late FlutterTts _tts;
//   bool _isCameraInitialized = false;
//   bool _isNavigating = true;
//   int _currentStep = 0;
  
//   final List<Map<String, dynamic>> _navigationSteps = [
//     {
//       'instruction': 'Start walking straight ahead',
//       'icon': Icons.arrow_upward,
//       'distance': '15 meters',
//       'duration': 5,
//       'voice': 'Start walking straight ahead for 15 meters'
//     },
//     {
//       'instruction': 'Turn right at the corridor',
//       'icon': Icons.turn_right,
//       'distance': 'Right turn',
//       'duration': 3,
//       'voice': 'Turn right at the corridor'
//     },
//     {
//       'instruction': 'Continue straight to destination',
//       'icon': Icons.arrow_upward,
//       'distance': '10 meters',
//       'duration': 4,
//       'voice': 'Continue straight for 10 meters'
//     },
//     {
//       'instruction': 'You have arrived!',
//       'icon': Icons.flag,
//       'distance': 'Destination reached',
//       'duration': 2,
//       'voice': 'You have arrived at your destination'
//     }
//   ];
  
//   late AnimationController _animationController;
//   late Animation<double> _animation;
  
//   @override
//   void initState() {
//     super.initState();
//     _initializeCamera();
//     _initializeTTS();
//     _initializeAnimations();
//   }
  
//   void _initializeCamera() async {
//     try {
//       final cameras = await availableCameras();
//       final firstCamera = cameras.firstWhere(
//         (camera) => camera.lensDirection == CameraLensDirection.back,
//         orElse: () => cameras.first,
//       );
      
//       _cameraController = CameraController(
//         firstCamera,
//         ResolutionPreset.medium,
//       );
      
//       await _cameraController.initialize();
      
//       if (mounted) {
//         setState(() {
//           _isCameraInitialized = true;
//         });
//       }
      
//       // Start navigation after camera is ready
//       _startNavigation();
      
//     } catch (e) {
//       print('Camera initialization error: $e');
//       // If camera fails, still start navigation with fallback UI
//       _startNavigation();
//     }
//   }
  
//   void _initializeTTS() async {
//     _tts = FlutterTts();
//     await _tts.setLanguage("en-US");
//     // Lower the speech rate to a more natural pace
//     await _tts.setSpeechRate(0.6);
//     await _tts.setVolume(1.0);
//   }

//   // Build a spoken instruction dynamically so voice guidance reflects
//   // the actual start/destination and step details instead of relying
//   // on a hardcoded 'voice' string in the steps list.
//   String _buildVoiceInstruction(int index) {
//     final step = _navigationSteps[index];
//     final instruction = (step['instruction'] as String?) ?? '';
//     final distance = (step['distance'] as String?) ?? '';
//     final instrLower = instruction.toLowerCase();

//     if (instrLower.contains('arrived') || instrLower.contains('destination')) {
//       return 'You have arrived at ${widget.destination}.';
//     }

//     final distanceLower = distance.toLowerCase();
//     if (distanceLower.contains('meter')) {
//       return '$instruction for $distance towards ${widget.destination}.';
//     }

//     if (distanceLower.contains('turn') || instrLower.contains('turn')) {
//       return '$instruction. Then continue towards ${widget.destination}.';
//     }

//     return '$instruction towards ${widget.destination}.';
//   }
  
//   void _initializeAnimations() {
//     _animationController = AnimationController(
//       duration: const Duration(seconds: 2),
//       vsync: this,
//     )..repeat(reverse: true);
    
//     _animation = Tween<double>(begin: -10, end: 10).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: Curves.easeInOut,
//       ),
//     );
//   }
  
//   void _startNavigation() async {
//     await Future.delayed(Duration(seconds: 2));
    
//     for (int i = 0; i < _navigationSteps.length; i++) {
//       if (!_isNavigating) break;
      
//       setState(() {
//         _currentStep = i;
//       });
      
//       // Speak instruction (generate dynamically so it's not hardcoded)
//       await _tts.speak(_buildVoiceInstruction(i));
      
//       // Wait for step duration
//       if (i < _navigationSteps.length - 1) {
//         await Future.delayed(Duration(seconds: _navigationSteps[i]['duration'] as int));
//       } else {
//         // Final step - arrival
//         await Future.delayed(Duration(seconds: 2));
//         _showArrivalDialog();
//       }
//     }
//   }
  
//   void _showArrivalDialog() {
//     _isNavigating = false;
//     _animationController.stop();
    
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         title: Row(
//           children: [
//             Icon(Icons.celebration, color: Colors.green),
//             SizedBox(width: 10),
//             Text('Destination Reached!', style: TextStyle(fontWeight: FontWeight.bold)),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(Icons.check_circle, color: Colors.green, size: 60),
//             SizedBox(height: 20),
//             Text(
//               widget.destination,
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue),
//               textAlign: TextAlign.center,
//             ),
//             SizedBox(height: 10),
//             Text(
//               'Navigation completed successfully',
//               style: TextStyle(color: Colors.grey),
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//         actions: [
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(context); // Close dialog
//               Navigator.pop(context); // Return to home
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.green,
//               foregroundColor: Colors.white,
//             ),
//             child: Text('Finish Navigation'),
//           ),
//         ],
//       ),
//     );
//   }
  
//   void _repeatInstruction() {
//     if (_currentStep < _navigationSteps.length) {
//       _tts.speak(_buildVoiceInstruction(_currentStep));
//     }
//   }
  
//   @override
//   Widget build(BuildContext context) {
//     final currentStep = _navigationSteps[_currentStep];
    
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('AR Navigation'),
//         backgroundColor: Colors.blue.shade800,
//         centerTitle: true,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back),
//           onPressed: () {
//             _isNavigating = false;
//             _tts.stop();
//             Navigator.pop(context);
//           },
//         ),
//       ),
//       body: Stack(
//         fit: StackFit.expand,
//         children: [
//           // Camera Background (or fallback)
//           if (_isCameraInitialized)
//             CameraPreview(_cameraController)
//           else
//             Container(
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [
//                     Colors.blue.shade900,
//                     Colors.black,
//                   ],
//                 ),
//               ),
//               child: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(Icons.camera_alt, size: 80, color: Colors.white54),
//                     SizedBox(height: 20),
//                     Text(
//                       'Live Camera View\n(AR Mode)',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(color: Colors.white54, fontSize: 18),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
          
//           // AR Overlay
//           Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topCenter,
//                 end: Alignment.bottomCenter,
//                 colors: [
//                   Colors.transparent,
//                   Colors.black.withOpacity(0.1),
//                   Colors.black.withOpacity(0.3),
//                 ],
//               ),
//             ),
//           ),
          
//           // Direction Indicator
//           Positioned(
//             top: MediaQuery.of(context).size.height * 0.3,
//             left: 0,
//             right: 0,
//             child: AnimatedBuilder(
//               animation: _animation,
//               builder: (context, child) {
//                 return Transform.translate(
//                   offset: Offset(0, _animation.value),
//                   child: Column(
//                     children: [
//                       Container(
//                         width: 120,
//                         height: 120,
//                         decoration: BoxDecoration(
//                           color: Colors.black.withOpacity(0.6),
//                           shape: BoxShape.circle,
//                           border: Border.all(color: Colors.green, width: 3),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.green.withOpacity(0.3),
//                               blurRadius: 20,
//                               spreadRadius: 5,
//                             ),
//                           ],
//                         ),
//                         child: Icon(
//                           currentStep['icon'] as IconData,
//                           size: 60,
//                           color: Colors.green,
//                         ),
//                       ),
//                       SizedBox(height: 15),
//                       Container(
//                         padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//                         decoration: BoxDecoration(
//                           color: Colors.black.withOpacity(0.7),
//                           borderRadius: BorderRadius.circular(20),
//                           border: Border.all(color: Colors.blue),
//                         ),
//                         child: Text(
//                           currentStep['distance'] as String,
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//           ),
          
//           // Navigation Info Panel
//           Positioned(
//             top: 50,
//             left: 20,
//             right: 20,
//             child: Container(
//               padding: EdgeInsets.all(15),
//               decoration: BoxDecoration(
//                 color: Colors.black.withOpacity(0.7),
//                 borderRadius: BorderRadius.circular(15),
//                 border: Border.all(color: Colors.blue.shade400),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         'AR Navigation Active',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       Container(
//                         padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                         decoration: BoxDecoration(
//                           color: Colors.blue,
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Text(
//                           'Step ${_currentStep + 1}/${_navigationSteps.length}',
//                           style: TextStyle(color: Colors.white),
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 10),
//                   Row(
//                     children: [
//                       Icon(Icons.location_on, color: Colors.green, size: 16),
//                       SizedBox(width: 8),
//                       Expanded(
//                         child: Text(
//                           'To: ${widget.destination}',
//                           style: TextStyle(color: Colors.white, fontSize: 14),
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
          
//           // Instruction Panel
//           Positioned(
//             bottom: 150,
//             left: 20,
//             right: 20,
//             child: Container(
//               padding: EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: Colors.black.withOpacity(0.8),
//                 borderRadius: BorderRadius.circular(15),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.blue.withOpacity(0.3),
//                     blurRadius: 15,
//                     spreadRadius: 3,
//                   ),
//                 ],
//               ),
//               child: Column(
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(Icons.volume_up, color: Colors.blue.shade300),
//                       SizedBox(width: 8),
//                       Text(
//                         'VOICE GUIDANCE',
//                         style: TextStyle(
//                           color: Colors.blue.shade300,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 10),
//                   Text(
//                     currentStep['instruction'] as String,
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
          
//           // Controls
//           Positioned(
//             bottom: 30,
//             left: 20,
//             right: 20,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 ElevatedButton.icon(
//                   icon: Icon(Icons.replay, size: 20),
//                   label: Text('Repeat'),
//                   onPressed: _repeatInstruction,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blue.shade700,
//                     foregroundColor: Colors.white,
//                     padding: EdgeInsets.symmetric(horizontal: 25, vertical: 15),
//                   ),
//                 ),
//                 ElevatedButton.icon(
//                   icon: Icon(Icons.stop, size: 20),
//                   label: Text('Stop'),
//                   onPressed: () {
//                     _isNavigating = false;
//                     _tts.stop();
//                     Navigator.pop(context);
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red.shade700,
//                     foregroundColor: Colors.white,
//                     padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
//                   ),
//                 ),
//               ],
//             ),
//           ),
          
//           // Progress Bar
//           Positioned(
//             bottom: 100,
//             left: 20,
//             right: 20,
//             child: Container(
//               height: 8,
//               decoration: BoxDecoration(
//                 color: Colors.black.withOpacity(0.5),
//                 borderRadius: BorderRadius.circular(4),
//               ),
//               child: FractionallySizedBox(
//                 alignment: Alignment.centerLeft,
//                 widthFactor: (_currentStep + 1) / _navigationSteps.length,
//                 child: Container(
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [Colors.blue, Colors.green],
//                     ),
//                     borderRadius: BorderRadius.circular(4),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
  
//   @override
//   void dispose() {
//     _animationController.dispose();
//     _tts.stop();
//     if (_isCameraInitialized) {
//       _cameraController.dispose();
//     }
//     super.dispose();
//   }
// }

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_tts/flutter_tts.dart';

class ARNavigationSimple extends StatefulWidget {
  final String destination;
  final String startLocation;
  final List<Map<String, dynamic>>? pathData;
  
  const ARNavigationSimple({
    Key? key,
    required this.destination,
    required this.startLocation,
    this.pathData,
  }) : super(key: key);
  
  @override
  _ARNavigationSimpleState createState() => _ARNavigationSimpleState();
}

class _ARNavigationSimpleState extends State<ARNavigationSimple> with SingleTickerProviderStateMixin {
  late CameraController _cameraController;
  late FlutterTts _tts;
  bool _isCameraInitialized = false;
  bool _isNavigating = true;
  int _currentStep = 0;
  late List<Map<String, dynamic>> _navigationSteps;
  String _lastVoice = '';
  late AnimationController _animationController;
  late Animation<double> _animation;
  
  @override
  void initState() {
    super.initState();
    _initializeNavigationSteps();
    _initializeCamera();
    _initializeTTS();
    _initializeAnimations();
  }
  
  void _initializeNavigationSteps() {
    // Use path data if provided, otherwise use simplified steps
    if (widget.pathData != null && widget.pathData!.isNotEmpty) {
      // Debug: print raw pathData so we can confirm distances are present
      try {
        // ignore: avoid_print
        print('[ARNavigation] Raw pathData: ${widget.pathData}');
      } catch (e) {}
      // Insert initial direction-alignment step
      List<Map<String, dynamic>> allSteps = [];
      
      // Add direction alignment as first step
      allSteps.add({
        'step': 0,
        'name': 'Direction Alignment',
        'instruction': 'Please align yourself to face the correct direction',
        'distance': 0.0,
        'tiles': 0,
        'type': 'align',
        'side': 'center',
        'voice': _generateDirectionAlignmentVoice(),
        'icon': Icons.my_location,
        'duration': 5,
      });
      
      // Pre-calculate remaining distance for better voice guidance
      double totalRemaining = 0.0;
      for (var s in widget.pathData!) {
        totalRemaining += (s['distance'] as double?) ?? 0.0;
      }

      double runningConsumed = 0.0;
      final mappedSteps = widget.pathData!.map((step) {
        final double stepDist = (step['distance'] as double?) ?? 0.0;
        final double remainingAfter = (totalRemaining - runningConsumed - stepDist).clamp(0.0, double.infinity);

        final mapped = {
          'step': step['step'] ?? 0,
          'name': step['name'] ?? 'Step',
          'instruction': step['instruction'] ?? 'Continue',
          'distance': stepDist,
          'remaining': remainingAfter,
          'tiles': step['tiles'] ?? 0,
          'type': step['type'] ?? 'walk',
          'side': step['side'] ?? 'center',
          'icon': _getIconForStep(step['type'] as String),
          'duration': _calculateDuration(stepDist),
        };

        // Generate voice after mapping so voice can use distance/remaining
        mapped['voice'] = _generateVoiceInstruction(mapped);
        // Debug: log generated voice lines to help verify runtime output
        // (remove or guard behind a debug flag in production)
        try {
          // ignore: avoid_print
          print('[ARNavigation] Step ${mapped['step']}: ${mapped['voice']} (distance=${mapped['distance']})');
        } catch (e) {}

        runningConsumed += stepDist;
        return mapped;
      }).toList();
      
      // Add all mapped steps after the alignment step
      allSteps.addAll(mappedSteps);
      _navigationSteps = allSteps;
    } else {
      // Fallback to generic steps (NOT hardcoded for specific locations)
      _navigationSteps = [
        {
          'instruction': 'Begin walking from ${widget.startLocation}',
          'icon': Icons.play_arrow,
          'distance': 'Starting point',
          'duration': 3,
          'voice': 'Starting navigation from ${widget.startLocation}. Begin walking forward.',
        },
        {
          'instruction': 'Follow the corridor towards ${widget.destination}',
          'icon': Icons.arrow_upward,
          'distance': 'Corridor walk',
          'duration': 8,
          'voice': 'Continue straight along the main corridor.',
        },
        {
          'instruction': 'Approaching your destination',
          'icon': Icons.flag,
          'distance': 'Near destination',
          'duration': 4,
          'voice': 'You are approaching ${widget.destination}.',
        },
        {
          'instruction': 'You have arrived at ${widget.destination}',
          'icon': Icons.celebration,
          'distance': 'Arrived',
          'duration': 2,
          'voice': 'You have arrived at ${widget.destination}. Navigation complete.',
        }
      ];
    }
  }
  
  String _generateDirectionAlignmentVoice() {
    // Ask user to align themselves based on first meaningful step direction
    if (widget.pathData == null || widget.pathData!.isEmpty) {
      return 'Please face forward towards your destination.';
    }
    
    final firstStep = widget.pathData!.first;
    final String instruction = (firstStep['instruction'] as String?) ?? '';
    final String instrLower = instruction.toLowerCase();
    
    if (instrLower.contains('turn right')) {
      return 'Please rotate to your right so you are facing in the correct direction before we begin. Once aligned, we will start navigation.';
    } else if (instrLower.contains('turn left')) {
      return 'Please rotate to your left so you are facing in the correct direction before we begin. Once aligned, we will start navigation.';
    } else {
      return 'Please face forward towards ${widget.destination}. Make sure you are aligned in the correct direction before we begin navigation.';
    }
  }
  
  String _generateVoiceInstruction(Map<String, dynamic> step) {
    final String type = step['type'] as String;
    final String name = (step['name'] as String?) ?? '';
    final double distance = (step['distance'] as double?) ?? 0.0;
    final double remaining = (step['remaining'] as double?) ?? 0.0;
    final String side = (step['side'] as String?) ?? '';
    final String instruction = (step['instruction'] as String?) ?? '';
    final int tiles = (step['tiles'] as int?) ?? 0;
    
    // Customize voice instructions based on step type with detailed navigation info
    switch (type) {
      case 'align':
        return instruction; // Return the alignment voice generated separately
      
      case 'start':
        if (distance > 0) {
          final meters = distance.toStringAsFixed(1);
          final tileInfo = tiles > 0 ? ' across $tiles tiles' : '';
          return 'From ${widget.startLocation}, start walking straight ahead for $meters meters$tileInfo. $instruction';
        }
        return 'Starting navigation from ${widget.startLocation}. $instruction';
      
      case 'destination':
        if (distance > 0) {
          final meters = distance.toStringAsFixed(1);
          final tileInfo = tiles > 0 ? ' covering $tiles tiles' : '';
          return 'In $meters meters$tileInfo, you will arrive at ${widget.destination}. $instruction';
        }
        return 'You have arrived at ${widget.destination}. Navigation complete.';
      
      case 'cross':
        if (distance > 0) {
          final meters = distance.toStringAsFixed(1);
          final tileInfo = tiles > 0 ? ' across $tiles tiles' : '';
          return 'In $meters meters$tileInfo, cross the corridor from the $side side to the other side. $instruction';
        }
        return 'Cross the corridor to the other side. $instruction';
      
      case 'walk':
        if (distance > 0) {
          final meters = distance.toStringAsFixed(1);
          final tileInfo = tiles > 0 ? ' ($tiles tiles)' : '';
          if (remaining > 0) {
            final rem = remaining.toStringAsFixed(1);
            final remTiles = ((remaining / 0.9144).ceil());
            return 'Walk straight for $meters meters$tileInfo towards $name. After this, your destination ${widget.destination} will be about $rem meters further ahead across $remTiles more tiles';
          }
          return 'Walk straight for $meters meters$tileInfo. $instruction Heading towards $name';
        }
        return 'Continue walking. $instruction';
      
      case 'pass':
        if (distance > 0) {
          final meters = distance.toStringAsFixed(1);
          final tileInfo = tiles > 0 ? ' ($tiles tiles away)' : '';
          final sideText = side.isNotEmpty ? ' on your $side' : '';
          return 'In $meters meters$tileInfo, you will pass $name$sideText. $instruction';
        }
        return 'You will pass $name. $instruction';
      
      default:
        if (distance > 0) {
          final meters = distance.toStringAsFixed(1);
          final tileInfo = tiles > 0 ? ' ($tiles tiles)' : '';
          return '$instruction in $meters meters$tileInfo towards ${widget.destination}';
        }
        return '$instruction towards ${widget.destination}';
    }
  }
  
  IconData _getIconForStep(String type) {
    switch (type) {
      case 'start':
        return Icons.play_arrow;
      case 'destination':
        return Icons.flag;
      case 'cross':
        return Icons.compare_arrows;
      case 'walk':
        return Icons.arrow_forward;
      case 'pass':
        return Icons.arrow_upward;
      default:
        return Icons.directions_walk;
    }
  }
  
  int _calculateDuration(double distance) {
    // Calculate time based on distance (1.4 m/s walking speed)
    if (distance <= 0) return 3;
    final seconds = (distance / 1.4).ceil();
    return seconds.clamp(2, 20); // Min 2 seconds, max 20 seconds
  }
  
  void _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      final firstCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      
      _cameraController = CameraController(
        firstCamera,
        ResolutionPreset.medium,
      );
      
      await _cameraController.initialize();
      
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
      
      // Start navigation after camera is ready
      _startNavigation();
      
    } catch (e) {
      print('Camera initialization error: $e');
      // If camera fails, still start navigation with fallback UI
      _startNavigation();
    }
  }
  
  void _initializeTTS() async {
    _tts = FlutterTts();
    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.7); // Slower, more natural pace
    await _tts.setVolume(1.0);
  }
  
  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    _animation = Tween<double>(begin: -10, end: 10).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }
  
  void _startNavigation() async {
    await Future.delayed(const Duration(seconds: 2));
    
    for (int i = 0; i < _navigationSteps.length; i++) {
      if (!_isNavigating) break;
      
      setState(() {
        _currentStep = i;
      });
      
      // Speak instruction
      final voice = _navigationSteps[i]['voice'] as String;
      // Debug: print voice about to be spoken and store for on-screen debug
      _lastVoice = voice;
      try {
        // ignore: avoid_print
        print('[ARNavigation] Speaking step $i: $voice');
      } catch (e) {}
      await _tts.speak(voice);
      
      // Wait for step duration (based on actual distance)
      if (i < _navigationSteps.length - 1) {
        final duration = _navigationSteps[i]['duration'] as int;
        await Future.delayed(Duration(seconds: duration));
      } else {
        // Final step - arrival
        await Future.delayed(const Duration(seconds: 3));
        _showArrivalDialog();
      }
    }
  }
  
  void _showArrivalDialog() {
    _isNavigating = false;
    _animationController.stop();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.celebration, color: Colors.green),
            const SizedBox(width: 10),
            Text('🎉 Arrived at ${widget.destination}', 
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 60),
            const SizedBox(height: 20),
            Text(
              widget.destination,
              style: const TextStyle(
                fontSize: 20, 
                fontWeight: FontWeight.bold, 
                color: Colors.blue
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'From: ${widget.startLocation}',
              style: const TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            if (widget.pathData != null && widget.pathData!.isNotEmpty)
              _buildTripSummary(),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Return to home
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Finish Navigation'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildTripSummary() {
    if (widget.pathData == null || widget.pathData!.isEmpty) {
      return const SizedBox();
    }
    
    double totalDistance = 0;
    for (var step in widget.pathData!) {
      totalDistance += step['distance'] as double;
    }
    
    final estimatedTime = (totalDistance / 1.4 / 60).toStringAsFixed(1);
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total Distance:', 
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
              Text('${totalDistance.toStringAsFixed(1)} m', 
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('Estimated Time:', 
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
              Text('$estimatedTime min', 
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
  
  void _repeatInstruction() {
    if (_currentStep < _navigationSteps.length) {
      final voice = _navigationSteps[_currentStep]['voice'] as String;
      _lastVoice = voice;
      _tts.speak(voice);
    }
  }

  String _distanceLabel(dynamic d) {
    if (d == null) return '';
    if (d is double) {
      return '${d.toStringAsFixed(1)} m';
    }
    return d.toString();
  }
  
  @override
  Widget build(BuildContext context) {
    final currentStep = _navigationSteps[_currentStep];
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('AR Navigation'),
        backgroundColor: Colors.blue.shade800,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            _isNavigating = false;
            _tts.stop();
            Navigator.pop(context);
          },
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera Background (or fallback)
          if (_isCameraInitialized)
            CameraPreview(_cameraController)
          else
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.blue.shade900,
                    Colors.black,
                  ],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.camera_alt, size: 80, color: Colors.white54),
                    const SizedBox(height: 20),
                    const Text(
                      'Live Camera View\n(AR Mode)',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white54, fontSize: 18),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'To: ${widget.destination}',
                      style: const TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
          
          // AR Overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.1),
                  Colors.black.withOpacity(0.3),
                ],
              ),
            ),
          ),

          // Debug: show last generated voice line on-screen (helps verify TTS text)
          if (_lastVoice.isNotEmpty)
            Positioned(
              top: 10,
              left: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _lastVoice,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          
          // Direction Indicator
          Positioned(
            top: MediaQuery.of(context).size.height * 0.3,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _animation.value),
                  child: Column(
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.green, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withOpacity(0.3),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Icon(
                          currentStep['icon'] as IconData,
                          size: 60,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.blue),
                        ),
                        child: Column(
                          children: [
                            Text(
                              _distanceLabel(currentStep['distance']),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Step ${_currentStep + 1}/${_navigationSteps.length}',
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          
          // Navigation Info Panel
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.blue.shade400),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'AR Navigation Active',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'To: ${widget.destination}',
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.my_location, color: Colors.green, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'From: ${widget.startLocation}',
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // Instruction Panel
          Positioned(
            bottom: 150,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.8),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 15,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.volume_up, color: Colors.blue.shade300),
                      const SizedBox(width: 8),
                      const Text(
                        'VOICE GUIDANCE',
                        style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    currentStep['instruction'] as String,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Destination: ${widget.destination}',
                    style: TextStyle(
                      color: Colors.yellow.shade300,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Controls
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.replay, size: 20),
                  label: const Text('Repeat'),
                  onPressed: _repeatInstruction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                  ),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.stop, size: 20),
                  label: const Text('Stop'),
                  onPressed: () {
                    _isNavigating = false;
                    _tts.stop();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  ),
                ),
              ],
            ),
          ),
          
          // Progress Bar
          Positioned(
            bottom: 100,
            left: 20,
            right: 20,
            child: Container(
              height: 8,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: (_currentStep + 1) / _navigationSteps.length,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue, Colors.green],
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    _tts.stop();
    if (_isCameraInitialized) {
      _cameraController.dispose();
    }
    super.dispose();
  }
}