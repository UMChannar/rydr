/// Opens the system share sheet. Returns false only when it could not open.
abstract interface class ShareService {
  Future<bool> shareText(String text);
}
