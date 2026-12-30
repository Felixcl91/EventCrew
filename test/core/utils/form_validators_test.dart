import 'package:flutter_test/flutter_test.dart';
import 'package:eventcrew/core/utils/form_validators.dart';

void main() {
  group('Required validator', () {
    test('Rejects null values', () {
      expect(FormValidators.required(null), 'Este campo es obligatorio');
    });

    test('Rejects empty values', () {
      expect(FormValidators.required(''), 'Este campo es obligatorio');
    });

    test('Rejects whitespace-only values', () {
      expect(FormValidators.required('   '), 'Este campo es obligatorio');
    });

    test('Accepts valid values', () {
      expect(FormValidators.required('Marcos'), isNull);
    });

    test('Accepts values at maximum length', () {
      expect(FormValidators.required('Marcos', maxLength: 6), isNull);
    });

    test('Rejects values exceeding maximum length', () {
      expect(
        FormValidators.required('Marcos', maxLength: 5),
        'Máximo 5 caracteres',
      );
    });
  });

  group('Optional maximum length validator', () {
    test('Accepts null values', () {
      expect(FormValidators.optionalMaxLength(null, maxLength: 100), isNull);
    });

    test('Accepts empty values', () {
      expect(FormValidators.optionalMaxLength('', maxLength: 100), isNull);
    });

    test('Accepts values within maximum length', () {
      expect(
        FormValidators.optionalMaxLength('Montador', maxLength: 100),
        isNull,
      );
    });

    test('Rejects values exceeding maximum length', () {
      expect(
        FormValidators.optionalMaxLength('Montador', maxLength: 5),
        'Máximo 5 caracteres',
      );
    });
  });

  group('Phone validator', () {
    test('Rejects empty phone numbers', () {
      expect(FormValidators.phone(''), 'Este campo es obligatorio');
    });

    test('Accepts Spanish phone numbers', () {
      expect(FormValidators.phone('600000001'), isNull);
    });

    test('Accepts international phone numbers', () {
      expect(FormValidators.phone('+34600000001'), isNull);
    });

    test('Accepts formatted phone numbers', () {
      expect(FormValidators.phone('+34 (600) 000-001'), isNull);
    });

    test('Rejects phone numbers containing letters', () {
      expect(FormValidators.phone('600ABC001'), 'Introduce un teléfono válido');
    });

    test('Rejects phone numbers with fewer than 7 digits', () {
      expect(FormValidators.phone('123456'), 'Introduce un teléfono válido');
    });

    test('Rejects phone numbers with more than 15 digits', () {
      expect(
        FormValidators.phone('1234567890123456'),
        'Introduce un teléfono válido',
      );
    });

    test('Rejects misplaced international prefix', () {
      expect(
        FormValidators.phone('600+000001'),
        'Introduce un teléfono válido',
      );
    });

    test('Rejects values exceeding 30 characters', () {
      expect(
        FormValidators.phone('1234567890123456789012345678901'),
        'Máximo 30 caracteres',
      );
    });
  });

  group('Email validator', () {
    test('Accepts null values', () {
      expect(FormValidators.email(null), isNull);
    });

    test('Accepts empty values', () {
      expect(FormValidators.email(''), isNull);
    });

    test('Accepts valid email addresses', () {
      expect(FormValidators.email('marcos@example.com'), isNull);
    });

    test('Accepts email addresses with surrounding spaces', () {
      expect(FormValidators.email('  marcos@example.com  '), isNull);
    });

    test('Accepts email addresses with subdomains', () {
      expect(FormValidators.email('marcos@mail.example.com'), isNull);
    });

    test('Rejects email addresses without at sign', () {
      expect(
        FormValidators.email('marcosexample.com'),
        'Introduce un correo electrónico válido',
      );
    });

    test('Rejects email addresses without domain extension', () {
      expect(
        FormValidators.email('marcos@example'),
        'Introduce un correo electrónico válido',
      );
    });

    test('Rejects email addresses containing spaces', () {
      expect(
        FormValidators.email('mar cos@example.com'),
        'Introduce un correo electrónico válido',
      );
    });
  });

  group('FormValidators.optionalPhone', () {
    test('accepts null', () {
      expect(FormValidators.optionalPhone(null), isNull);
    });

    test('accepts an empty string', () {
      expect(FormValidators.optionalPhone(''), isNull);
    });

    test('accepts whitespace', () {
      expect(FormValidators.optionalPhone('   '), isNull);
    });

    test('accepts a valid phone number', () {
      expect(FormValidators.optionalPhone('600123456'), isNull);
    });

    test('accepts an international phone number', () {
      expect(FormValidators.optionalPhone('+34 600 123 456'), isNull);
    });

    test('rejects an invalid phone number', () {
      expect(
        FormValidators.optionalPhone('abc123'),
        'Introduce un teléfono válido',
      );
    });
  });

  group('FormValidators.positiveInteger', () {
    test('rejects null', () {
      expect(FormValidators.positiveInteger(null), 'Este campo es obligatorio');
    });

    test('rejects an empty string', () {
      expect(FormValidators.positiveInteger(''), 'Este campo es obligatorio');
    });

    test('rejects whitespace', () {
      expect(
        FormValidators.positiveInteger('   '),
        'Este campo es obligatorio',
      );
    });

    test('accepts a positive integer', () {
      expect(FormValidators.positiveInteger('120'), isNull);
    });

    test('accepts the minimum positive integer', () {
      expect(FormValidators.positiveInteger('1'), isNull);
    });

    test('accepts surrounding whitespace', () {
      expect(FormValidators.positiveInteger(' 60 '), isNull);
    });

    test('rejects zero', () {
      expect(
        FormValidators.positiveInteger('0'),
        'Introduce un número entero mayor que cero',
      );
    });

    test('rejects negative numbers', () {
      expect(
        FormValidators.positiveInteger('-30'),
        'Introduce un número entero mayor que cero',
      );
    });

    test('rejects decimal numbers', () {
      expect(
        FormValidators.positiveInteger('1.5'),
        'Introduce un número entero mayor que cero',
      );
    });

    test('rejects non-numeric text', () {
      expect(
        FormValidators.positiveInteger('abc'),
        'Introduce un número entero mayor que cero',
      );
    });
  });
}
