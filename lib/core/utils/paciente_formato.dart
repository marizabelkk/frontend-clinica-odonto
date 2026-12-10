import 'api_date.dart';

/// CPF para listas: só o final aparece (`***.***.***-12`).
String mascararCpf(String? cpf) {
  final digitos = (cpf ?? '').replaceAll(RegExp(r'\D'), '');
  if (digitos.isEmpty) return 'Não informado';
  // Cadastro incompleto: não mostra nenhum número.
  if (digitos.length != 11) return '***.***.***-**';
  return '***.***.***-${digitos.substring(9)}';
}

/// `2008-09-10` vira `10/09/2008`.
String formatarNascimento(String? valor) {
  final data = DateTime.tryParse(valor ?? '');
  return data == null ? '—' : formatarData(data);
}

String formatarProntuario(int? id) => id?.toString().padLeft(6, '0') ?? '—';

/// `10/09/2008 (18 anos)`
String formatarNascimentoComIdade(String? valor) {
  final data = DateTime.tryParse(valor ?? '');
  if (data == null) return 'Nascimento não informado';
  final hoje = DateTime.now();
  final fezAniversario =
      hoje.month > data.month ||
      (hoje.month == data.month && hoje.day >= data.day);
  final idade = hoje.year - data.year - (fezAniversario ? 0 : 1);
  return '${formatarNascimento(valor)} ($idade anos)';
}

String formatarTelefone(String valor) {
  final n = valor.replaceAll(RegExp(r'\D'), '');
  if (n.length != 10 && n.length != 11) return valor;
  final meio = n.length - 4;
  return '(${n.substring(0, 2)}) ${n.substring(2, meio)}-${n.substring(meio)}';
}

/// RG cadastrado só com números (5 a 14 dígitos, o último podendo ser `X`):
/// o último caractere vai depois do traço e o resto ganha pontos de três em
/// três a partir da direita, como no CPF. `123456789` vira `12.345.678-9`,
/// `12345678X` vira `12.345.678-X` e `12359844712` vira `1.235.984.471-2`.
/// Com pontuação, espaços no meio ou letras (`1.234.567 SSP/PB`), ou fora
/// desses tamanhos, fica como foi cadastrado: nada é perdido nem embaralhado.
String formatarRg(String valor) {
  final rg = valor.trim();
  if (!RegExp(r'^\d{4,13}[\dxX]$').hasMatch(rg)) return rg;
  final corpo = rg.substring(0, rg.length - 1);
  final digito = rg[rg.length - 1].toUpperCase();
  final grupos = <String>[];
  for (var fim = corpo.length; fim > 0; fim -= 3) {
    grupos.insert(0, corpo.substring(fim < 3 ? 0 : fim - 3, fim));
  }
  return '${grupos.join('.')}-$digito';
}

/// `RG 12.345.678-9`; null quando não há RG.
String? rgDoPaciente(String? rg) =>
    (rg ?? '').trim().isEmpty ? null : 'RG ${formatarRg(rg!)}';
