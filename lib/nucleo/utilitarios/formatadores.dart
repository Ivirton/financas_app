import 'package:intl/intl.dart';


class Formatadores {
  Formatadores._();

  static final NumberFormat _moeda =
      NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
  static final DateFormat _dataBr = DateFormat('dd/MM/yyyy', 'pt_BR');
  static final DateFormat _dataIso = DateFormat('yyyy-MM-dd');

 


  static String moeda(double valor) => _moeda.format(valor);

 

  static String data(DateTime data) => _dataBr.format(data);



  static String dataIso(DateTime data) => _dataIso.format(data);


  static DateTime dataDeIso(String texto) => DateTime.parse(texto);


 
  static String mesAno(DateTime data) {
    final mes = DateFormat('MMMM', 'pt_BR').format(data);
    return '${toBeginningOfSentenceCase(mes)} / ${data.year}';
  }

 

  static String mesAbreviado(DateTime data) =>
      DateFormat('MMM', 'pt_BR').format(data);



  static double? paraNumero(String texto) {
    var t = texto.trim().replaceAll('R\$', '').replaceAll(' ', '');
    if (t.contains(',')) {
      t = t.replaceAll('.', '').replaceAll(',', '.');
    }
    return double.tryParse(t);
  }

 
  
  static DateTime somarMeses(DateTime base, int meses) {
    final total = base.month - 1 + meses;
    final ano = base.year + total ~/ 12;
    final mes = total % 12 + 1;
    final ultimoDia = DateTime(ano, mes + 1, 0).day;
    return DateTime(ano, mes, base.day > ultimoDia ? ultimoDia : base.day);
  }
}
