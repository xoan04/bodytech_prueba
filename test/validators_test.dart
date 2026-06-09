import 'package:bodytech/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.email', () {
    test('retorna error cuando el valor es null', () {
      expect(Validators.email(null), 'El correo es obligatorio');
    });

    test('retorna error cuando el valor está vacío', () {
      expect(Validators.email('   '), 'El correo es obligatorio');
    });

    test('retorna error cuando el formato es inválido', () {
      expect(Validators.email('correo-invalido'), 'Ingresa un correo válido');
    });

    test('retorna null cuando el correo es válido', () {
      expect(Validators.email('ash@pokemon.com'), isNull);
    });
  });

  group('Validators.password', () {
    test('retorna error cuando el valor es null', () {
      expect(Validators.password(null), 'La contraseña es obligatoria');
    });

    test('retorna error cuando tiene menos de 6 caracteres', () {
      expect(Validators.password('12345'), 'Mínimo 6 caracteres');
    });

    test('retorna null cuando cumple la longitud mínima', () {
      expect(Validators.password('123456'), isNull);
    });
  });
}
