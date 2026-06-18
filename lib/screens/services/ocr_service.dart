import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class OcrService {

  static const String _endpoint =
      'https://vision.googleapis.com/v1/images:annotate?key=xxxx';

  static Future<Map<String, String>> extrairDadosNota(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);

    final body = jsonEncode({
      'requests': [
        {
          'image': {'content': base64Image},
          'features': [
            {'type': 'TEXT_DETECTION', 'maxResults': 1}
          ]
        }
      ]
    });

    final response = await http.post(
      Uri.parse(_endpoint),
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final responses = data['responses'] as List;

      if (responses.isNotEmpty && responses[0]['textAnnotations'] != null) {
        final textoCompleto =
            responses[0]['textAnnotations'][0]['description'] as String;
        return _parsearNota(textoCompleto);
      }
    }

    return {'estabelecimento': '', 'valor': '', 'textoCompleto': ''};
  }

  static Map<String, String> _parsearNota(String texto) {
    String estabelecimento = '';
    String valor = '';

    final linhas = texto.split('\n');

    if (linhas.isNotEmpty) {
      for (var linha in linhas) {
        linha = linha.trim();
        if (linha.isNotEmpty && linha.length > 3) {
          estabelecimento = linha;
          break;
        }
      }
    }

    final regexValor = RegExp(
      r'(?:TOTAL|VALOR|VL\.?\s*TOTAL|SUBTOTAL|VL\s*A\s*PAGAR)[:\s]*R?\$?\s*(\d+[.,]\d{2})',
      caseSensitive: false,
    );

    final matchValor = regexValor.firstMatch(texto);
    if (matchValor != null) {
      valor = matchValor.group(1)!.replaceAll(',', '.');
    } else {
      final regexMoney = RegExp(r'(\d+[.,]\d{2})');
      final matches = regexMoney.allMatches(texto).toList();
      if (matches.isNotEmpty) {
        double maiorValor = 0;
        for (var match in matches) {
          final v = double.tryParse(match.group(1)!.replaceAll(',', '.')) ?? 0;
          if (v > maiorValor) {
            maiorValor = v;
            valor = maiorValor.toStringAsFixed(2);
          }
        }
      }
    }

    return {
      'estabelecimento': estabelecimento,
      'valor': valor,
      'textoCompleto': texto,
    };
  }
}
