import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/admin_user.dart';
import '../../data/auth_api.dart';
import '../../services/auth_controller.dart';

class FindUserPage extends StatefulWidget {
  const FindUserPage({super.key});

  @override
  State<FindUserPage> createState() => _FindUserPageState();
}

class _FindUserPageState extends State<FindUserPage> {
  final AuthApi _api = AuthApi();
  final AuthController _auth = AuthController();

  List<AdminUser> _users = [];
  int _selectedIndex = -1;
  bool _loading = false;
  bool _searching = false;

  Future<void> _findUsers(String? keyword) async {
    if (keyword == null || keyword.trim().length <= 3) {
      setState(() {
        _users = [];
        _selectedIndex = -1;
      });
      return;
    }
    setState(() => _searching = true);
    final users = await _api.searchProviders(keyword.trim());
    if (!mounted) return;
    setState(() {
      _users = users;
      _selectedIndex = -1;
      _searching = false;
    });
  }

  Future<void> _loginSelected() async {
    if (_selectedIndex < 0 || _loading) return;
    final user = _users[_selectedIndex];
    setState(() => _loading = true);
    final outcome = await _auth.loginAsProviderUid(user.uidFirebase);
    if (!mounted) return;
    setState(() => _loading = false);

    if (outcome == AuthOutcome.success) {
      _auth.goToShell(context);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.red,
        content: Text('No se pudo iniciar sesión como ese técnico.'),
      ),
    );
  }

  Future<void> _signOutAdmin() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.primary),
            onPressed: _signOutAdmin,
          ),
        ],
      ),
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Técnicos',
                  style: TextStyle(
                    fontFamily: 'DMSans',
                    fontWeight: FontWeight.w700,
                    fontSize: 22,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  onChanged: _findUsers,
                  decoration: InputDecoration(
                    hintText: 'Buscar por nombre o teléfono',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    suffixIcon: _searching
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : const Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.separated(
                    itemCount: _users.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final user = _users[index];
                      final selected = index == _selectedIndex;
                      return Material(
                        color: selected
                            ? AppColors.helpCard
                            : const Color(0xFFF7F7F7),
                        borderRadius: BorderRadius.circular(10),
                        child: ListTile(
                          leading: Radio<int>(
                            value: index,
                            groupValue: _selectedIndex,
                            activeColor: AppColors.primary,
                            onChanged: (value) {
                              setState(() => _selectedIndex = value ?? -1);
                            },
                          ),
                          title: Text(
                            user.nombreUsuario,
                            style: TextStyle(
                              fontFamily: 'DMSans',
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.textDark,
                            ),
                          ),
                          subtitle: Text(
                            '${user.idUsuario}'
                            '${user.numeroTelefonico.isNotEmpty ? ' · ${user.numeroTelefonico}' : ''}',
                            style: TextStyle(
                              fontFamily: 'DMSans',
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                            ),
                          ),
                          selected: selected,
                          onTap: () => setState(() => _selectedIndex = index),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed:
                        _selectedIndex >= 0 && !_loading ? _loginSelected : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      disabledBackgroundColor: AppColors.segmentTrack,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : const Text(
                            'Login',
                            style: TextStyle(
                              fontFamily: 'DMSans',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
