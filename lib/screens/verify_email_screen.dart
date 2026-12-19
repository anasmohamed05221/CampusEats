import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../auth/auth_errors.dart';

class VerifyEmailScreen extends StatefulWidget {
  final FirebaseAuth auth;
  final VoidCallback onVerified;

  const VerifyEmailScreen({
    super.key,
    required this.auth,
    required this.onVerified,
  });

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool isBusy = false;
  String message = '';

  @override
  void initState() {
    super.initState();
    sendVerification();
  }

  Future<void> sendVerification() async {
    if (isBusy) return;
    setState(() {
      isBusy = true;
    });
    try {
      await widget.auth.currentUser!.sendEmailVerification();
      if (!mounted) return;
      setState(() {
        message = 'Verification email sent. Check your inbox and spam folder.';
      });
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() {
          message = authErrorMessage(error);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          message = 'Unable to send the email. Please try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isBusy = false;
        });
      }
    }
  }

  Future<void> checkVerification() async {
    if (isBusy) return;
    setState(() {
      isBusy = true;
    });
    try {
      // Firebase caches this value. Reload it after the email link is opened.
      await widget.auth.currentUser!.reload();
      if (!mounted) return;
      if (widget.auth.currentUser!.emailVerified) {
        await widget.auth.currentUser!.getIdToken(true);
        if (!mounted) return;
        widget.onVerified();
      } else {
        setState(() {
          message = 'Your email is not verified yet. Open the link first, then check again.';
        });
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() {
          message = authErrorMessage(error);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          message = 'Unable to check verification. Please try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isBusy = false;
        });
      }
    }
  }

  Future<void> signOut() async {
    if (isBusy) return;
    setState(() {
      isBusy = true;
    });
    try {
      await widget.auth.signOut();
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() {
          message = authErrorMessage(error);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          message = 'Unable to sign out. Please try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          isBusy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Verify your email')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            Icon(
              Icons.mark_email_unread_outlined,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text('Check your inbox.', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 12),
            Text(
              widget.auth.currentUser?.email ?? '',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Open the verification link, then return here to continue.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            if (message.isNotEmpty)
              Text(message, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: isBusy ? null : checkVerification,
              child: Text(
                isBusy ? 'Please wait...' : 'I have verified my email',
              ),
            ),
            TextButton(
              onPressed: isBusy ? null : sendVerification,
              child: const Text('Resend email'),
            ),
            TextButton(
              onPressed: isBusy ? null : signOut,
              child: const Text('Back to login'),
            ),
          ],
        ),
      ),
    );
  }
}
