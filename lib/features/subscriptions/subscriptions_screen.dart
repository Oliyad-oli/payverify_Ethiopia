import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import '../../app/theme/app_colors.dart';
import '../../core/formatters/app_formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../data/mock/mock_dashboard_data.dart';

class SubscriptionsScreen extends StatefulWidget {
  const SubscriptionsScreen({super.key});
  @override
  State<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends State<SubscriptionsScreen> {
  String _active = MockDashboardData.business.activePlan;
  final Map<String, bool> _check = {
    'Verify a real payment': true,
    'Claim a payment as cashier': true,
    'Add a manual cash sale': false,
    'Complete daily reconciliation': false,
    'Invite a staff member': false,
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final plans = const [
      ('starter','Starter',2500,'For single-counter businesses',['1 branch','1 cashier account','Verified payments list','Manual cashbook']),
      ('business','Business',5000,'For growing pharmacies/shops',['Up to 3 branches','Managers + cashiers','Reconciliation & reports','Receipt sharing']),
      ('enterprise','Enterprise',9000,'For multi-branch operations',['Unlimited branches','Advanced controls','Priority support','Custom onboarding']),
    ];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('Pricing & Subscription', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: isDark ? Colors.white : AppColors.navy)),
      const SizedBox(height: 4),
      Text('Simple ETB monthly plans. Active plan: $_active (${MockDashboardData.business.trialDaysRemaining} days trial left).', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      const SizedBox(height: 14),
      ...plans.map((p)=>Padding(padding: const EdgeInsets.only(bottom:12), child: AppCard(padding: const EdgeInsets.all(16), borderColor: _active==p.$1 ? AppColors.primary : null, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Row(children:[Expanded(child: Text(p.$2, style: TextStyle(fontSize:18,fontWeight: FontWeight.w800,color:isDark?Colors.white:AppColors.navy))), if(_active==p.$1) Container(padding: const EdgeInsets.symmetric(horizontal:10,vertical:6), decoration: BoxDecoration(color: AppColors.primaryLight,borderRadius: BorderRadius.circular(999)), child: const Text('Active', style: TextStyle(fontSize:11,fontWeight: FontWeight.w700,color: AppColors.primaryDark)))]),
        const SizedBox(height:4),
        Text('${AppFormatters.etb(p.$3.toDouble())}/month', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.primaryDark)),
        const SizedBox(height:4),
        Text(p.$4, style: const TextStyle(fontSize:12,color: AppColors.textSecondary)),
        const SizedBox(height:10),
        ...p.$5.map((f)=>Padding(padding: const EdgeInsets.only(bottom:6), child: Row(children:[const Icon(Icons.check_circle, size:16,color: AppColors.primary), const SizedBox(width:8), Expanded(child: Text(f, style: const TextStyle(fontSize:12,color: AppColors.textSecondary)))]))),
        const SizedBox(height:8),
        SizedBox(width: double.infinity, child: _active==p.$1 ? OutlinedButton(onPressed:null, child: const Text('Current plan')) : ElevatedButton(onPressed: ()=>setState(()=>_active=p.$1), child: Text('Choose ${p.$2}'))),
      ])))),
      const SizedBox(height: 8),
      AppCard(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Text('Illustrative ROI', style: TextStyle(fontSize:16,fontWeight: FontWeight.w800,color:isDark?Colors.white:AppColors.navy)),
        const SizedBox(height: 10),
        SizedBox(height: 200, child: BarChart(BarChartData(maxY: 100000, borderData: FlBorderData(show:false), gridData: const FlGridData(show:true, drawVerticalLine:false), titlesData: FlTitlesData(topTitles: const AxisTitles(sideTitles: SideTitles(showTitles:false)), rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles:false)), leftTitles: AxisTitles(sideTitles: SideTitles(showTitles:true,reservedSize:40, getTitlesWidget:(v,_)=>Text('${(v/1000).toStringAsFixed(0)}k', style: const TextStyle(fontSize:10,color:AppColors.textSecondary)))), bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles:true, getTitlesWidget:(v,_){ const labels=['Starter','Business','Enterprise']; final i=v.toInt(); if(i<0||i>=labels.length) return const SizedBox.shrink(); return Padding(padding: const EdgeInsets.only(top:6), child: Text(labels[i], style: const TextStyle(fontSize:10,color:AppColors.textSecondary))); }))), barGroups: [
          BarChartGroupData(x:0, barRods:[BarChartRodData(toY:2500,color:AppColors.primary.withValues(alpha:0.35),width:14,borderRadius: const BorderRadius.vertical(top:Radius.circular(4))), BarChartRodData(toY:25000,color:AppColors.primary,width:14,borderRadius: const BorderRadius.vertical(top:Radius.circular(4)))]),
          BarChartGroupData(x:1, barRods:[BarChartRodData(toY:5000,color:AppColors.primary.withValues(alpha:0.35),width:14,borderRadius: const BorderRadius.vertical(top:Radius.circular(4))), BarChartRodData(toY:60000,color:AppColors.primary,width:14,borderRadius: const BorderRadius.vertical(top:Radius.circular(4)))]),
          BarChartGroupData(x:2, barRods:[BarChartRodData(toY:9000,color:AppColors.primary.withValues(alpha:0.35),width:14,borderRadius: const BorderRadius.vertical(top:Radius.circular(4))), BarChartRodData(toY:90000,color:AppColors.primary,width:14,borderRadius: const BorderRadius.vertical(top:Radius.circular(4)))]),
        ]))),
        const SizedBox(height:8),
        const Text('Light = plan price, dark = illustrative monthly protected value (demo).', style: TextStyle(fontSize:11,color:AppColors.textSecondary)),
      ])),
      const SizedBox(height: 14),
      AppCard(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Text('Trial checklist', style: TextStyle(fontSize:16,fontWeight: FontWeight.w800,color:isDark?Colors.white:AppColors.navy)),
        const SizedBox(height: 8),
        ..._check.keys.map((k)=>CheckboxListTile(contentPadding: EdgeInsets.zero, value:_check[k], onChanged:(v)=>setState(()=>_check[k]=v??false), title: Text(k, style: const TextStyle(fontSize:13)), controlAffinity: ListTileControlAffinity.leading, activeColor: AppColors.primary)),
      ])),
    ]);
  }
}
