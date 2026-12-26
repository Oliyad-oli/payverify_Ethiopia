import 'package:material_ui/material_ui.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';

class SecuritySettingsScreen extends StatefulWidget {
  const SecuritySettingsScreen({super.key});
  @override
  State<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends State<SecuritySettingsScreen> {
  bool _notif = true;
  bool _sound = true;
  bool _biometric = false;

  static const _senders = ['127 (Telebirr)', 'CBEBirr', 'CBE', 'AwashBank', 'DashenBank', 'BOA'];
  static const _commitments = [
    ['Will it read my personal messages?', 'No. PayVerify monitors only approved payment senders. Personal SMS are never read or stored.'],
    ['Can cashiers see my balance?', 'No. Owner bank balance is hidden from cashier views.'],
    ['Can a payment be claimed twice?', 'No. Claims are single-use and recorded with cashier name/time.'],
    ['Who can see what?', 'Access is role-based: Owner, Manager, Cashier.'],
    ['Is business data private?', 'Each business data is isolated (production design). This demo uses local mock data only.'],
    ['Does PayVerify move money?', 'No. It verifies confirmations only; it does not hold or transfer funds.'],
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('Security & Settings', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: isDark ? Colors.white : AppColors.navy)),
      const SizedBox(height: 4),
      const Text('Trust, privacy controls, and app preferences (Phase A local settings).', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      const SizedBox(height: 16),
      AppCard(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Text('App settings', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: isDark?Colors.white:AppColors.navy)),
        SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, value: _notif, onChanged: (v)=>setState(()=>_notif=v), title: const Text('Payment notifications'), subtitle: const Text('Mock local preference')),
        SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, value: _sound, onChanged: (v)=>setState(()=>_sound=v), title: const Text('Sound alerts'), subtitle: const Text('Mock local preference')),
        SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, value: _biometric, onChanged: (v)=>setState(()=>_biometric=v), title: const Text('Biometric lock (planned)'), subtitle: const Text('UI placeholder only in Phase A')),
      ])),
      const SizedBox(height: 14),
      AppCard(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Text('Approved payment senders', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: isDark?Colors.white:AppColors.navy)),
        const SizedBox(height: 8),
        const Text('Only these senders should be treated as payment sources (production rule).', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        const SizedBox(height: 10),
        Wrap(spacing:8, runSpacing:8, children:[for(final s in _senders) Container(padding: const EdgeInsets.symmetric(horizontal:10,vertical:8), decoration: BoxDecoration(color: AppColors.primaryLight,borderRadius: BorderRadius.circular(999)), child: Text(s, style: const TextStyle(fontSize:12,fontWeight: FontWeight.w700,color: AppColors.primaryDark)))]),
      ])),
      const SizedBox(height: 14),
      Text('Trust & privacy commitments', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: isDark?Colors.white:AppColors.navy)),
      const SizedBox(height: 10),
      ..._commitments.map((c)=>Padding(padding: const EdgeInsets.only(bottom:10), child: AppCard(padding: const EdgeInsets.all(14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Container(width:36,height:36,decoration: BoxDecoration(color: AppColors.primaryLight,borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.shield_outlined,color: AppColors.primaryDark,size:18)),
        const SizedBox(width:12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text(c[0], style: TextStyle(fontSize:13,fontWeight: FontWeight.w700,color: isDark?Colors.white:AppColors.navy)), const SizedBox(height:4), Text(c[1], style: const TextStyle(fontSize:12,color: AppColors.textSecondary,height:1.45))])),
      ])))),
    ]);
  }
}
