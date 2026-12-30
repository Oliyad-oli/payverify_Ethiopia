import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/app_card.dart';
import '../../domain/models/subscription_plan.dart';
import '../../shared/providers/subscription_provider.dart';

class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});
  @override
  ConsumerState<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  bool _yearly = false;

  @override
  Widget build(BuildContext context) {
    final sub = ref.watch(subscriptionProvider);
    final active = SubscriptionPlans.byId(sub.activePlan);
    return Container(
      color: const Color(0xFFF4F7F6),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Subscription Plans', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Color(0xFF111827), letterSpacing: -0.3)),
          const SizedBox(height: 4),
          const Text('Simple flat monthly plans in Ethiopian birr. No setup fee, no percentage on sales.', style: TextStyle(fontSize: 13, color: Color(0xFF4B5563), height: 1.5)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFFE6F5EF), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFBFE6D6))),
            child: Row(children: [
              const Icon(Icons.verified_rounded, color: Color(0xFF0E7C54), size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(sub.isTrial ? '${active.name} plan · ${sub.trialDaysRemaining} days left in free trial' : '${active.name} plan active', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF0E7C54)))),
            ]),
          ),
          const SizedBox(height: 14),
          Center(
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999), border: Border.all(color: const Color(0xFFE5ECE9))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                _toggle('Monthly', !_yearly, () => setState(() => _yearly = false)),
                _toggle('Yearly', _yearly, () => setState(() => _yearly = true)),
              ]),
            ),
          ),
          if (_yearly) ...[
            const SizedBox(height: 10),
            const Text('Annual billing is available by contacting PayVerify sales. Monthly prices shown below are from the official proposal.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Color(0xFF4B5563))),
          ],
          const SizedBox(height: 16),
          for (final plan in SubscriptionPlans.all) ...[
            _PlanCard(plan: plan, active: sub.activePlan == plan.id, yearly: _yearly, onSelect: () => _openPayment(plan)),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
          AppCard(padding: const EdgeInsets.all(16), borderColor: const Color(0xFFE5ECE9), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Included on every plan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF111827))),
            SizedBox(height: 10),
            _Bullet('14-day free trial and 0 ETB setup fee'),
            _Bullet('Live 1 ETB test transfer at setup'),
            _Bullet('Real-time Telegram alerts and daily summaries'),
            _Bullet('Owner’s balance hidden from cashiers'),
            _Bullet('Manual cash entry and end-of-day reconciliation'),
          ])),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _toggle(String label, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(color: active ? const Color(0xFF0E7C54) : Colors.transparent, borderRadius: BorderRadius.circular(999)),
        child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: active ? Colors.white : const Color(0xFF4B5563))),
      ),
    );
  }

  Future<void> _openPayment(PlanDefinition plan) async {
    final method = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Upgrade to ${plan.name}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF111827))),
          const SizedBox(height: 6),
          Text('${plan.monthlyPriceLabel}/month · ${plan.bestFor}', style: const TextStyle(fontSize: 13, color: Color(0xFF4B5563))),
          const SizedBox(height: 16),
          const Text('Choose payment method (Ethiopia)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF111827))),
          const SizedBox(height: 10),
          _PayMethod(icon: Icons.phone_android_rounded, color: const Color(0xFF1D74F5), label: 'Telebirr', value: 'Telebirr'),
          _PayMethod(icon: Icons.account_balance_wallet_outlined, color: const Color(0xFF8E1C4A), label: 'CBE Birr', value: 'CBE Birr'),
          _PayMethod(icon: Icons.account_balance_outlined, color: const Color(0xFF2563EB), label: 'Bank Transfer', value: 'Bank Transfer'),
          const SizedBox(height: 8),
          const Text('Demo flow: selecting a method will confirm the plan locally. Real payment integration comes in backend phase.', style: TextStyle(fontSize: 11, color: Color(0xFF667085), height: 1.5)),
        ]),
      )),
    );
    if (method == null || !mounted) return;
    ref.read(subscriptionProvider.notifier).selectPlan(plan.id);
    if (!mounted) return;
    showDialog<void>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Subscription updated'),
      content: Text('${plan.name} plan selected.\n\nPayment method: $method\nAmount: ${plan.monthlyPriceLabel}/month\n\nIn production this will initiate $method payment and activate after confirmation.'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
    ));
  }
}

class _PayMethod extends StatelessWidget {
  const _PayMethod({required this.icon, required this.color, required this.label, required this.value});
  final IconData icon; final Color color; final String label; final String value;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => Navigator.pop(context, value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5ECE9)), color: Colors.white),
          child: Row(children: [Container(width: 38, height: 38, decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: 20)), const SizedBox(width: 12), Expanded(child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF111827)))), const Icon(Icons.chevron_right_rounded, color: Color(0xFF667085))]),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan, required this.active, required this.yearly, required this.onSelect});
  final PlanDefinition plan; final bool active; final bool yearly; final VoidCallback onSelect;
  @override
  Widget build(BuildContext context) {
    final highlight = plan.recommended;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: highlight ? const Color(0xFF0E7C54) : const Color(0xFFE5ECE9), width: highlight ? 2 : 1), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (highlight) Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: const Color(0xFF0E7C54), borderRadius: BorderRadius.circular(999)), child: const Text('Recommended', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700))),
            Text(plan.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF111827))),
            const SizedBox(height: 2),
            Text(plan.bestFor, style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563))),
          ])),
          if (active) Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFE6F5EF), borderRadius: BorderRadius.circular(999)), child: const Text('Active', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF0E7C54)))),
        ]),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(plan.monthlyPriceLabel, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF111827))),
          const SizedBox(width: 4),
          const Padding(padding: EdgeInsets.only(bottom: 4), child: Text('/month', style: TextStyle(fontSize: 13, color: Color(0xFF4B5563)))),
        ]),
        if (plan.priceNote != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(plan.priceNote!, style: const TextStyle(fontSize: 11, color: Color(0xFF667085)))),
        const SizedBox(height: 14),
        ...plan.features.map((f) => _Bullet(f)),
        const SizedBox(height: 14),
        SizedBox(width: double.infinity, height: 48, child: active
          ? OutlinedButton(onPressed: null, style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: const Text('Current plan'))
          : ElevatedButton(onPressed: onSelect, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0E7C54), foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: Text(plan.id == PlanId.enterprise ? 'Contact / Choose Enterprise' : 'Choose ${plan.name}'))),
      ]),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Padding(padding: EdgeInsets.only(top: 1), child: Icon(Icons.check_circle_rounded, size: 16, color: Color(0xFF0E7C54))), const SizedBox(width: 10), Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563), height: 1.45)))]));
  }
}
