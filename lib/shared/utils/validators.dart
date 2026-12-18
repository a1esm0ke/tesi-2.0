class Validators {
  static String? required(String? value, {String fieldName = 'Campo'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName è obbligatorio';
    }
    return null;
  }

  static String? minLength(String? value, int min,
      {String fieldName = 'Campo'}) {
    if (value != null && value.length < min) {
      return '$fieldName deve essere di almeno $min caratteri';
    }
    return null;
  }

  static String? maxLength(String? value, int max,
      {String fieldName = 'Campo'}) {
    if (value != null && value.length > max) {
      return '$fieldName deve essere di al massimo $max caratteri';
    }
    return null;
  }

  static String? numeric(String? value, {String fieldName = 'Campo'}) {
    if (value != null && value.isNotEmpty && double.tryParse(value) == null) {
      return '$fieldName deve essere un numero';
    }
    return null;
  }

  static String? positiveNumeric(String? value, {String fieldName = 'Campo'}) {
    final String? numError = numeric(value, fieldName: fieldName);
    if (numError != null) return numError;
    if (value != null && value.isNotEmpty && double.parse(value) <= 0) {
      return '$fieldName deve essere maggiore di 0';
    }
    return null;
  }

  static String? range(String? value, double min, double max,
      {String fieldName = 'Campo'}) {
    final String? numError = numeric(value, fieldName: fieldName);
    if (numError != null) return numError;
    if (value != null && value.isNotEmpty) {
      final double num = double.parse(value);
      if (num < min || num > max) {
        return '$fieldName deve essere tra $min e $max';
      }
    }
    return null;
  }

  static String? email(String? value) {
    if (value != null && value.isNotEmpty) {
      final RegExp emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(value)) {
        return 'Email non valida';
      }
    }
    return null;
  }

  static String? combine(List<String?> validators) {
    for (final String? v in validators) {
      if (v != null) return v;
    }
    return null;
  }
}
