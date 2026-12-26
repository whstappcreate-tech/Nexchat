
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const NexChatApp());
}

class NexChatApp extends StatelessWidget {
  const NexChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NEXCHAT',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF101820),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00C896),
        ),
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final phoneController = TextEditingController();
  final otpController = TextEditingController();

  String verificationId = '';
  bool codeSent = false;
  bool loading = false;
  String message = '';

  Future<void> sendOTP() async {
    String phone = phoneController.text.trim();

    if (phone.isEmpty) {
      setState(() => message = 'Phone number එක ඇතුළත් කරන්න');
      return;
    }

    // Sri Lankan number format
    if (phone.startsWith('0')) {
      phone = '+94${phone.substring(1)}';
    } else if (!phone.startsWith('+')) {
      phone = '+94$phone';
    }

    setState(() {
      loading = true;
      message = '';
    });

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phone,
        timeout: const Duration(seconds: 60),

        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            await FirebaseAuth.instance.signInWithCredential(credential);
            if (mounted) {
              setState(() => loading = false);
              openHome();
            }
          } catch (e) {
            if (mounted) {
              setState(() {
                loading = false;
                message = 'Login අසාර්ථකයි: $e';
              });
            }
          }
        },

        verificationFailed: (FirebaseAuthException e) {
          if (mounted) {
            setState(() {
              loading = false;
              message = e.message ?? 'Phone verification අසාර්ථකයි';
            });
          }
        },

        codeSent: (String id, int? resendToken) {
          if (mounted) {
            setState(() {
              verificationId = id;
              codeSent = true;
              loading = false;
              message = 'OTP Code එක ඇතුළත් කරන්න';
            });
          }
        },

        codeAutoRetrievalTimeout: (String id) {
          verificationId = id;
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
          message = 'දෝෂයක් ඇතිවුණා: $e';
        });
      }
    }
  }

  Future<void> verifyOTP() async {
    if (otpController.text.trim().isEmpty ||
        verificationId.isEmpty) {
      setState(() => message = 'OTP Code එක ඇතුළත් කරන්න');
      return;
    }

    setState(() {
      loading = true;
      message = '';
    });

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otpController.text.trim(),
      );

      await FirebaseAuth.instance.signInWithCredential(credential);

      if (mounted) {
        setState(() => loading = false);
        openHome();
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
          message = e.message ?? 'OTP Code එක වැරදියි';
        });
      }
    }
  }

  void openHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
    );
  }

  @override
  void dispose() {
    phoneController.dispose();
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.chat_bubble,
                  size: 85,
                  color: Color(0xFF00C896),
                ),
                const SizedBox(height: 18),
                const Text(
                  'NEXCHAT',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Connect with everyone',
                  style: TextStyle(color: Colors.white60),
                ),
                const SizedBox(height: 45),

                if (!codeSent) ...[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Phone Number'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      hintText: '07XXXXXXXX',
                      prefixIcon: Icon(Icons.phone),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: loading ? null : sendOTP,
                      child: const Text('SEND OTP'),
                    ),
                  ),
                ] else ...[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Enter OTP Code'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: const InputDecoration(
                      hintText: '6 digit code',
                      prefixIcon: Icon(Icons.lock),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: loading ? null : verifyOTP,
                      child: const Text('VERIFY & LOGIN'),
                    ),
                  ),
                  TextButton(
                    onPressed: loading
                        ? null
                        : () {
                            setState(() {
                              codeSent = false;
                              otpController.clear();
                              message = '';
                            });
                          },
                    child: const Text('Change phone number'),
                  ),
                ],

                const SizedBox(height: 20),
                if (loading)
                  const CircularProgressIndicator(),

                if (message.isNotEmpty)
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF00C896),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('NEXCHAT'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LoginPage(),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle,
              color: Color(0xFF00C896),
              size: 75,
            ),
            const SizedBox(height: 20),
            const Text(
              'Welcome to NEXCHAT!',
              style: TextStyle(fontSize: 23),
            ),
            const SizedBox(height: 12),
            Text(user?.phoneNumber ?? ''),
          ],
        ),
      ),
    );
  }
}
