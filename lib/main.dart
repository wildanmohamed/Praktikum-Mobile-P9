import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF0B6E6E);
    return MaterialApp(
      title: 'Validasi Login & Register',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: seed),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: seed,
        brightness: Brightness.dark,
      ),
      home: const AuthPage(),
    );
  }
}

/// ---------------------------------------------------------------
/// Semua aturan validasi ada di sini.
/// Setiap fungsi mengembalikan pesan error, atau null jika valid.
/// ---------------------------------------------------------------
class Validators {
  static final _emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final _usernameRe = RegExp(r'^[A-Za-z0-9_]+$');

  static String? email(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Email wajib diisi.';
    if (!_emailRe.hasMatch(t)) {
      return 'Format email tidak valid. Contoh: nama@contoh.com';
    }
    return null;
  }

  static String? loginPassword(String? v) {
    if (v == null || v.isEmpty) return 'Kata sandi wajib diisi.';
    return null;
  }

  static String? username(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Nama pengguna wajib diisi.';
    if (t.length < 4) return 'Nama pengguna minimal 4 karakter.';
    if (t.length > 20) return 'Nama pengguna maksimal 20 karakter.';
    if (!_usernameRe.hasMatch(t)) {
      return 'Hanya boleh huruf, angka, dan garis bawah (_), tanpa spasi.';
    }
    return null;
  }

  static Map<String, bool> passwordRules(String v) => {
    'Minimal 8 karakter': v.length >= 8,
    'Huruf besar': RegExp(r'[A-Z]').hasMatch(v),
    'Huruf kecil': RegExp(r'[a-z]').hasMatch(v),
    'Angka': RegExp(r'\d').hasMatch(v),
    'Simbol (!@#\$…)': RegExp(r'[^A-Za-z0-9]').hasMatch(v),
  };

  static String? registerPassword(String? v) {
    if (v == null || v.isEmpty) return 'Kata sandi wajib diisi.';
    final missing = passwordRules(v).entries
        .where((e) => !e.value)
        .map((e) => e.key.toLowerCase())
        .toList();
    if (missing.isNotEmpty) {
      return 'Kata sandi belum memenuhi: ${missing.join(', ')}.';
    }
    return null;
  }

  static String? confirmPassword(String? v, String original) {
    if (v == null || v.isEmpty) return 'Ulangi kata sandi Anda.';
    if (v != original) return 'Kata sandi tidak sama.';
    return null;
  }

  static String? terms(bool? v) =>
      v == true ? null : 'Anda harus menyetujui syarat dan ketentuan.';
}

/// ---------------------------------------------------------------
/// Halaman utama: pindah antara Masuk dan Daftar
/// ---------------------------------------------------------------
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool _isLogin = true;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _isLogin ? 'Masuk ke akun' : 'Buat akun baru',
                        style: text.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isLogin
                            ? 'Isi email dan kata sandi Anda.'
                            : 'Lengkapi data berikut untuk mendaftar.',
                        style: text.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: true, label: Text('Masuk')),
                          ButtonSegment(value: false, label: Text('Daftar')),
                        ],
                        selected: {_isLogin},
                        onSelectionChanged: (s) =>
                            setState(() => _isLogin = s.first),
                      ),
                      const SizedBox(height: 20),
                      _isLogin
                          ? const LoginForm(key: ValueKey('login'))
                          : const RegisterForm(key: ValueKey('register')),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------
/// Form Masuk
/// ---------------------------------------------------------------
class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  List<String> _errors = [];

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _submit() {
    final errs = <String>[];
    final e1 = Validators.email(_email.text);
    final e2 = Validators.loginPassword(_pass.text);
    if (e1 != null) errs.add('Email: $e1');
    if (e2 != null) errs.add('Kata sandi: $e2');

    setState(() => _errors = errs);
    _formKey.currentState!.validate(); // tampilkan error di tiap kolom

    if (errs.isEmpty) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => TodoPage(user: _email.text.trim())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ErrorSummary(errors: _errors),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'nama@contoh.com',
              prefixIcon: Icon(Icons.mail_outline),
              border: OutlineInputBorder(),
            ),
            validator: Validators.email,
          ),
          const SizedBox(height: 16),
          PasswordField(
            controller: _pass,
            label: 'Kata sandi',
            validator: Validators.loginPassword,
            autofillHints: const [AutofillHints.password],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _submit, child: const Text('Masuk')),
        ],
      ),
    );
  }
}

/// ---------------------------------------------------------------
/// Form Daftar
/// ---------------------------------------------------------------
class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  bool _terms = false;
  List<String> _errors = [];

  @override
  void initState() {
    super.initState();
    // Perbarui daftar syarat kata sandi saat mengetik
    _pass.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _pass2.dispose();
    super.dispose();
  }

  void _submit() {
    final checks = <String, String?>{
      'Nama pengguna': Validators.username(_name.text),
      'Email': Validators.email(_email.text),
      'Kata sandi': Validators.registerPassword(_pass.text),
      'Ulangi kata sandi': Validators.confirmPassword(_pass2.text, _pass.text),
      'Syarat dan ketentuan': Validators.terms(_terms),
    };
    final errs = [
      for (final e in checks.entries)
        if (e.value != null) '${e.key}: ${e.value}',
    ];

    setState(() => _errors = errs);
    _formKey.currentState!.validate();

    if (errs.isEmpty) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => TodoPage(user: _name.text.trim())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final rules = Validators.passwordRules(_pass.text);
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ErrorSummary(errors: _errors),
          TextFormField(
            controller: _name,
            autofillHints: const [AutofillHints.username],
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Nama pengguna',
              hintText: 'budi_santoso',
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(),
            ),
            validator: Validators.username,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'nama@contoh.com',
              prefixIcon: Icon(Icons.mail_outline),
              border: OutlineInputBorder(),
            ),
            validator: Validators.email,
          ),
          const SizedBox(height: 16),
          PasswordField(
            controller: _pass,
            label: 'Kata sandi',
            validator: Validators.registerPassword,
            autofillHints: const [AutofillHints.newPassword],
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              for (final r in rules.entries)
                RuleItem(label: r.key, ok: r.value),
            ],
          ),
          const SizedBox(height: 16),
          PasswordField(
            controller: _pass2,
            label: 'Ulangi kata sandi',
            validator: (v) => Validators.confirmPassword(v, _pass.text),
            autofillHints: const [AutofillHints.newPassword],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 8),
          FormField<bool>(
            initialValue: _terms,
            validator: Validators.terms,
            builder: (state) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('Saya setuju dengan syarat dan ketentuan.'),
                  value: _terms,
                  onChanged: (v) {
                    setState(() => _terms = v ?? false);
                    state.didChange(v);
                  },
                ),
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 4),
                    child: Text(
                      state.errorText!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _submit, child: const Text('Buat akun')),
        ],
      ),
    );
  }
}

/// ---------------------------------------------------------------
/// Widget bantu
/// ---------------------------------------------------------------

/// Kolom kata sandi dengan tombol lihat/sembunyikan.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    required this.validator,
    this.autofillHints,
    this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?) validator;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _hidden,
      autofillHints: widget.autofillHints,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onSubmitted,
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: const Icon(Icons.lock_outline),
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          tooltip: _hidden ? 'Lihat kata sandi' : 'Sembunyikan kata sandi',
          icon: Icon(
            _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
      validator: widget.validator,
    );
  }
}

/// Satu baris syarat kata sandi: tercentang jika terpenuhi.
class RuleItem extends StatelessWidget {
  const RuleItem({super.key, required this.label, required this.ok});

  final String label;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final color = ok ? Colors.green : Theme.of(context).hintColor;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          ok ? Icons.check_circle : Icons.circle_outlined,
          size: 16,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 12.5, color: color)),
      ],
    );
  }
}

/// Ringkasan semua kesalahan di atas form.
class ErrorSummary extends StatelessWidget {
  const ErrorSummary({super.key, required this.errors});

  final List<String> errors;

  @override
  Widget build(BuildContext context) {
    if (errors.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.errorContainer,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: cs.error, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ada ${errors.length} kesalahan yang perlu diperbaiki:',
            style: TextStyle(
              color: cs.onErrorContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          for (final e in errors)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text('• $e', style: TextStyle(color: cs.onErrorContainer)),
            ),
        ],
      ),
    );
  }
}

/// ---------------------------------------------------------------
/// Halaman To-Do: checkbox untuk menandai tugas selesai
/// ---------------------------------------------------------------
class Todo {
  Todo(this.title, {this.done = false});

  final String title;
  bool done;
}

class TodoPage extends StatefulWidget {
  const TodoPage({super.key, required this.user});

  final String user;

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final _formKey = GlobalKey<FormState>();
  final _input = TextEditingController();
  final List<Todo> _todos = [
    Todo('Coba centang tugas ini'),
    Todo('Tambahkan tugas baru di atas'),
  ];

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  // Validasi input tugas baru
  String? _validateTitle(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Judul tugas wajib diisi.';
    if (t.length < 3) return 'Judul tugas minimal 3 karakter.';
    if (t.length > 60) return 'Judul tugas maksimal 60 karakter.';
    final exists = _todos.any((e) => e.title.toLowerCase() == t.toLowerCase());
    if (exists) return 'Tugas ini sudah ada di daftar.';
    return null;
  }

  void _add() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _todos.insert(0, Todo(_input.text.trim())));
    _input.clear();
    _formKey.currentState!.reset();
  }

  void _toggle(Todo t, bool? value) => setState(() => t.done = value ?? false);

  void _remove(Todo t) {
    final index = _todos.indexOf(t);
    setState(() => _todos.remove(t));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Tugas "${t.title}" dihapus.'),
          action: SnackBarAction(
            label: 'Batalkan',
            onPressed: () => setState(() => _todos.insert(index, t)),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final doneCount = _todos.where((t) => t.done).length;
    final progress = _todos.isEmpty ? 0.0 : doneCount / _todos.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar tugas'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const AuthPage()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Form(
                    key: _formKey,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _input,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _add(),
                            decoration: const InputDecoration(
                              labelText: 'Tugas baru',
                              hintText: 'Contoh: Belajar Flutter',
                              border: OutlineInputBorder(),
                            ),
                            validator: _validateTitle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: FilledButton(
                            onPressed: _add,
                            child: const Text('Tambah'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, ${widget.user}. $doneCount dari ${_todos.length} tugas selesai.',
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(value: progress),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _todos.isEmpty
                      ? const Center(
                          child: Text(
                            'Belum ada tugas. Tambahkan satu di atas.',
                          ),
                        )
                      : ListView.builder(
                          itemCount: _todos.length,
                          itemBuilder: (context, i) {
                            final t = _todos[i];
                            return CheckboxListTile(
                              key: ValueKey(t.title),
                              value: t.done,
                              onChanged: (v) => _toggle(t, v),
                              controlAffinity: ListTileControlAffinity.leading,
                              title: Text(
                                t.title,
                                style: TextStyle(
                                  decoration: t.done
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: t.done ? cs.outline : null,
                                ),
                              ),
                              secondary: IconButton(
                                tooltip: 'Hapus tugas',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _remove(t),
                              ),
                            );
                          },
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
