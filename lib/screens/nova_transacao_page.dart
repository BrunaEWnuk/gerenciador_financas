import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'database/database_helper.dart';
import 'models/transacao.dart';
import 'services/ocr_service.dart';

class NovaTransacaoPage extends StatefulWidget {
  const NovaTransacaoPage({super.key});

  @override
  State<NovaTransacaoPage> createState() => _NovaTransacaoPageState();
}

class _NovaTransacaoPageState extends State<NovaTransacaoPage> {
  final _descController = TextEditingController();
  final _valorController = TextEditingController();
  final _estabelecimentoController = TextEditingController();
  String _tipoSelecionado = 'Despesa';
  DateTime _dataSelecionada = DateTime.now();
  bool _processandoOCR = false;
  bool _obtendoLocalizacao = false;
  double? _latitude;
  double? _longitude;
  File? _imagemSelecionada;

  @override
  void initState() {
    super.initState();
    _obterLocalizacaoAtual();
  }

  Future<void> _obterLocalizacaoAtual() async {
    setState(() => _obtendoLocalizacao = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _obtendoLocalizacao = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _obtendoLocalizacao = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() => _obtendoLocalizacao = false);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _obtendoLocalizacao = false;
      });
    } catch (e) {
      setState(() => _obtendoLocalizacao = false);
    }
  }

  Future<void> _selecionarData(BuildContext context) async {
    final DateTime? selecionada = await showDatePicker(
      context: context,
      initialDate: _dataSelecionada,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selecionada != null && selecionada != _dataSelecionada) {
      setState(() {
        _dataSelecionada = selecionada;
      });
    }
  }

  Future<void> _selecionarImagem(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        _imagemSelecionada = File(pickedFile.path);
        _processandoOCR = true;
      });

      try {
        final dados = await OcrService.extrairDadosNota(_imagemSelecionada!);

        setState(() {
          if (dados['estabelecimento']!.isNotEmpty) {
            _estabelecimentoController.text = dados['estabelecimento']!;
            _descController.text = dados['estabelecimento']!;
          }
          if (dados['valor']!.isNotEmpty) {
            _valorController.text = dados['valor']!;
          }
          _tipoSelecionado = 'Despesa';
          _processandoOCR = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Nota fiscal processada com sucesso!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        setState(() => _processandoOCR = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erro ao processar imagem: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _mostrarOpcoesImagem() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.green),
              title: const Text('Tirar Foto'),
              onTap: () {
                Navigator.pop(context);
                _selecionarImagem(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.blue),
              title: const Text('Escolher da Galeria'),
              onTap: () {
                Navigator.pop(context);
                _selecionarImagem(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nova Transação"),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            Card(
              color: Colors.blue.shade50,
              child: InkWell(
                onTap: _processandoOCR ? null : _mostrarOpcoesImagem,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(
                        Icons.document_scanner,
                        size: 40,
                        color: Colors.blue.shade700,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Ler Nota Fiscal (OCR)",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.blue.shade700,
                              ),
                            ),
                            const Text(
                              "Tire uma foto ou selecione da galeria para preencher automaticamente",
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      if (_processandoOCR)
                        const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        Icon(Icons.chevron_right, color: Colors.blue.shade700),
                    ],
                  ),
                ),
              ),
            ),

            if (_imagemSelecionada != null) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  _imagemSelecionada!,
                  height: 120,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],

            const SizedBox(height: 16),

            TextField(
              controller: _estabelecimentoController,
              decoration: const InputDecoration(
                labelText: "Estabelecimento",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.store),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _descController,
              decoration: const InputDecoration(
                labelText: "Descrição (ex: Aluguel, Salário)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _valorController,
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Valor (R\$)",
                border: OutlineInputBorder(),
                prefixText: "R\$ ",
                prefixIcon: Icon(Icons.attach_money),
              ),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _tipoSelecionado,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
              items: ['Receita', 'Despesa'].map((tipo) {
                return DropdownMenuItem(value: tipo, child: Text(tipo));
              }).toList(),
              onChanged: (val) => setState(() => _tipoSelecionado = val!),
            ),
            const SizedBox(height: 16),

            ListTile(
              title: Text(
                  "Data: ${DateFormat('dd/MM/yyyy').format(_dataSelecionada)}"),
              trailing: const Icon(Icons.calendar_today, color: Colors.green),
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: Colors.grey),
                borderRadius: BorderRadius.circular(4),
              ),
              onTap: () => _selecionarData(context),
            ),
            const SizedBox(height: 16),

            Card(
              color: _latitude != null ? Colors.green.shade50 : Colors.grey.shade100,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      color: _latitude != null ? Colors.green : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _obtendoLocalizacao
                          ? const Text("Obtendo localização...")
                          : _latitude != null
                          ? Text(
                        "Localização: ${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)}",
                        style: const TextStyle(fontSize: 13),
                      )
                          : const Text(
                        "Localização não disponível",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                    if (_obtendoLocalizacao)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      IconButton(
                        icon: const Icon(Icons.refresh, color: Colors.green),
                        onPressed: _obterLocalizacaoAtual,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () async {
                  if (_descController.text.isEmpty &&
                      _estabelecimentoController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content:
                          Text("Preencha a descrição ou estabelecimento!")),
                    );
                    return;
                  }

                  if (_valorController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Preencha o valor!")),
                    );
                    return;
                  }

                  try {
                    String valorTexto =
                    _valorController.text.replaceAll(',', '.');
                    double valorFinal = double.parse(valorTexto);

                    String descricao = _descController.text.isNotEmpty
                        ? _descController.text
                        : _estabelecimentoController.text;

                    final t = Transacao(
                      descricao: descricao,
                      valor: valorFinal,
                      tipo: _tipoSelecionado,
                      data: _dataSelecionada.toIso8601String(),
                      latitude: _latitude,
                      longitude: _longitude,
                      estabelecimento: _estabelecimentoController.text.isNotEmpty
                          ? _estabelecimentoController.text
                          : null,
                    );

                    await DatabaseHelper.instance.insert(t);

                    if (context.mounted) Navigator.pop(context);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("Erro: Valor numérico inválido!")),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.save),
                label: const Text("SALVAR TRANSAÇÃO",
                    style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
