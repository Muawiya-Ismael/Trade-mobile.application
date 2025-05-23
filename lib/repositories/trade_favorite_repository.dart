abstract class TradeFavoriteRepository {
  Future<bool> addToFavorites(String tradeId);
  Future<bool> removeFromFavorites(String tradeId);
  Future<List<String>> getFavoriteTrades();
  Future<bool> isFavorite(String tradeId);

  Stream<List<String>> favoritesStream();
}