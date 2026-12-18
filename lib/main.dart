
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const StudentHub());
}

class StudentHub extends StatelessWidget {
  const StudentHub({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudentHub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blueGrey,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool loading = true;
  bool loggedIn = false;

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  Future<void> checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      loggedIn = prefs.getBool('login') ?? false;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return loggedIn ? const Dashboard() : const LoginPage();
  }
}

// LOGIN AND REGISTRATION

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();

  bool register = false;
  bool loading = false;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> submit() async {
    final userEmail = email.text.trim();
    final userPassword = password.text;

    if (userEmail.isEmpty || userPassword.isEmpty) {
      showMessage('Please fill in all fields');
      return;
    }

    if (!userEmail.contains('@')) {
      showMessage('Enter a valid email address');
      return;
    }

    if (userPassword.length < 6) {
      showMessage('Password must be at least 6 characters');
      return;
    }

    setState(() => loading = true);

    try {
      final prefs = await SharedPreferences.getInstance();

      if (register) {
        if (prefs.getString('email') == userEmail) {
          showMessage('Account already exists');
          setState(() => loading = false);
          return;
        }

        await prefs.setString('email', userEmail);
        await prefs.setString('password', userPassword);
      } else {
        if (prefs.getString('email') != userEmail ||
            prefs.getString('password') != userPassword) {
          showMessage('Incorrect email or password');
          setState(() => loading = false);
          return;
        }
      }

      await prefs.setBool('login', true);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Dashboard()),
      );
    } catch (e) {
      showMessage('Something went wrong. Please try again.');
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StudentHub'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.school,
                size: 65,
                color: Colors.blueGrey,
              ),
              const SizedBox(height: 20),
              Text(
                register ? 'Create Account' : 'Welcome Back',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                register
                    ? 'Register to use StudentHub'
                    : 'Login to your student account',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: loading ? null : submit,
                  child: Text(
                    loading
                        ? 'Please wait...'
                        : register
                            ? 'Register'
                            : 'Login',
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() => register = !register);
                },
                child: Text(
                  register
                      ? 'Already have an account? Login'
                      : 'Create a new account',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// MAIN DASHBOARD

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int selected = 0;

  final sections = [
    'Dashboard',
    'My Courses',
    'Schedule',
    'Assignments',
    'My Profile',
  ];

  final icons = [
    Icons.dashboard_outlined,
    Icons.book_outlined,
    Icons.calendar_month_outlined,
    Icons.assignment_outlined,
    Icons.person_outline,
  ];

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('login', false);

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Widget sectionCard(IconData icon, String title, String subtitle) {
    return Card(
      elevation: 1,
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: Colors.blueGrey),
        title: Text(title),
        subtitle: Text(subtitle),
      ),
    );
  }

  Widget pageContent() {
    switch (selected) {
      case 0:
        return ListView(
          children: [
            const Text(
              'Welcome, Student!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text('Manage your academic activities in one place.'),
            const SizedBox(height: 25),
            const Text(
              'My Dashboard',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            sectionCard(Icons.book, 'My Courses', 'View your courses'),
            sectionCard(Icons.calendar_month, 'Schedule', 'Check your classes'),
            sectionCard(Icons.assignment, 'Assignments', 'Manage your tasks'),
            sectionCard(Icons.person, 'My Profile', 'Student information'),
          ],
        );

      case 1:
        return ListView(
          children: [
            const Text(
              'My Courses',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            sectionCard(Icons.computer, 'Mobile Programming',
                'Learn mobile application development'),
            sectionCard(Icons.security, 'Information Security',
                'Study security concepts'),
            sectionCard(Icons.code, 'Programming',
                'Learn programming fundamentals'),
          ],
        );

      case 2:
        return ListView(
          children: [
            const Text(
              'Class Schedule',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            sectionCard(Icons.calendar_today, 'Monday', 'Class schedule'),
            sectionCard(Icons.calendar_today, 'Wednesday', 'Class schedule'),
            sectionCard(Icons.calendar_today, 'Friday', 'Class schedule'),
          ],
        );

      case 3:
        return ListView(
          children: [
            const Text(
              'Assignments',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            sectionCard(Icons.assignment, 'Mobile App Project',
                'Complete your mobile programming project'),
            sectionCard(Icons.assignment, 'Security Report',
                'Prepare your security assignment'),
          ],
        );

      default:
        return FutureBuilder<SharedPreferences>(
          future: SharedPreferences.getInstance(),
          builder: (context, snapshot) {
            final userEmail = snapshot.data?.getString('email') ?? '';

            return ListView(
              children: [
                const Text(
                  'My Profile',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                const CircleAvatar(
                  radius: 40,
                  child: Icon(Icons.person, size: 45),
                ),
                const SizedBox(height: 15),
                const Text(
                  'Student Account',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  userEmail,
                  textAlign: TextAlign.center,
                ),
              ],
            );
          },
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StudentHub'),
        centerTitle: true,
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blueGrey),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'StudentHub',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            for (int i = 0; i < sections.length; i++)
              ListTile(
                leading: Icon(icons[i]),
                title: Text(sections[i]),
                selected: selected == i,
                onTap: () {
                  setState(() => selected = i);
                  Navigator.pop(context);
                },
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: logout,
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: pageContent(),
      ),
    );
  }
}
