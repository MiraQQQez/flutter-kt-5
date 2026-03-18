import 'package:flutter/material.dart';

import 'user_profile.dart';
import 'user_session_storage.dart';

class UserProfileApp extends StatefulWidget {
  const UserProfileApp({super.key, required this.storage});

  final UserSessionStorage storage;

  @override
  State<UserProfileApp> createState() => _UserProfileAppState();
}

class _UserProfileAppState extends State<UserProfileApp> {
  late Future<UserSession> _sessionFuture;
  UserSession? _overriddenSession;

  @override
  void initState() {
    super.initState();
    _sessionFuture = widget.storage.readSession();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Профиль пользователя',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D6E6E),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7F3),
        useMaterial3: true,
      ),
      home: FutureBuilder<UserSession>(
        future: _sessionFuture,
        builder: (BuildContext context, AsyncSnapshot<UserSession> snapshot) {
          if (snapshot.connectionState != ConnectionState.done &&
              _overriddenSession == null) {
            return const _LoadingScreen();
          }

          if (snapshot.hasError && _overriddenSession == null) {
            return _ErrorScreen(onRetry: _reloadSession);
          }

          final UserSession session =
              _overriddenSession ??
              snapshot.data ??
              const UserSession(isAuthorized: false);

          if (session.isAuthorized && session.profile != null) {
            return HomeScreen(
              profile: session.profile!,
              onLogout: () => _logout(session),
            );
          }

          return AuthScreen(
            initialProfile: session.profile,
            onSubmit: _authorize,
          );
        },
      ),
    );
  }

  Future<void> _authorize(UserProfile profile) async {
    final UserSession nextSession = UserSession(
      isAuthorized: true,
      profile: profile,
    );

    await widget.storage.saveSession(nextSession);

    if (!mounted) {
      return;
    }

    setState(() {
      _overriddenSession = nextSession;
    });
  }

  void _reloadSession() {
    setState(() {
      _sessionFuture = widget.storage.readSession();
      _overriddenSession = null;
    });
  }

  Future<void> _logout(UserSession currentSession) async {
    final UserSession nextSession = currentSession.copyWith(
      isAuthorized: false,
    );

    await widget.storage.saveSession(nextSession);

    if (!mounted) {
      return;
    }

    setState(() {
      _overriddenSession = nextSession;
    });
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.onSubmit, this.initialProfile});

  final UserProfile? initialProfile;
  final Future<void> Function(UserProfile profile) onSubmit;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _cityController;
  late final TextEditingController _aboutController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final UserProfile? profile = widget.initialProfile;
    _nameController = TextEditingController(text: profile?.name ?? '');
    _emailController = TextEditingController(text: profile?.email ?? '');
    _cityController = TextEditingController(text: profile?.city ?? '');
    _aboutController = TextEditingController(text: profile?.about ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _cityController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool hasStoredProfile = widget.initialProfile != null;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFD7EFE6), Color(0xFFF4F7F3)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Icon(
                              Icons.person_outline,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Авторизация',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Введите данные пользователя. Они будут сохранены локально и показаны на главной странице.',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          if (hasStoredProfile) ...<Widget>[
                            const SizedBox(height: 12),
                            Text(
                              'Данные подставлены из локального хранилища.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Имя',
                              border: OutlineInputBorder(),
                            ),
                            textInputAction: TextInputAction.next,
                            validator: (String? value) {
                              final String text = value?.trim() ?? '';
                              if (text.length < 2) {
                                return 'Введите имя минимум из 2 символов';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _emailController,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            validator: (String? value) {
                              final String text = value?.trim() ?? '';
                              if (!text.contains('@') || text.startsWith('@')) {
                                return 'Введите корректный email';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _cityController,
                            decoration: const InputDecoration(
                              labelText: 'Город',
                              border: OutlineInputBorder(),
                            ),
                            textInputAction: TextInputAction.next,
                            validator: (String? value) {
                              if ((value?.trim() ?? '').isEmpty) {
                                return 'Введите город';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _aboutController,
                            decoration: const InputDecoration(
                              labelText: 'О себе',
                              border: OutlineInputBorder(),
                              alignLabelWithHint: true,
                            ),
                            minLines: 3,
                            maxLines: 4,
                            textInputAction: TextInputAction.done,
                            validator: (String? value) {
                              final String text = value?.trim() ?? '';
                              if (text.length < 5) {
                                return 'Напишите несколько слов о себе';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _isSaving ? null : _submit,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                child: _isSaving
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text('Сохранить и войти'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    await widget.onSubmit(
      UserProfile(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        city: _cityController.text.trim(),
        about: _aboutController.text.trim(),
      ),
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _isSaving = false;
    });
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.profile, required this.onLogout});

  final UserProfile profile;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Главная'),
        backgroundColor: Colors.transparent,
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: onLogout,
              icon: const Icon(Icons.logout),
              label: const Text('Выйти'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFF0D6E6E), Color(0xFF4BAF8F)],
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Здравствуйте, ${profile.name}!',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Ваши данные загружены из локального хранилища.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _InfoCard(
            title: 'Личные данные',
            children: <Widget>[
              _InfoRow(
                icon: Icons.mail_outline,
                label: 'Email',
                value: profile.email,
              ),
              _InfoRow(
                icon: Icons.location_on_outlined,
                label: 'Город',
                value: profile.city,
              ),
              _InfoRow(
                icon: Icons.badge_outlined,
                label: 'О себе',
                value: profile.about,
              ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton.tonalIcon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text('Выйти из аккаунта'),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 16),
              const Text(
                'Не удалось загрузить сохранённые данные.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: onRetry, child: const Text('Повторить')),
            ],
          ),
        ),
      ),
    );
  }
}
