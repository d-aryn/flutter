import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_parse.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

/// The shelf on a MockAPI.io project (or json-server / Mockoon — the same
/// REST shape): GET / GET id / POST 201 / PUT 200 / DELETE 200|204.
class HttpShelfRepository implements ShelfRepository {
  HttpShelfRepository(this._api, {required this.path});

  final ApiClient _api;

  /// e.g. `/api/v1/shelf` — from Env, never edited in code.
  final String path;

  @override
  Future<List<ShelfEntry>> getAll() async {
    final json = await _api.get(path);
    return parseJson('shelf', () {
      final list = json as List<dynamic>;
      return [
        for (final e in list) ShelfEntry.fromJson(e as Map<String, dynamic>),
      ];
    });
  }

  @override
  Future<ShelfEntry> getById(String id) async {
    final json = await _api.get('$path/$id');
    return _one('shelf/$id', json);
  }

  @override
  Future<ShelfEntry> create(ShelfEntry draft) async {
    final r = await _api.post(path, draft.toJson()..remove('id'));
    _expect('POST shelf', r.status, const {201});
    return _one('POST shelf', r.json);
  }

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async {
    final r = await _api.put('$path/${entry.id}', entry.toJson());
    _expect('PUT shelf/${entry.id}', r.status, const {200});
    return _one('PUT shelf/${entry.id}', r.json);
  }

  @override
  Future<void> delete(String id) async {
    final status = await _api.delete('$path/$id');
    _expect('DELETE shelf/$id', status, const {200, 204});
  }

  ShelfEntry _one(String where, dynamic json) =>
      parseJson(where, () => ShelfEntry.fromJson(json as Map<String, dynamic>));

  void _expect(String where, int status, Set<int> ok) {
    if (!ok.contains(status)) {
      throw BadResponseException('$where: expected $ok, got $status');
    }
  }
}
