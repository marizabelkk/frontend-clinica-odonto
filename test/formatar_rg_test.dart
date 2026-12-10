import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ondonto_uninassau/core/theme/app_theme.dart';
import 'package:ondonto_uninassau/core/utils/paciente_formato.dart';
import 'package:ondonto_uninassau/models/ficha_semiologia_model.dart';
import 'package:ondonto_uninassau/models/paciente_model.dart';
import 'package:ondonto_uninassau/views/atendimentos/widgets/cartao_paciente_ficha.dart';

void main() {
  group('formatarRg', () {
    test('só números ganham pontos e traço em qualquer tamanho usual', () {
      for (final (rg, esperado) in [
        ('12345', '1.234-5'),
        ('1234567', '123.456-7'),
        ('12345678', '1.234.567-8'),
        ('123456789', '12.345.678-9'),
        ('1234567890', '123.456.789-0'),
        ('12359844712', '1.235.984.471-2'),
        ('12345678901234', '1.234.567.890.123-4'),
        (' 1234567 ', '123.456-7'),
      ]) {
        expect(formatarRg(rg), esperado, reason: rg);
      }
    });

    test('o X do dígito verificador fica, em maiúscula', () {
      expect(formatarRg('12345678X'), '12.345.678-X');
      expect(formatarRg('12345678x'), '12.345.678-X');
    });

    test('valores já pontuados, com letras ou fora do tamanho ficam', () {
      for (final rg in [
        '1.234.567',
        '12.345.678-9',
        '1234567 SSP/PB',
        'SSP/PB 1234567',
        '1234567-SSP',
        'MG-12.345.678',
        'X12345678',
        '1234',
        '123456789012345',
      ]) {
        expect(formatarRg(rg), rg, reason: rg);
      }
    });

    test('rótulo só quando há RG', () {
      expect(rgDoPaciente(null), isNull);
      expect(rgDoPaciente('   '), isNull);
      expect(rgDoPaciente('12345678'), 'RG 1.234.567-8');
    });
  });

  testWidgets('o cartão da ficha mostra o RG formatado', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: CartaoPacienteFicha(
            paciente: PacienteModel.fromJson({
              'id': 1,
              'nome_completo': 'Ana Souza',
              'cpf': '12345678901',
              'rg': '123456789',
            }),
            atendimentoId: 3,
            ficha: const FichaSemiologiaModel(
              id: 4,
              atendimentoId: 3,
              status: StatusFicha.rascunho,
              versao: 1,
            ),
          ),
        ),
      ),
    );
    expect(find.textContaining('RG 12.345.678-9'), findsOneWidget);
  });
}
