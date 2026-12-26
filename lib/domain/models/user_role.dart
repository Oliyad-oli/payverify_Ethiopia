enum UserRole {
  owner,
  manager,
  cashier;

  String get label => switch (this) {
    UserRole.owner => 'Owner',
    UserRole.manager => 'Manager',
    UserRole.cashier => 'Cashier',
  };
}
