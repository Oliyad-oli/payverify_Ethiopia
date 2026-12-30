import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../core/formatters/app_formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/branch.dart';
import '../../domain/models/staff_member.dart';
import '../../domain/models/user_role.dart';
import '../../shared/providers/management_provider.dart';
import '../../shared/providers/payments_provider.dart';
import '../../shared/providers/subscription_provider.dart';

class ManagementScreen extends ConsumerStatefulWidget {
  const ManagementScreen({super.key, required this.user});
  final AppUser user;
  @override
  ConsumerState<ManagementScreen> createState() => _ManagementScreenState();
}

class _ManagementScreenState extends ConsumerState<ManagementScreen> {
  String _seg = 'Branches';
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('Staff & Branches', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: isDark ? Colors.white : AppColors.navy)),
      const SizedBox(height: 4),
      const Text('Manage business locations and team access (mock/local).', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      const SizedBox(height: 12),
      Row(children: [for (final s in const ['Branches','Staff']) Padding(padding: const EdgeInsets.only(right:8), child: ChoiceChip(label: Text(s), selected: _seg==s, onSelected: (_)=>setState(()=>_seg=s), selectedColor: AppColors.primary, labelStyle: TextStyle(color: _seg==s?Colors.white:AppColors.textSecondary, fontWeight: FontWeight.w600)))]),
      const SizedBox(height: 14),
      if (_seg == 'Branches') _BranchesPanel(user: widget.user) else _StaffPanel(user: widget.user),
    ]);
  }
}

class _BranchesPanel extends ConsumerWidget {
  const _BranchesPanel({required this.user}); final AppUser user;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final branches = ref.watch(branchesProvider);
    final payments = ref.watch(paymentsProvider);
    final staff = ref.watch(staffProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Align(alignment: Alignment.centerRight, child: ElevatedButton.icon(onPressed: () {
        final sub = ref.read(subscriptionProvider.notifier);
        final msg = sub.branchLimitMessage(branches.length);
        if (msg != null) { showDialog<void>(context: context, builder: (ctx)=>AlertDialog(title: const Text('Plan limit reached'), content: Text(msg), actions:[TextButton(onPressed: ()=>Navigator.pop(ctx), child: const Text('OK'))])); return; }
        _openBranchForm(context, ref);
      }, icon: const Icon(Icons.add), label: const Text('Add branch'))),
      const SizedBox(height: 10),
      ...branches.map((b) {
        final total = payments.where((p)=>p.branchId==b.id).fold<double>(0,(s,p)=>s+p.amount);
        final staffCount = staff.where((s)=>s.branchId==b.id).length;
        return Padding(padding: const EdgeInsets.only(bottom:10), child: AppCard(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children:[Expanded(child: Text(b.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: isDark?Colors.white:AppColors.navy))), _statusPill(b.status)]),
          const SizedBox(height: 4),
          Text('${b.city} · ${b.location}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Text('Manager: ${b.managerName} · ${b.receivingPhone}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Text('Staff: $staffCount · Target: ${AppFormatters.etb(b.dailySalesTarget)} · Sales: ${AppFormatters.etb(total)}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          Align(alignment: Alignment.centerLeft, child: OutlinedButton.icon(onPressed: ()=>_openBranchForm(context, ref, existing: b), icon: const Icon(Icons.edit_outlined, size:18), label: const Text('Edit'))),
        ])));
      }),
    ]);
  }

  void _openBranchForm(BuildContext context, WidgetRef ref, {Branch? existing}) {
    final name = TextEditingController(text: existing?.name ?? '');
    final city = TextEditingController(text: existing?.city ?? 'Harar');
    final location = TextEditingController(text: existing?.location ?? '');
    final manager = TextEditingController(text: existing?.managerName ?? '');
    final phone = TextEditingController(text: existing?.receivingPhone ?? '+251 9');
    final target = TextEditingController(text: (existing?.dailySalesTarget ?? 10000).toStringAsFixed(0));
    final counters = TextEditingController(text: (existing?.countersCount ?? 1).toString());
    String status = existing?.status ?? 'active';
    final key = GlobalKey<FormState>();
    showModalBottomSheet<void>(context: context, isScrollControlled: true, showDragHandle: true, builder: (ctx)=>StatefulBuilder(builder:(ctx,setM)=>Padding(padding: EdgeInsets.fromLTRB(20,0,20,20+MediaQuery.of(ctx).viewInsets.bottom), child: Form(key:key, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children:[
      Text(existing==null?'Add branch':'Edit branch', style: const TextStyle(fontSize:20,fontWeight: FontWeight.w800)),
      const SizedBox(height:12),
      TextFormField(controller:name, decoration: const InputDecoration(labelText:'Branch name'), validator:(v)=>(v==null||v.trim().isEmpty)?'Required':null),
      const SizedBox(height:10), TextFormField(controller:city, decoration: const InputDecoration(labelText:'City')),
      const SizedBox(height:10), TextFormField(controller:location, decoration: const InputDecoration(labelText:'Location'), validator:(v)=>(v==null||v.trim().isEmpty)?'Required':null),
      const SizedBox(height:10), TextFormField(controller:manager, decoration: const InputDecoration(labelText:'Manager name'), validator:(v)=>(v==null||v.trim().isEmpty)?'Required':null),
      const SizedBox(height:10), TextFormField(controller:phone, decoration: const InputDecoration(labelText:'Receiving phone'), validator: Validators.phone),
      const SizedBox(height:10), TextFormField(controller:target, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText:'Daily sales target (ETB)')),
      const SizedBox(height:10), TextFormField(controller:counters, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText:'Counters')),
      const SizedBox(height:10), DropdownButtonFormField<String>(initialValue: status, decoration: const InputDecoration(labelText:'Status'), items: const [DropdownMenuItem(value:'active',child:Text('Active')),DropdownMenuItem(value:'inactive',child:Text('Inactive'))], onChanged:(v)=>setM(()=>status=v??'active')),
      const SizedBox(height:16), SizedBox(width:double.infinity,height:50,child: ElevatedButton(onPressed:(){ if(!key.currentState!.validate()) return; ref.read(branchesProvider.notifier).save(Branch(id: existing?.id ?? 'br-${DateTime.now().millisecondsSinceEpoch}', name:name.text.trim(), city:city.text.trim().isEmpty?'Ethiopia':city.text.trim(), location:location.text.trim(), managerId: existing?.managerId ?? 'st-mgr-${DateTime.now().millisecondsSinceEpoch}', managerName: manager.text.trim(), receivingPhone: phone.text.trim(), countersCount: int.tryParse(counters.text.trim()) ?? 1, dailySalesTarget: double.tryParse(target.text.trim()) ?? 10000, status: status)); Navigator.pop(ctx); }, child: const Text('Save branch'))),
    ]))))));
  }
}

class _StaffPanel extends ConsumerWidget {
  const _StaffPanel({required this.user}); final AppUser user;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(staffProvider);
    final branches = ref.watch(branchesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Align(alignment: Alignment.centerRight, child: ElevatedButton.icon(onPressed: () {
        final sub = ref.read(subscriptionProvider.notifier);
        final currentCashiers = staff.where((s)=>s.role == UserRole.cashier).length;
        final msg = sub.cashierLimitMessage(currentCashiers);
        if (msg != null) { showDialog<void>(context: context, builder: (ctx)=>AlertDialog(title: const Text('Plan limit reached'), content: Text(msg), actions:[TextButton(onPressed: ()=>Navigator.pop(ctx), child: const Text('OK'))])); return; }
        _openStaffForm(context, ref, branches);
      }, icon: const Icon(Icons.person_add_alt_1), label: const Text('Add staff'))),
      const SizedBox(height: 10),
      if (staff.isEmpty) const AppCard(padding: EdgeInsets.all(8), child: EmptyState(icon: Icons.group_outlined, title: 'No staff', message: 'Add staff members to manage access.'))
      else ...staff.map((s)=>Padding(padding: const EdgeInsets.only(bottom:10), child: AppCard(padding: const EdgeInsets.all(14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children:[
        CircleAvatar(radius: 20, backgroundColor: AppColors.primaryLight, child: Text(s.fullName.isNotEmpty ? s.fullName[0].toUpperCase() : '?', style: const TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w700))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Text(s.fullName, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: isDark?Colors.white:AppColors.navy)),
          const SizedBox(height: 2),
          Text('${s.role.label} · ${s.branchName}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Text('${s.phone} · ${s.email}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 6), _statusPill(s.status),
        ])),
        Column(children:[IconButton(onPressed: ()=>_openStaffForm(context, ref, branches, existing:s), icon: const Icon(Icons.edit_outlined)), IconButton(onPressed: ()=>ref.read(staffProvider.notifier).toggleStatus(s.id), icon: Icon(s.status=='active'?Icons.pause_circle_outline:Icons.play_circle_outline))]),
      ])))),
    ]);
  }

  void _openStaffForm(BuildContext context, WidgetRef ref, List<Branch> branches, {StaffMember? existing}) {
    final name = TextEditingController(text: existing?.fullName ?? '');
    final phone = TextEditingController(text: existing?.phone ?? '+251 ');
    final email = TextEditingController(text: existing?.email ?? '');
    UserRole role = existing?.role ?? UserRole.cashier;
    String branchId = existing?.branchId ?? (branches.isNotEmpty ? branches.first.id : 'br-harar-main');
    String status = existing?.status ?? 'active';
    final key = GlobalKey<FormState>();
    showModalBottomSheet<void>(context: context, isScrollControlled: true, showDragHandle: true, builder:(ctx)=>StatefulBuilder(builder:(ctx,setM)=>Padding(padding: EdgeInsets.fromLTRB(20,0,20,20+MediaQuery.of(ctx).viewInsets.bottom), child: Form(key:key, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children:[
      Text(existing==null?'Add staff member':'Edit staff member', style: const TextStyle(fontSize:20,fontWeight: FontWeight.w800)),
      const SizedBox(height:12),
      TextFormField(controller:name, decoration: const InputDecoration(labelText:'Full name'), validator:(v)=>(v==null||v.trim().length<2)?'Enter name':null),
      const SizedBox(height:10), TextFormField(controller:phone, decoration: const InputDecoration(labelText:'Phone'), validator: Validators.phone),
      const SizedBox(height:10), TextFormField(controller:email, decoration: const InputDecoration(labelText:'Email'), validator: Validators.email),
      const SizedBox(height:10), DropdownButtonFormField<UserRole>(initialValue: role, decoration: const InputDecoration(labelText:'Role'), items: const [DropdownMenuItem(value: UserRole.manager, child: Text('Manager')), DropdownMenuItem(value: UserRole.cashier, child: Text('Cashier'))], onChanged:(v)=>setM(()=>role=v??UserRole.cashier)),
      const SizedBox(height:10), DropdownButtonFormField<String>(initialValue: branchId, decoration: const InputDecoration(labelText:'Branch'), items: [for (final b in branches) DropdownMenuItem(value:b.id, child: Text(b.name))], onChanged:(v)=>setM(()=>branchId=v??branchId)),
      const SizedBox(height:10), DropdownButtonFormField<String>(initialValue: status, decoration: const InputDecoration(labelText:'Status'), items: const [DropdownMenuItem(value:'active',child:Text('Active')),DropdownMenuItem(value:'inactive',child:Text('Inactive'))], onChanged:(v)=>setM(()=>status=v??'active')),
      const SizedBox(height:16), SizedBox(width:double.infinity,height:50,child: ElevatedButton(onPressed:(){ if(!key.currentState!.validate()) return; final branchName = role==UserRole.owner ? 'All Branches' : (branches.where((b)=>b.id==branchId).map((b)=>b.name).firstOrNull ?? 'Branch'); ref.read(staffProvider.notifier).save(StaffMember(id: existing?.id ?? 'st-${DateTime.now().millisecondsSinceEpoch}', fullName:name.text.trim(), phone:phone.text.trim(), email:email.text.trim(), role:role, branchId: role==UserRole.owner ? 'br-harar-main' : branchId, branchName: branchName, status: status, claimedCount: existing?.claimedCount ?? 0, lastActive: existing?.lastActive)); Navigator.pop(ctx); }, child: const Text('Save staff'))),
    ]))))));
  }
}

Widget _statusPill(String status) {
  final active = status == 'active';
  return Container(padding: const EdgeInsets.symmetric(horizontal:10, vertical:5), decoration: BoxDecoration(color: active? AppColors.primaryLight : AppColors.muted, borderRadius: BorderRadius.circular(999)), child: Text(active?'Active':'Inactive', style: TextStyle(fontSize:11,fontWeight: FontWeight.w700, color: active?AppColors.primaryDark:AppColors.textSecondary)));
}
