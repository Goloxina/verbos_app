class AgeFilter {
  static bool allowSense({required int minAge, required int userAge}) {
    if (userAge < 16 && minAge >= 16) return false;
    if (userAge < 18 && minAge >= 18) return false;
    return true;
  }
}
