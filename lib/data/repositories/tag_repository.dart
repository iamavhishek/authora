import 'package:auth_app/data/repositories/authenticator_repository.dart';

class TagRepository {
  TagRepository(this._accounts);
  final AuthenticatorRepository _accounts;

  Future<List<String>> loadTags() => _accounts.store.readTags();
  Future<String> createTag(String name) => _accounts.store.createTag(name);
  Future<void> renameTag(String name, String replacement) =>
      _accounts.store.renameTag(name, replacement);
  Future<void> deleteTag(String name) => _accounts.store.deleteTag(name);
  Future<void> assignTags(String accountId, List<String> tags) =>
      _accounts.updateDetails(id: accountId, tags: tags);
}
