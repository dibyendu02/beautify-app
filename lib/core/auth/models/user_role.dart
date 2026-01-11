enum UserRole {
  customer('customer'),
  merchant('merchant');

  const UserRole(this.value);

  final String value;

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => UserRole.customer,
    );
  }

  bool get isCustomer => this == UserRole.customer;
  bool get isMerchant => this == UserRole.merchant;
}