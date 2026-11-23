mixin Rateable {
  double _ratingSum = 0;
  int _ratingCount = 0;

  double get averageRating =>
      _ratingCount == 0 ? 0.0 : _ratingSum / _ratingCount;

  void vote(double rating) {
    if (rating >= 0 && rating <= 5) {
      _ratingSum += rating;
      _ratingCount++;
    } else {
      print('Оценка должна быть от 0 до 5.');
    }
  }
}
