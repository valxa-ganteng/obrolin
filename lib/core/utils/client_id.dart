import 'dart:math';

const _alphabet =
    'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';

final Random _random = Random.secure();

/// Id acak untuk idempotensi pengiriman pesan.
String newClientId([int length = 20]) => List.generate(
  length,
  (_) => _alphabet[_random.nextInt(_alphabet.length)],
).join();
