import 'level.dart';

// dificuldade do número, baseada na "complexidade" do arquivo
// allSolutions-9676-rank.txt (Emplake-data). Independe do nível de ferramentas.
enum NumberDifficulty {
  easy, // complexidade 1-6
  intermediate, // 7-11
  hard, // 12-15
  veryHard, // 16-17
  hardest; // não listado no arquivo

  static NumberDifficulty fromComplexity(int? complexity) {
    if (complexity == null) return NumberDifficulty.hardest;
    if (complexity <= 6) return NumberDifficulty.easy;
    if (complexity <= 11) return NumberDifficulty.intermediate;
    if (complexity <= 15) return NumberDifficulty.hard;
    return NumberDifficulty.veryHard;
  }
}

// tabela número -> complexidade
class NumberComplexity {
  const NumberComplexity(this._byNumber);

  final Map<String, int> _byNumber;

  // formato do asset: uma linha "0000:2" por número
  factory NumberComplexity.parse(String text) {
    final map = <String, int>{};
    for (final raw in text.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      final i = line.indexOf(':');
      if (i != 4) continue;
      final value = int.tryParse(line.substring(i + 1));
      if (value != null) map[line.substring(0, 4)] = value;
    }
    return NumberComplexity(map);
  }

  int get length => _byNumber.length;

  int? complexityOf(String number) => _byNumber[number];

  NumberDifficulty difficultyOf(String number) =>
      NumberDifficulty.fromComplexity(_byNumber[number]);

  // todos os números de 0000 a 9999 de uma dificuldade
  List<String> numbersOf(NumberDifficulty difficulty) => [
        for (var i = 0; i < 10000; i++)
          if (difficultyOf(i.toString().padLeft(4, '0')) == difficulty)
            i.toString().padLeft(4, '0'),
      ];
}

// combinações sem nenhum número com solução (verificado rodando o solver do
// jogo nos 10000 números): no nível Difícil só há + - * / e |x|, e nenhum
// número de complexidade 12 ou mais se resolve só com isso
bool comboHasNumbers(Level level, NumberDifficulty difficulty) =>
    !(level == Level.hard &&
        (difficulty == NumberDifficulty.hard ||
            difficulty == NumberDifficulty.veryHard ||
            difficulty == NumberDifficulty.hardest));
