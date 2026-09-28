import 'package:dogality/features/my_dogs/data/datasource/dog_save_request_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'recreated form reuses a pending request after a lost response',
    () async {
      const firstStore = DogSaveRequestStore();
      final first = await firstStore.requestIdFor(
        userId: 'owner-1',
        dogId: null,
        fingerprint: 'Luna,breed-1,recall',
      );
      final retry = await const DogSaveRequestStore().requestIdFor(
        userId: 'owner-1',
        dogId: null,
        fingerprint: 'Luna,breed-1,recall',
      );

      expect(retry, first);
      final preferences = await SharedPreferences.getInstance();
      expect(
        preferences.getString(preferences.getKeys().single),
        isNot(contains('Luna')),
      );
    },
  );

  test(
    'form changes and other users or dogs get different request IDs',
    () async {
      const store = DogSaveRequestStore();
      Future<String> resolve(
        String userId,
        String? dogId,
        String fingerprint,
      ) => store.requestIdFor(
        userId: userId,
        dogId: dogId,
        fingerprint: fingerprint,
      );

      final original = await resolve('owner-1', null, 'Luna');
      expect(await resolve('owner-1', null, 'Max'), isNot(original));
      expect(await resolve('owner-2', null, 'Luna'), isNot(original));
      expect(await resolve('owner-1', 'dog-123', 'Luna'), isNot(original));
    },
  );

  test('confirmed save clears only its own pending request', () async {
    const store = DogSaveRequestStore();
    final first = await store.requestIdFor(
      userId: 'owner-1',
      dogId: null,
      fingerprint: 'Luna',
    );
    final second = await store.requestIdFor(
      userId: 'owner-1',
      dogId: null,
      fingerprint: 'Max',
    );
    await store.clear(userId: 'owner-1', dogId: null, requestId: first);
    expect(
      await store.requestIdFor(
        userId: 'owner-1',
        dogId: null,
        fingerprint: 'Max',
      ),
      second,
    );
    await store.clear(userId: 'owner-1', dogId: null, requestId: second);
    expect(
      await store.requestIdFor(
        userId: 'owner-1',
        dogId: null,
        fingerprint: 'Max',
      ),
      isNot(second),
    );
  });

  test('corrupt persisted data is replaced with a valid request ID', () async {
    const store = DogSaveRequestStore();
    final first = await store.requestIdFor(
      userId: 'owner-1',
      dogId: null,
      fingerprint: 'Luna',
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(preferences.getKeys().single, '{broken');

    final recovered = await store.requestIdFor(
      userId: 'owner-1',
      dogId: null,
      fingerprint: 'Luna',
    );
    expect(recovered, isNot(first));
    expect(
      await store.requestIdFor(
        userId: 'owner-1',
        dogId: null,
        fingerprint: 'Luna',
      ),
      recovered,
    );
  });
}
