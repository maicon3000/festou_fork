import 'package:cloud_firestore/cloud_firestore.dart';

/// Marca ou desmarca um espaço como curtido pelo usuário de forma idempotente.
///
/// Dentro de uma transação, lê a lista `spaces_favorite` do usuário e só
/// altera `num_likes` do espaço quando o estado realmente muda. Assim, curtir
/// um espaço que já está curtido (por exemplo, quando a tela mostrou o
/// coração desmarcado por engano) não conta uma curtida a mais, e descurtir
/// um espaço que não estava curtido não diminui o contador.
///
/// Retorna o estado final (`true` = curtido).
Future<bool> setSpaceFavorite({
  required DocumentReference userRef,
  required DocumentReference spaceRef,
  required String spaceId,
  required bool favorite,
}) {
  return FirebaseFirestore.instance.runTransaction<bool>((transaction) async {
    final userSnap = await transaction.get(userRef);
    final spaceSnap = await transaction.get(spaceRef);

    final userData = userSnap.data() as Map<String, dynamic>? ?? {};
    final favorites = List<String>.from(userData['spaces_favorite'] ?? []);
    final alreadyFavorited = favorites.contains(spaceId);

    if (alreadyFavorited == favorite) return alreadyFavorited;

    transaction.update(userRef, {
      'spaces_favorite': favorite
          ? FieldValue.arrayUnion([spaceId])
          : FieldValue.arrayRemove([spaceId]),
    });

    final spaceData = spaceSnap.data() as Map<String, dynamic>? ?? {};
    final currentLikes = (spaceData['num_likes'] as num?)?.toInt() ?? 0;
    final newLikes = favorite
        ? currentLikes + 1
        : (currentLikes > 0 ? currentLikes - 1 : 0);
    transaction.update(spaceRef, {'num_likes': newLikes});

    return favorite;
  });
}
