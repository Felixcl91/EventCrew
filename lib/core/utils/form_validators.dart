class FormValidators {
  FormValidators._();

  static String? required(String? value, {int? maxLength}) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Este campo es obligatorio';
    }

    return optionalMaxLength(text, maxLength: maxLength);
  }

  static String? optionalMaxLength(String? value, {int? maxLength}) {
    final text = value?.trim() ?? '';

    if (maxLength != null && text.length > maxLength) {
      return 'Máximo $maxLength caracteres';
    }

    return null;
  }

  static String? phone(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Este campo es obligatorio';
    }

    if (text.length > 30) {
      return 'Máximo 30 caracteres';
    }

    final normalized = text.replaceAll(RegExp(r'[\s()-]'), '');

    final phoneRegex = RegExp(r'^\+?[0-9]{7,15}$');

    if (!phoneRegex.hasMatch(normalized)) {
      return 'Introduce un teléfono válido';
    }

    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return null;
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailRegex.hasMatch(text)) {
      return 'Introduce un correo electrónico válido';
    }

    return null;
  }
}
