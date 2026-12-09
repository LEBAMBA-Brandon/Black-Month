import 'package:black_month/core/validation/form_validators.dart';
import 'package:test/test.dart';

void main() {
  test('nom : accents, tirets et apostrophes acceptés', () {
    expect(FormValidators.personName('Ndong-Obiang', label: 'Le nom'), isNull);
    expect(FormValidators.personName("N'Dong Éyi", label: 'Le nom'), isNull);
    expect(FormValidators.personName('  ', label: 'Le nom'), isNotNull);
    expect(FormValidators.personName('R2D2', label: 'Le nom'), isNotNull);
  });

  test('mot de passe : 10 caractères minimum (F-02)', () {
    expect(FormValidators.newPassword('123456789'), isNotNull);
    expect(FormValidators.newPassword('1234567890'), isNull);
  });

  test('téléphone facultatif, formats gabonais et internationaux', () {
    expect(FormValidators.optionalPhone(''), isNull);
    expect(FormValidators.optionalPhone('+241 77 12 34 56'), isNull);
    expect(FormValidators.optionalPhone('077123456'), isNull);
    expect(FormValidators.optionalPhone('12ab'), isNotNull);
  });

  test('code de vérification : exactement 6 chiffres', () {
    expect(FormValidators.verificationCode('482913'), isNull);
    expect(FormValidators.verificationCode('48291'), isNotNull);
    expect(FormValidators.verificationCode('48291a'), isNotNull);
  });
}
