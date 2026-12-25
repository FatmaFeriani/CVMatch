import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api.dart';
import 'models.dart';
import 'providers.dart';

const _pdf = XTypeGroup(
  label: 'PDF',
  extensions: ['pdf'],
  mimeTypes: ['application/pdf'],
  uniformTypeIdentifiers: ['com.adobe.pdf'],
);

/// Lets the user pick a PDF, sends it to the server and refreshes the CV list.
/// Returns null if the user cancels. Throws [ApiException] on failure.
Future<CvFile?> pickAndUploadCv(
  WidgetRef ref, {
  void Function()? onPicked,
}) async {
  final file = await openFile(acceptedTypeGroups: const [_pdf]);
  if (file == null) return null;
  onPicked?.call();
  final bytes = await file.readAsBytes();
  final cv = await ref.read(apiProvider).uploadCv(file.name, bytes);
  ref.invalidate(cvListProvider);
  return cv;
}
