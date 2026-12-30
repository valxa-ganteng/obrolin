/// Id deterministik untuk chat direct: urutan argumen tidak berpengaruh.
/// firestore.rules memverifikasi format yang sama.
String directChatId(String uidA, String uidB) =>
    uidA.compareTo(uidB) < 0 ? '${uidA}_$uidB' : '${uidB}_$uidA';
