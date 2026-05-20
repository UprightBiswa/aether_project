# Project Aether

Project Aether is a single-screen Flutter app for a live MMORPG world event. It includes a 100ms world boss countdown, a 15-slot raid signup flow, and an engagement chat surface.

## Architecture

The raid join path is isolated in `RaidService`, which accepts a `FirebaseFirestore` instance through constructor injection so the provided fake Firestore harness can test it. `joinRaid` uses a Firestore transaction against `events/dragon_raid`, checks capacity inside the transaction, writes the participant document, and increments `slots_filled` only when a slot is still available. UI state is kept in small `ChangeNotifier` controllers so the Flutter screen remains focused on rendering.

## Firebase Chat Cost Strategy

For 10,000 active chat users, I would never attach every client to an unbounded global messages collection. I would partition chat by event and shard, query only the most recent small window with `orderBy('createdAt', descending: true).limit(30)`, and use cursors for older history instead of live listeners. For very hot rooms, I would fan out server-curated batches or per-region summary documents so clients receive bounded updates rather than paying a read for every message from every player.

## Verification

Run the transparent analyzer from the project root:

```sh
dart aether_linter.dart
```
