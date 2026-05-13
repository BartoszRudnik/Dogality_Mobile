import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:dogality/features/deep_link/domain/repository/deep_link_repository.dart';

class DeepLinkRepositoryImpl implements DeepLinkRepository {
  DeepLinkRepositoryImpl({
    required AppLinks appLinks,
  }) : _appLinks = appLinks;

  final AppLinks _appLinks;

  @override
  Stream<Uri> get linkStream => _appLinks.uriLinkStream;

  @override
  Future<Uri?> getInitialLink() => _appLinks.getInitialLink();
}
