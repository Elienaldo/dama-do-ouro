class DataCivil implements Comparable<DataCivil> {
  const DataCivil(this.ano, this.mes, this.dia);

  final int ano;
  final int mes;
  final int dia;

  static const _meses = [
    'jan',
    'fev',
    'mar',
    'abr',
    'mai',
    'jun',
    'jul',
    'ago',
    'set',
    'out',
    'nov',
    'dez',
  ];

  static DataCivil doRelogio(DateTime relogio) {
    final local = relogio.toLocal();
    return DataCivil(local.year, local.month, local.day);
  }

  static DataCivil? analisar(String texto) {
    final partes = texto.trim().split('-');
    if (partes.length != 3) {
      return null;
    }
    final ano = int.tryParse(partes[0]);
    final mes = int.tryParse(partes[1]);
    final dia = int.tryParse(partes[2]);
    if (ano == null || mes == null || dia == null) {
      return null;
    }
    if (mes < 1 || mes > 12 || dia < 1) {
      return null;
    }
    final calendario = DateTime(ano, mes, dia);
    if (calendario.year != ano || calendario.month != mes || calendario.day != dia) {
      return null;
    }
    return DataCivil(ano, mes, dia);
  }

  String get iso {
    final mm = mes.toString().padLeft(2, '0');
    final dd = dia.toString().padLeft(2, '0');
    return '$ano-$mm-$dd';
  }

  String get curta => '$dia ${_meses[mes - 1]} $ano';

  @override
  int compareTo(DataCivil other) => iso.compareTo(other.iso);

  bool operator >(DataCivil other) => compareTo(other) > 0;

  bool operator <(DataCivil other) => compareTo(other) < 0;

  bool operator >=(DataCivil other) => compareTo(other) >= 0;

  bool operator <=(DataCivil other) => compareTo(other) <= 0;

  @override
  bool operator ==(Object other) => other is DataCivil && other.iso == iso;

  @override
  int get hashCode => iso.hashCode;

  @override
  String toString() => iso;
}

class Intervalo {
  const Intervalo(this.de, this.ate);

  final DataCivil de;
  final DataCivil ate;

  bool contem(DataCivil data) => data >= de && data <= ate;
}

enum PresetPeriodo { primeira, segunda, mes }

int ultimoDiaDoMes(int ano, int mes) => DateTime(ano, mes + 1, 0).day;

Intervalo intervaloDoPreset(DataCivil hoje, PresetPeriodo preset) {
  final ultimo = ultimoDiaDoMes(hoje.ano, hoje.mes);
  switch (preset) {
    case PresetPeriodo.primeira:
      return Intervalo(DataCivil(hoje.ano, hoje.mes, 1), DataCivil(hoje.ano, hoje.mes, 15));
    case PresetPeriodo.segunda:
      return Intervalo(DataCivil(hoje.ano, hoje.mes, 16), DataCivil(hoje.ano, hoje.mes, ultimo));
    case PresetPeriodo.mes:
      return Intervalo(DataCivil(hoje.ano, hoje.mes, 1), DataCivil(hoje.ano, hoje.mes, ultimo));
  }
}

/// Devolve o intervalo novo, ou null quando De é posterior a Até.
Intervalo? intervaloSeOrdemValida(DataCivil de, DataCivil ate) {
  if (de > ate) {
    return null;
  }
  return Intervalo(de, ate);
}
