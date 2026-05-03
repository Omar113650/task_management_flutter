// // lib/screens/verification_screen.dart
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'dart:async';
// import '../constants/app_colors.dart';
// import '../widgets/custom_widgets.dart';
// import 'home_screen.dart';
// import 'login_screen.dart';

// class VerificationScreen extends StatefulWidget {
//   final String email;
//   const VerificationScreen({super.key, required this.email});

//   @override
//   State<VerificationScreen> createState() => _VerificationScreenState();
// }

// class _VerificationScreenState extends State<VerificationScreen> {
//   bool _isLoading = false;
//   bool _isResending = false;
//   int _resendCooldown = 0;
//   Timer? _cooldownTimer;

//   Future<void> _checkVerification() async {
//     setState(() => _isLoading = true);

//     try {
//       await FirebaseAuth.instance.currentUser?.reload();
//       final user = FirebaseAuth.instance.currentUser;

//       if (!mounted) return;

//       if (user != null && user.emailVerified) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => const HomeScreen()),
//         );
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Email not verified yet. Please check your inbox or Spam folder.'),
//             backgroundColor: Colors.orange,
//           ),
//         );
//       }
//     } catch (e) {
//       print('Error checking verification: $e');
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }

//   Future<void> _resendEmail() async {
//     if (_resendCooldown > 0) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Please wait $_resendCooldown seconds before resending.'),
//           backgroundColor: Colors.orange,
//         ),
//       );
//       return;
//     }

//     setState(() => _isResending = true);

//     try {
//       await FirebaseAuth.instance.currentUser?.sendEmailVerification();
      
//       print('📧 Verification email RESENT successfully to: ${widget.email}');

//       if (!mounted) return;

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Verification email sent successfully!'),
//           backgroundColor: Colors.green,
//         ),
//       );

//       _startCooldown(60); // 60 seconds cooldown
//     } catch (e) {
//       print('❌ Failed to resend email: $e');
      
//       if (!mounted) return;

//       String message = 'Failed to send email. Please try again.';
//       if (e.toString().contains('too-many-requests')) {
//         message = 'Too many requests. Please try again later (30-60 minutes).';
//       }

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(message), backgroundColor: Colors.red),
//       );
//     } finally {
//       if (mounted) setState(() => _isResending = false);
//     }
//   }

//   void _startCooldown(int seconds) {
//     setState(() => _resendCooldown = seconds);

//     _cooldownTimer?.cancel();
//     _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (_resendCooldown > 1) {
//         setState(() => _resendCooldown--);
//       } else {
//         setState(() => _resendCooldown = 0);
//         timer.cancel();
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _cooldownTimer?.cancel();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 24),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               // Icon
//               Container(
//                 width: 90,
//                 height: 90,
//                 decoration: BoxDecoration(
//                   color: AppColors.primaryLight.withOpacity(0.2),
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(Icons.mark_email_read,
//                     color: Colors.white, size: 45),
//               ),

//               const SizedBox(height: 30),

//               const Text(
//                 'Verify Your Email',
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 26,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),

//               const SizedBox(height: 12),

//               Text(
//                 'We sent a verification link to\n${widget.email}',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   color: Colors.white.withOpacity(0.7),
//                   fontSize: 15,
//                   height: 1.6,
//                 ),
//               ),

//               const SizedBox(height: 40),

//               CustomButton(
//                 text: "I've Verified My Email",
//                 onTap: _checkVerification,
//                 isLoading: _isLoading,
//               ),

//               const SizedBox(height: 16),

//               CustomButton(
//                 text: _resendCooldown > 0 
//                     ? 'Resend Email ($_resendCooldown)' 
//                     : 'Resend Email',
//                 onTap: _resendEmail,
//                 isLoading: _isResending,
//                 color: Colors.white.withOpacity(0.15),
//               ),

//               const SizedBox(height: 30),

//               TextButton(
//                 onPressed: () {
//                   FirebaseAuth.instance.signOut();
//                   Navigator.pushReplacement(
//                     context,
//                     MaterialPageRoute(builder: (_) => const LoginScreen()),
//                   );
//                 },
//                 child: Text(
//                   'Back to Login',
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.6),
//                     fontSize: 14,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
// //   }
// // }















// // lib/screens/verification_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../constants/app_colors.dart';
import '../widgets/custom_widgets.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class VerificationScreen extends StatefulWidget {
  final String email;
  const VerificationScreen({super.key, required this.email});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  bool _isLoading = false;
  bool _isResending = false;

  Future<void> _checkVerification() async {
    setState(() => _isLoading = true);

    try {
      await FirebaseAuth.instance.currentUser?.reload();
      final user = FirebaseAuth.instance.currentUser;

      if (!mounted) return;

      if (user != null && user.emailVerified) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('البريد الإلكتروني لم يتم التحقق منه بعد. تحقق من الإنبوكس أو Spam'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      print('Error checking verification: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resendEmail() async {
    setState(() => _isResending = true);

    try {
      await FirebaseAuth.instance.currentUser?.sendEmailVerification();
      
      print('📧 Verification email RESENT successfully to: ${widget.email}'); // Print مهم

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ تم إرسال رابط التحقق مرة أخرى'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('❌ Failed to resend email: $e');
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فشل إرسال الإيميل: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.mark_email_read,
                    color: Colors.white, size: 45),
              ),

              const SizedBox(height: 30),

              const Text(
                'Verify Your Email',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'تم إرسال رابط التحقق إلى\n${widget.email}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 15,
                  height: 1.6,
                ),
              ),

              const SizedBox(height: 40),

              CustomButton(
                text: "لقد قمت بالتحقق",
                onTap: _checkVerification,
                isLoading: _isLoading,
              ),

              const SizedBox(height: 16),

              CustomButton(
                text: 'إعادة إرسال الإيميل',
                onTap: _resendEmail,
                isLoading: _isResending,
                color: Colors.white.withOpacity(0.15),
              ),

              const SizedBox(height: 30),

              TextButton(
                onPressed: () {
                  FirebaseAuth.instance.signOut();
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
                child: Text(
                  'العودة لتسجيل الدخول',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}