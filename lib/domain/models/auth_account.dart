class AuthAccount {
  const AuthAccount({
    required this.id,
    required this.issuer,
    required this.label,
    required this.secret,
    this.digits = 6,
    this.period = 30,
    this.algorithm = 'SHA1',
  });
  final String id, issuer, label, secret, algorithm;
  final int digits, period;
  Map<String, Object> toJson() => {
    'id': id,
    'issuer': issuer,
    'label': label,
    'secret': secret,
    'digits': digits,
    'period': period,
    'algorithm': algorithm,
  };
  factory AuthAccount.fromJson(Map<String, dynamic> json) => AuthAccount(
    id: json['id'] as String,
    issuer: json['issuer'] as String,
    label: json['label'] as String,
    secret: json['secret'] as String,
    digits: json['digits'] as int? ?? 6,
    period: json['period'] as int? ?? 30,
    algorithm: json['algorithm'] as String? ?? 'SHA1',
  );
}
