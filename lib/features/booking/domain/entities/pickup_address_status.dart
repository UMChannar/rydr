/// Where the address lookup for a GPS pickup stands. Idle while the pickup is
/// chosen by hand or missing.
enum PickupAddressStatus { idle, resolving, resolved, failed }
