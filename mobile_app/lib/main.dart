import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

const firebaseOptions = FirebaseOptions(
  apiKey: 'AIzaSyBoA5LwbW2zujwA6onLBmmucaHywI-9oLo',
  appId: '1:391996543119:web:a1c4411cdcd3cbc3d3e0fa',
  messagingSenderId: '391996543119',
  projectId: 'cloud-quest-mustufa',
  authDomain: 'cloud-quest-mustufa.firebaseapp.com',
  storageBucket: 'cloud-quest-mustufa.firebasestorage.app',
);

const emulatorHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  if (emulatorHost.isNotEmpty) {
    await FirebaseAuth.instance.useAuthEmulator(emulatorHost, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(emulatorHost, 8080);
    FirebaseFunctions.instance.useFunctionsEmulator(emulatorHost, 5001);
  }
  runApp(const CloudQuestApp());
}

class CloudQuestApp extends StatelessWidget {
  const CloudQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cloud Quest',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff342f96)),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return snapshot.data == null ? const SignInScreen() : QuestScreen(user: snapshot.data!);
      },
    );
  }
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  String? status;
  bool busy = false;

  Future<void> authenticate({required bool create}) async {
    setState(() {
      busy = true;
      status = create ? 'Creating account…' : 'Signing in…';
    });
    try {
      if (create) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        final message = switch (error.code) {
          'invalid-credential' || 'wrong-password' => 'The email or password is not correct.',
          'invalid-email' => 'Enter a valid email address.',
          'email-already-in-use' => 'That email already has an account. Sign in instead.',
          'weak-password' => 'Choose a password with at least six characters.',
          'network-request-failed' => 'The phone cannot reach the local Firebase emulator.',
          _ => 'Authentication failed (${error.code}). ${error.message ?? 'Try again.'}',
        };
        setState(() => status = message);
      }
    } finally {
      if (mounted) setState(() => busy = false);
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
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 48),
            Text('Firebase Cloud Quest', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 12),
            Text('Build your cloud confidence.', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 16),
            const Text("Sign in to read today's challenge and your private progress."),
            const SizedBox(height: 32),
            TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder())),
            const SizedBox(height: 20),
            FilledButton(onPressed: busy ? null : () => authenticate(create: false), child: const Text('Sign in')),
            OutlinedButton(onPressed: busy ? null : () => authenticate(create: true), child: const Text('Create account')),
            if (status != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(status!)),
          ],
        ),
      ),
    );
  }
}

class QuestScreen extends StatefulWidget {
  const QuestScreen({super.key, required this.user});

  final User user;

  @override
  State<QuestScreen> createState() => _QuestScreenState();
}

class _QuestScreenState extends State<QuestScreen> {
  final question = TextEditingController();
  String? coachStatus;
  String? completionStatus;
  bool coachBusy = false;
  bool completionBusy = false;

  Stream<DocumentSnapshot<Map<String, dynamic>>> get progress =>
      FirebaseFirestore.instance.doc('users/${widget.user.uid}/progress/today').snapshots();

  Future<void> askCoach() async {
    final text = question.text.trim();
    if (text.isEmpty || text.length > 300) {
      setState(() => coachStatus = 'Enter a question of 300 characters or fewer.');
      return;
    }
    setState(() {
      coachBusy = true;
      coachStatus = 'Thinking…';
    });
    try {
      final result = await FirebaseFunctions.instance.httpsCallable('askQuestCoach').call({'question': text});
      if (mounted) setState(() => coachStatus = result.data['reply'] as String);
    } on FirebaseFunctionsException catch (error) {
      if (mounted) setState(() => coachStatus = error.message ?? 'The Quest Coach is unavailable.');
    } finally {
      if (mounted) setState(() => coachBusy = false);
    }
  }

  Future<void> completeQuest() async {
    setState(() {
      completionBusy = true;
      completionStatus = 'Recording completion…';
    });
    try {
      final result = await FirebaseFunctions.instance.httpsCallable('completeQuest').call();
      final data = Map<String, dynamic>.from(result.data as Map);
      if (mounted) {
        setState(() => completionStatus = data['alreadyCompleted'] == true
            ? 'Already completed. Your reward was not duplicated.'
            : 'Quest complete: 10 points and the First Quest badge earned.');
      }
    } on FirebaseFunctionsException catch (error) {
      if (mounted) setState(() => completionStatus = error.message ?? 'Completion failed.');
    } finally {
      if (mounted) setState(() => completionBusy = false);
    }
  }

  @override
  void dispose() {
    question.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final challenge = FirebaseFirestore.instance.doc('challenges/today').snapshots();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cloud Quest'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: challenge,
        builder: (context, challengeSnapshot) {
          if (challengeSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!challengeSnapshot.hasData || !challengeSnapshot.data!.exists) {
            return const Center(child: Text("Today's challenge is not available."));
          }
          final data = challengeSnapshot.data!.data()!;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text("Today's quest", style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Text(data['title'] as String? ?? 'Cloud Quest', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 16),
              Text(data['prompt'] as String? ?? ''),
              const SizedBox(height: 24),
              StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: progress,
                builder: (context, progressSnapshot) {
                  final progressData = progressSnapshot.data?.data();
                  final completed = progressData?['completed'] == true;
                  return Card(
                    child: ListTile(
                      title: const Text('Your progress'),
                      subtitle: Text(completed ? 'Completed · ${progressData?['points'] ?? 0} points · ${progressData?['badgeId'] ?? 'first-quest'}' : 'Not completed yet'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              const Text('Quest Coach', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Ask for a grounded hint. The coach cannot change your progress.'),
              const SizedBox(height: 8),
              TextField(controller: question, maxLength: 300, maxLines: 3, decoration: const InputDecoration(hintText: 'What should I focus on?', border: OutlineInputBorder())),
              FilledButton(onPressed: coachBusy ? null : askCoach, child: const Text('Ask for a hint')),
              if (coachStatus != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(coachStatus!)),
              const Divider(height: 32),
              FilledButton(onPressed: completionBusy ? null : completeQuest, child: const Text('Complete quest and earn 10 points')),
              if (completionStatus != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(completionStatus!)),
            ],
          );
        },
      ),
    );
  }
}
