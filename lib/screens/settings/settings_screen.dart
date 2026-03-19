import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Consumer<AppProvider>(builder: (context, provider, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            // Profile card
            GradientCard(
              colors: AppColors.gradientPrimary,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    child: Text(provider.userName.isNotEmpty ? provider.userName[0].toUpperCase() : 'U',
                        style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(provider.userName, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                      Text('Monthly income: ${fmtCurrency(provider.monthlyIncome)}',
                          style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    ]),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_rounded, color: Colors.white70),
                    onPressed: () => _editProfile(context, provider),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            _Section(title: 'Preferences', children: [
              _SettingsTile(
                icon: Icons.dark_mode_rounded,
                iconColor: AppColors.primary,
                title: 'Dark Mode',
                trailing: Switch(
                  value: provider.themeMode == ThemeMode.dark,
                  onChanged: (_) => provider.toggleTheme(),
                  activeColor: AppColors.primary,
                ),
              ),
              _SettingsTile(
                icon: Icons.notifications_rounded,
                iconColor: AppColors.warning,
                title: 'Daily Reminders',
                subtitle: 'Get notified to log expenses',
                trailing: Switch(value: true, onChanged: (_) {}, activeColor: AppColors.primary),
              ),
              _SettingsTile(
                icon: Icons.warning_rounded,
                iconColor: AppColors.error,
                title: 'Budget Alerts',
                subtitle: 'Alert when budget reaches 80%',
                trailing: Switch(value: true, onChanged: (_) {}, activeColor: AppColors.primary),
              ),
            ]),
            const SizedBox(height: 20),

            _Section(title: 'Data', children: [
              _SettingsTile(
                icon: Icons.file_download_rounded,
                iconColor: AppColors.info,
                title: 'Export Data',
                subtitle: 'Download as CSV',
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Export feature coming soon'))),
              ),
              _SettingsTile(
                icon: Icons.backup_rounded,
                iconColor: AppColors.success,
                title: 'Cloud Backup',
                subtitle: 'Auto-sync your data',
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.delete_sweep_rounded,
                iconColor: AppColors.error,
                title: 'Clear All Data',
                subtitle: 'This cannot be undone',
                onTap: () => _confirmClear(context),
              ),
            ]),
            const SizedBox(height: 20),

            _Section(title: 'About', children: [
              _SettingsTile(icon: Icons.info_outline_rounded, iconColor: AppColors.primary, title: 'Version', trailing: const Text('1.0.0', style: TextStyle(color: AppColors.primary))),
              _SettingsTile(icon: Icons.privacy_tip_outlined, iconColor: AppColors.info, title: 'Privacy Policy', onTap: () {}),
              _SettingsTile(icon: Icons.description_outlined, iconColor: AppColors.info, title: 'Terms of Service', onTap: () {}),
              _SettingsTile(icon: Icons.star_outline_rounded, iconColor: AppColors.warning, title: 'Rate FinWise', onTap: () {}),
            ]),

            const SizedBox(height: 24),
            Center(
              child: Text('Made with ❤️ by FinWise', style: Theme.of(context).textTheme.bodySmall),
            ),
          ],
        );
      }),
    );
  }

  void _editProfile(BuildContext context, AppProvider provider) {
    final nameCtrl   = TextEditingController(text: provider.userName);
    final incomeCtrl = TextEditingController(text: provider.monthlyIncome.toStringAsFixed(0));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 24),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 20),
                Text('Edit Profile', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 24),
                TextField(controller: nameCtrl, decoration: const InputDecoration(hintText: 'Your name', prefixIcon: Icon(Icons.person_rounded))),
                const SizedBox(height: 16),
                TextField(
                  controller: incomeCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))],
                  decoration: const InputDecoration(hintText: 'Monthly income (\$)', prefixIcon: Icon(Icons.account_balance_wallet_rounded)),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      final name   = nameCtrl.text.trim();
                      final income = double.tryParse(incomeCtrl.text) ?? provider.monthlyIncome;
                      if (name.isNotEmpty) provider.updateUserName(name);
                      provider.updateMonthlyIncome(income);
                      Navigator.pop(context);
                    },
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear All Data?'),
        content: const Text('This will permanently delete all your expenses, budgets, and goals. This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () { Navigator.pop(context); },
            child: const Text('Clear', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppColors.primary, letterSpacing: 0.5)),
        ),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.lightCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({required this.icon, required this.iconColor, required this.title, this.subtitle, this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: iconColor, size: 18),
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleSmall),
      subtitle: subtitle != null ? Text(subtitle!, style: Theme.of(context).textTheme.bodySmall) : null,
      trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right_rounded, size: 18) : null),
    );
  }
}
