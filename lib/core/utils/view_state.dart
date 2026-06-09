/// Estados de UI unificados para controllers GetX.
enum ViewState {
  initial,
  loading,
  success,
  error,
  empty,
  offline,
}

extension ViewStateX on ViewState {
  bool get isLoading => this == ViewState.loading;
  bool get isSuccess => this == ViewState.success;
  bool get isError => this == ViewState.error;
  bool get isEmpty => this == ViewState.empty;
  bool get isOffline => this == ViewState.offline;
}
