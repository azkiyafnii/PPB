import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'AuthService.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const AuthWrapper(),
      theme: ThemeData(fontFamily: "Roboto"),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().userChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) return const HomePage();
        return const LoginPage();
      },
    );
  }
}

//LOGIN PAGE
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailC = TextEditingController();
  final passC = TextEditingController();
  bool isLoading = false;

  final auth = AuthService();

  void _login() async {
    if (emailC.text.isEmpty || passC.text.isEmpty) {
      _showMsg("Kosong mana bisa login");
      return;
    }

    setState(() => isLoading = true);

    User? user = await auth.login(emailC.text.trim(), passC.text.trim());

    setState(() => isLoading = false);

    if (user != null) {
      _showMsg("Login Berhasil");
    } else {
      _showMsg("Login Gagal");
    }
  }

  void _showMsg(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff8f1ff),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 25),
              const Text(
                "Welcome Back",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 5),
              const Text(
                "Login terlebih dahulu untuk masuk ke aplikasi.",
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),

              const SizedBox(height: 30),

              _inputField(
                label: "Email",
                icon: Icons.email_outlined,
                controller: emailC,
              ),
              const SizedBox(height: 15),
              _inputField(
                label: "Password",
                icon: Icons.lock_outline,
                controller: passC,
                isPassword: true,
              ),

              const SizedBox(height: 25),

              _purpleButton(
                text: "Login",
                onPressed: isLoading ? null : _login,
              ),

              const SizedBox(height: 20),

              Center(
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RegisterPage()),
                    );
                  },
                  child: const Text(
                    "Belum punya akun? Daftar",
                    style: TextStyle(color: Colors.blue),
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

// Widget Input Field
Widget _inputField({
  required String label,
  required IconData icon,
  required TextEditingController controller,
  bool isPassword = false,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.black26),
      color: Colors.white,
    ),
    child: TextField(
      controller: controller,
      obscureText: isPassword,
      decoration: InputDecoration(
        border: InputBorder.none,
        labelText: label,
        prefixIcon: Icon(icon),
      ),
    ),
  );
}

// Purple Button
Widget _purpleButton({required String text, required VoidCallback? onPressed}) {
  return ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      minimumSize: const Size(double.infinity, 50),
      backgroundColor: Colors.purple,
      disabledBackgroundColor: Colors.purple.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    child: Text(text, style: const TextStyle(color: Colors.white)),
  );
}

// REGISTER PAGE
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final emailC = TextEditingController();
  final passC = TextEditingController();
  bool isLoading = false;

  final auth = AuthService();

  void _register() async {
    if (emailC.text.isEmpty || passC.text.isEmpty) {
      _msg("Jangan kosong woiii");
      return;
    }

    setState(() => isLoading = true);

    User? user = await auth.register(emailC.text.trim(), passC.text.trim());

    setState(() => isLoading = false);

    if (user != null) {
      _msg("Registrasi Berhasil");
      Navigator.pop(context);
    } else {
      _msg("Register Gagal");
    }
  }

  void _msg(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff8f1ff),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 25),
              const Text(
                "Create Account",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 5),
              const Text(
                "Silakan isi data di bawah untuk membuat akun baru.",
                style: TextStyle(color: Colors.black54),
              ),

              const SizedBox(height: 30),

              _inputField(
                label: "Email",
                icon: Icons.email_outlined,
                controller: emailC,
              ),
              const SizedBox(height: 15),
              _inputField(
                label: "Password",
                icon: Icons.lock_outline,
                controller: passC,
                isPassword: true,
              ),

              const SizedBox(height: 25),

              _purpleButton(
                text: "Create Account",
                onPressed: isLoading ? null : _register,
              ),

              const SizedBox(height: 15),

              Center(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Text(
                    "Sudah punya akun? Login",
                    style: TextStyle(color: Colors.blue),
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

//HOME PAGE
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xfff8f1ff),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Berhasil Login",
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "${user?.email}",
              style: const TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 25),
            _purpleButton(
              text: "Logout",
              onPressed: () => AuthService().logout(),
            ),
          ],
        ),  
      ),
    );
  }
}
