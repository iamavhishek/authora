import 'package:auth_app/data/repositories/authenticator_repository.dart';

class TagRepository {
  TagRepository(this._accounts);
  final AuthenticatorRepository _accounts;

  Future<List<String>> loadTags() => _accounts.store.readTags();
  Future<String> createTag(String name) => _accounts.store.createTag(name);
  Future<void> assignTags(String accountId, List<String> tags) =>
      _accounts.updateDetails(id: accountId, tags: tags);
}
