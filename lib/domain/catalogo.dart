class Categoria {
  const Categoria(this.id, this.nome);

  final String id;
  final String nome;

  Categoria comNome(String nome) => Categoria(id, nome);

  Map<String, Object?> toMap() => {'id': id, 'nome': nome};

  static Categoria fromMap(Map<String, Object?> mapa) {
    return Categoria(mapa['id']! as String, mapa['nome']! as String);
  }
}

class TipoDespesa {
  const TipoDespesa(this.id, this.nome);

  final String id;
  final String nome;

  TipoDespesa comNome(String nome) => TipoDespesa(id, nome);

  Map<String, Object?> toMap() => {'id': id, 'nome': nome};

  static TipoDespesa fromMap(Map<String, Object?> mapa) {
    return TipoDespesa(mapa['id']! as String, mapa['nome']! as String);
  }
}

class FormaPagamento {
  const FormaPagamento(this.nome, this.taxaBps);

  final String nome;
  final int taxaBps;
}

class Catalogo {
  const Catalogo({required this.categorias, required this.tipos});

  final List<Categoria> categorias;
  final List<TipoDespesa> tipos;

  static const inicial = Catalogo(
    categorias: categoriasIniciais,
    tipos: tiposIniciais,
  );

  Map<String, Object?> toMap() => {
    'categorias': [for (final categoria in categorias) categoria.toMap()],
    'tipos': [for (final tipo in tipos) tipo.toMap()],
  };

  static Catalogo fromMap(Map<String, Object?> mapa) {
    final categorias = (mapa['categorias'] as List<Object?>)
        .map((item) => Categoria.fromMap(Map<String, Object?>.from(item as Map)))
        .toList();
    final tipos = (mapa['tipos'] as List<Object?>)
        .map((item) => TipoDespesa.fromMap(Map<String, Object?>.from(item as Map)))
        .toList();
    return Catalogo(categorias: categorias, tipos: tipos);
  }
}

const categoriasIniciais = [
  Categoria('brincos', 'Brincos'),
  Categoria('braceletes', 'Braceletes'),
  Categoria('correntes', 'Correntes'),
  Categoria('aneis', 'Anéis'),
];

const tiposIniciais = [
  TipoDespesa('frete', 'Frete'),
  TipoDespesa('material', 'Material'),
  TipoDespesa('taxa-feira', 'Taxa de feira'),
  TipoDespesa('embalagem', 'Embalagem'),
  TipoDespesa('transporte', 'Transporte'),
  TipoDespesa('alimentacao', 'Alimentação'),
];

const acabamentoDourado = 'dourado';
const acabamentoPrateado = 'prateado';
const acabamentos = [acabamentoDourado, acabamentoPrateado];

const rotuloAcabamento = {
  acabamentoDourado: 'Dourado',
  acabamentoPrateado: 'Prateado',
};

const colunaAcabamento = {
  acabamentoDourado: 'Dour.',
  acabamentoPrateado: 'Prat.',
};

const formasPagamento = [
  FormaPagamento('Dinheiro', 0),
  FormaPagamento('Pix', 49),
  FormaPagamento('Débito', 143),
  FormaPagamento('Crédito à vista', 336),
  FormaPagamento('Crédito 2x', 738),
  FormaPagamento('Crédito 3x', 897),
  FormaPagamento('Crédito 4x', 963),
];

const formaInicial = 'Crédito à vista';
const taxaInicialBps = 336;

FormaPagamento? formaPorNome(String nome) {
  for (final forma in formasPagamento) {
    if (forma.nome == nome) {
      return forma;
    }
  }
  return null;
}

String idEstavel(String nome, Set<String> usados) {
  final trocas = {
    'á': 'a',
    'à': 'a',
    'ã': 'a',
    'â': 'a',
    'é': 'e',
    'ê': 'e',
    'í': 'i',
    'ó': 'o',
    'õ': 'o',
    'ô': 'o',
    'ú': 'u',
    'ç': 'c',
  };
  final buffer = StringBuffer();
  for (final rune in nome.toLowerCase().trim().runes) {
    final char = String.fromCharCode(rune);
    buffer.write(trocas[char] ?? char);
  }
  var base = buffer
      .toString()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  if (base.isEmpty) {
    base = 'item';
  }
  var id = base;
  var n = 2;
  while (usados.contains(id)) {
    id = '$base-$n';
    n++;
  }
  return id;
}

bool categoriaTemLancamento(String id, Iterable<LancamentoRef> lancamentos) {
  for (final lancamento in lancamentos) {
    if (lancamento.categoriaIds.contains(id)) {
      return true;
    }
  }
  return false;
}

bool tipoTemLancamento(String id, Iterable<LancamentoRef> lancamentos) {
  for (final lancamento in lancamentos) {
    if (lancamento.tipoDespesaId == id) {
      return true;
    }
  }
  return false;
}

class LancamentoRef {
  const LancamentoRef({required this.categoriaIds, this.tipoDespesaId});

  final Set<String> categoriaIds;
  final String? tipoDespesaId;
}
