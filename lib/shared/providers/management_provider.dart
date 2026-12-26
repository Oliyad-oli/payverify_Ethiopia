import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock/mock_dashboard_data.dart';
import '../../domain/models/branch.dart';
import '../../domain/models/staff_member.dart';
import '../../domain/models/user_role.dart';

class BranchesNotifier extends Notifier<List<Branch>> {
  @override
  List<Branch> build() => List<Branch>.from(MockDashboardData.branches);

  void save(Branch branch) {
    final idx = state.indexWhere((b) => b.id == branch.id);
    if (idx == -1) { state = [...state, branch]; return; }
    final next = [...state]; next[idx] = branch; state = next;
  }
}

class StaffNotifier extends Notifier<List<StaffMember>> {
  @override
  List<StaffMember> build() => [
    const StaffMember(id: 'st-owner-1', fullName: 'Oliad Dandena', phone: '+251 911 234 567', email: 'owner@selampharmacy.et', role: UserRole.owner, branchId: 'br-harar-main', branchName: 'All Branches', status: 'active'),
    const StaffMember(id: 'st-mgr-1', fullName: 'Tigist Bekele', phone: '+251 911 452 810', email: 'manager@selampharmacy.et', role: UserRole.manager, branchId: 'br-harar-main', branchName: 'Harar Main Branch', status: 'active', claimedCount: 12),
    const StaffMember(id: 'st-cash-1', fullName: 'Yonas Tadesse', phone: '+251 913 884 120', email: 'cashier@selampharmacy.et', role: UserRole.cashier, branchId: 'br-harar-main', branchName: 'Harar Main Branch', status: 'active', claimedCount: 34),
    const StaffMember(id: 'st-cash-2', fullName: 'Betelhem Alemu', phone: '+251 914 220 991', email: 'betelhem@selampharmacy.et', role: UserRole.cashier, branchId: 'br-harar-main', branchName: 'Harar Main Branch', status: 'active', claimedCount: 21),
    const StaffMember(id: 'st-mgr-2', fullName: 'Samuel Girma', phone: '+251 915 708 324', email: 'samuel@selampharmacy.et', role: UserRole.manager, branchId: 'br-diredawa', branchName: 'Dire Dawa Kezira', status: 'active', claimedCount: 8),
  ];

  void save(StaffMember member) {
    final idx = state.indexWhere((s) => s.id == member.id);
    if (idx == -1) { state = [...state, member]; return; }
    final next = [...state]; next[idx] = member; state = next;
  }

  void toggleStatus(String id) {
    state = [for (final s in state) if (s.id == id) StaffMember(id: s.id, fullName: s.fullName, phone: s.phone, email: s.email, role: s.role, branchId: s.branchId, branchName: s.branchName, status: s.status == 'active' ? 'inactive' : 'active', claimedCount: s.claimedCount, lastActive: s.lastActive) else s];
  }
}

final branchesProvider = NotifierProvider<BranchesNotifier, List<Branch>>(BranchesNotifier.new);
final staffProvider = NotifierProvider<StaffNotifier, List<StaffMember>>(StaffNotifier.new);
