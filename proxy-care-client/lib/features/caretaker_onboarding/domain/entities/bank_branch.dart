/// The bank and branch an IFSC belongs to, as the server resolved it. Not
/// PII: an IFSC names a public bank branch.
final class BankBranch {
  /// Creates the branch.
  const BankBranch({required this.ifsc, required this.bankName, required this.branch});

  /// The IFSC, upper case.
  final String ifsc;

  /// The bank's name ("HDFC Bank").
  final String bankName;

  /// The branch name.
  final String branch;
}
