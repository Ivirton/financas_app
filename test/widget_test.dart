import 'package:flutter_test/flutter_test.dart';
import 'package:financas_app/nucleo/utilitarios/formatadores.dart';

void main() {
  test('somarMeses ajusta o dia para o fim do mês', () {
    expect(
      Formatadores.somarMeses(DateTime(2026, 1, 31), 1),
      DateTime(2026, 2, 28),
    );
  });

  test('paraNumero aceita vírgula e ponto', () {
    expect(Formatadores.paraNumero('1.234,56'), 1234.56);
    expect(Formatadores.paraNumero('99.9'), 99.9);
  });
}
