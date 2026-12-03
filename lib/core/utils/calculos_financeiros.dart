import '../../models/financa.dart';
import 'status_financa.dart';

class FiltroFinanceiro {
  final DateTime? inicio;
  final DateTime? fim;
  final int? plantacaoId;
  final int? safraId;

  const FiltroFinanceiro({
    this.inicio,
    this.fim,
    this.plantacaoId,
    this.safraId,
  });
}

/// Todos os valores internos em centavos (evita erro de ponto flutuante).
class ResumoFinanceiro {
  final int receitaPrevista;
  final int despesaPrevista;
  final int receitaRealizada;
  final int despesaRealizada;

  const ResumoFinanceiro({
    this.receitaPrevista = 0,
    this.despesaPrevista = 0,
    this.receitaRealizada = 0,
    this.despesaRealizada = 0,
  });

  int get lucroPrevisto => receitaPrevista - despesaPrevista;
  int get lucroRealizado => receitaRealizada - despesaRealizada;

  double get lucroPrevistoReais => lucroPrevisto / 100;
  double get lucroRealizadoReais => lucroRealizado / 100;
  double get receitaPrevistaReais => receitaPrevista / 100;
  double get despesaPrevistaReais => despesaPrevista / 100;
  double get receitaRealizadaReais => receitaRealizada / 100;
  double get despesaRealizadaReais => despesaRealizada / 100;
}

class CalculosFinanceiros {
  /// Data usada no filtro de período: realizado usa a data de realização.
  static DateTime dataReferencia(Financa f) =>
      f.status == StatusFinanca.realizado
      ? (f.dataRealizada ?? f.dataLancamento)
      : f.dataLancamento;

  static DateTime _dia(DateTime d) => DateTime(d.year, d.month, d.day);

  static bool aplica(Financa f, FiltroFinanceiro filtro) {
    if (filtro.plantacaoId != null && f.plantacaoId != filtro.plantacaoId)
      return false;
    if (filtro.safraId != null && f.safraId != filtro.safraId) return false;
    final ref = _dia(dataReferencia(f));
    if (filtro.inicio != null && ref.isBefore(_dia(filtro.inicio!)))
      return false;
    if (filtro.fim != null && ref.isAfter(_dia(filtro.fim!))) return false;
    return true;
  }

  static List<Financa> filtrar(List<Financa> lista, FiltroFinanceiro filtro) =>
      lista.where((f) => aplica(f, filtro)).toList();

  static ResumoFinanceiro resumir(
    Iterable<Financa> lista, [
    FiltroFinanceiro filtro = const FiltroFinanceiro(),
  ]) {
    var rp = 0, dp = 0, rr = 0, dr = 0;
    for (final f in lista) {
      if (!aplica(f, filtro)) continue;
      final c = f.valorCentavos;
      final realizado = f.status == StatusFinanca.realizado;
      if (f.ehReceita) {
        if (realizado) {
          rr += c;
        } else {
          rp += c;
        }
      } else if (f.ehDespesa) {
        if (realizado) {
          dr += c;
        } else {
          dp += c;
        }
      }
    }
    return ResumoFinanceiro(
      receitaPrevista: rp,
      despesaPrevista: dp,
      receitaRealizada: rr,
      despesaRealizada: dr,
    );
  }

  /// Agrega por plantação. Chave null = lançamentos sem plantação.
  static Map<int?, ResumoFinanceiro> resumirPorPlantacao(
    Iterable<Financa> lista, [
    FiltroFinanceiro filtro = const FiltroFinanceiro(),
  ]) {
    final grupos = <int?, List<Financa>>{};
    for (final f in lista) {
      if (!aplica(f, filtro)) continue;
      grupos.putIfAbsent(f.plantacaoId, () => []).add(f);
    }
    return grupos.map((k, v) => MapEntry(k, resumir(v)));
  }
}
