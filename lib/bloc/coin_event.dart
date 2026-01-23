import 'package:equatable/equatable.dart';

abstract class CoinEvent extends Equatable {
  const CoinEvent();

  @override
  List<Object?> get props => [];
}

class LoadCoins extends CoinEvent {
  final bool refresh;

  const LoadCoins({this.refresh = false});

  @override
  List<Object?> get props => [refresh];
}

class LoadMoreCoins extends CoinEvent {
  const LoadMoreCoins();
}

class SearchCoins extends CoinEvent {
  final String query;

  const SearchCoins(this.query);

  @override
  List<Object?> get props => [query];
}

class ClearSearch extends CoinEvent {
  const ClearSearch();
}

class RefreshCoins extends CoinEvent {
  const RefreshCoins();
}

class AutoRefreshCoins extends CoinEvent {
  const AutoRefreshCoins();
}
