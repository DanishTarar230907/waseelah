/// Enums mirror the Postgres types `request_type`, `urgency`, `request_status` (snake_case in the database).
enum RequestType {
  food,
  clothes,
  ration;

  String get dbValue => name;
  static RequestType fromDb(String? v) => RequestType.values.firstWhere((t) => t.name == v, orElse: () => RequestType.food);
}

enum Urgency {
  low,
  normal,
  high,
  critical;

  String get dbValue => name;
  static Urgency fromDb(String? v) => Urgency.values.firstWhere((u) => u.name == v, orElse: () => Urgency.normal);
}

enum RequestStatus {
  open('open'),
  offered('offered'),
  accepted('accepted'),
  outForDelivery('out_for_delivery'),
  received('received'),
  distributed('distributed'),
  closed('closed'),
  cancelled('cancelled'),
  expired('expired');

  const RequestStatus(this.dbValue);
  final String dbValue;
  static RequestStatus fromDb(String? v) => RequestStatus.values.firstWhere((s) => s.dbValue == v, orElse: () => RequestStatus.open);
}
