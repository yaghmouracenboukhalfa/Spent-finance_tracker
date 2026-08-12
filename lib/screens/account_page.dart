import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/account.dart';
import '../models/avatars.dart';
import 'home_screen.dart';

class AccountPage extends StatefulWidget {
  final AppData appData;

  const AccountPage({super.key, required this.appData});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final StorageService _storage = StorageService();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _accountTypeController = TextEditingController();

  Account? get _account => widget.appData.accounts.accountsList.isNotEmpty
      ? widget.appData.accounts.accountsList[0]
      : null;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.appData.user.name;
    _accountTypeController.text = _account?.accountType ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _accountTypeController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    final newName = _nameController.text.trim();
    final newType = _accountTypeController.text.trim();

    if (newName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name cannot be empty.')),
      );
      return;
    }

    widget.appData.user.changeName(newName);

    if (_account != null && newType.isNotEmpty) {
      _account!.changeAccountType(newType);
    }

    await _storage.save(widget.appData);
    setState(() {});

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated.')),
    );
  }

  Future<void> _selectAvatar(int index) async {
    widget.appData.user.changeAvatar(index);
    await _storage.save(widget.appData);
    setState(() {});
  }

  void _pickAvatar() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCDDE2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Choose an avatar',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF171A21),
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: List.generate(avatarOptions.length, (index) {
                  final selected = index == widget.appData.user.avatarIndex;
                  return GestureDetector(
                    onTap: () async {
                      await _selectAvatar(index);
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF2864E8)
                            : const Color(0xFFE8ECF3),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        avatarOptions[index],
                        size: 30,
                        color: selected ? Colors.white : const Color(0xFF667085),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to log in again to access your account.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    widget.appData.user.deleteAccount();
    await _storage.save(widget.appData);

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background2.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // Collapsible / floating AppBar. Because it lives inside the
              // same CustomScrollView as the content, it truly disappears
              // (no leftover space, no invisible bar blocking taps/view)
              // when it's hidden, and slides back in as soon as you scroll up.
              SliverAppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                surfaceTintColor: Colors.transparent,
                iconTheme: const IconThemeData(color: Colors.white),
                floating: true,
                snap: true,
                titleSpacing: 0,
                title: const Text(
                  'Account',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 60),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      const SizedBox(height: 20),

                      // AVATAR + NAME HEADER
                      Center(
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: _pickAvatar,
                              child: Stack(
                                children: [
                                  Container(
                                    width: 100,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                      border: Border.all(color: Colors.white, width: 5),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.blue.withValues(alpha: 0.15),
                                          blurRadius: 18,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: CircleAvatar(
                                      backgroundColor: const Color(0xFFE8ECF3),
                                      child: Icon(
                                        avatarIconFor(widget.appData.user.avatarIndex),
                                        size: 50,
                                        color: const Color(0xFF667085),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF2864E8),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.edit, size: 16, color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              widget.appData.user.name,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _account?.accountType ?? 'No account',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color.fromARGB(200, 255, 255, 255),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // EDIT INFO CARD
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withValues(alpha: 0.06),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Profile Information',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF101828),
                              ),
                            ),
                            const SizedBox(height: 18),

                            _fieldLabel('Name'),
                            const SizedBox(height: 6),
                            _textField(
                              controller: _nameController,
                              icon: Icons.person_outline,
                              hint: 'Your name',
                            ),

                            const SizedBox(height: 16),

                            _fieldLabel('Account Type'),
                            const SizedBox(height: 6),
                            _textField(
                              controller: _accountTypeController,
                              icon: Icons.account_balance_wallet_outlined,
                              hint: 'e.g. Checking, Savings',
                            ),

                            const SizedBox(height: 16),

                            _fieldLabel('Account ID'),
                            const SizedBox(height: 6),
                            _readOnlyBox(_account?.id ?? '—', icon: Icons.badge_outlined),

                            const SizedBox(height: 22),

                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: _saveChanges,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2875EA),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: const Text(
                                  'Save Changes',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ABOUT APP CARD
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withValues(alpha: 0.06),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'About',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF101828),
                              ),
                            ),
                            const SizedBox(height: 14),
                            _infoRow(Icons.info_outline, 'App name', 'Spent+'),
                            const SizedBox(height: 12),
                            _infoRow(Icons.numbers_outlined, 'Version', '1.0.0'),
                            const SizedBox(height: 12),
                            _infoRow(Icons.storage_outlined, 'Storage', 'Local (on-device JSON)'),
                            const SizedBox(height: 12),
                            _infoRow(Icons.favorite_outline, 'Made with', 'Flutter & Dart'),
                            const SizedBox(height: 12),
                            _infoRow(Icons.code, 'Made By', 'Yaghmouracen BOUKHALFA'),
 
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // LOGOUT BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton(
                          onPressed: _confirmLogout,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFEF233C),
                            side: const BorderSide(color: Color(0xFFEF233C)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.logout, size: 18),
                              SizedBox(width: 8),
                              Text('Log Out', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: Color(0xFF464B54),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFFB0B4BC), fontWeight: FontWeight.w500),
        prefixIcon: Icon(icon, size: 20, color: const Color(0xFF8B9099)),
        filled: true,
        fillColor: const Color(0xFFF7F8FA),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE8EAEF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF2864E8), width: 1.4),
        ),
      ),
    );
  }

  Widget _readOnlyBox(String value, {required IconData icon}) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F1F4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF8B9099)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6F7580),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: const Color(0xFF2864E8).withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 17, color: const Color(0xFF2864E8)),
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Color(0xFF858B98), fontWeight: FontWeight.w500),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF171A21)),
        ),
      ],
    );
  }
}