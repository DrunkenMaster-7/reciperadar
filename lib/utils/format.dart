/// Pads a number to two digits, so 6 reads as "06".
/// Used for the catalogue-style numbering across the app.
String twoDigits(int number) => number.toString().padLeft(2, '0');
