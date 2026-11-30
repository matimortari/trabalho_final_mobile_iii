import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../models/product_info.dart';
import '../providers/product_provider.dart';
import '../services/open_food_facts_service.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import 'barcode_scanner_screen.dart';

const _gap = SizedBox(height: 16);

InputDecoration _decoration(String label) =>
    InputDecoration(labelText: label, border: const OutlineInputBorder());

String? _optionalNumber(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  final n = parseDecimal(value);
  return n == null || n < 0 ? 'Valor inválido' : null;
}

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product});

  final Product? product;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _barcode = TextEditingController(text: widget.product?.barcode);
  late final _quantity = TextEditingController(
    text: (widget.product?.quantity ?? 0) > 0 ? formatQuantity(widget.product!.quantity) : '',
  );
  late final _min = TextEditingController(
    text: (widget.product?.minQuantity ?? 0) > 0 ? formatQuantity(widget.product!.minQuantity) : '',
  );
  late final _cost = TextEditingController(
    text: (widget.product?.costCents ?? 0) > 0 ? formatCents(widget.product!.costCents) : '',
  );
  late String _category =
      categories.contains(widget.product?.category) ? widget.product!.category : categories.first;
  late String _unit = units.contains(widget.product?.unit) ? widget.product!.unit : units.first;
  late DateTime? _expiresAt = widget.product?.expiresAt;
  bool _saving = false;
  bool _looking = false;

  bool get _editing => widget.product?.id != null;

  @override
  void dispose() {
    _name.dispose();
    _barcode.dispose();
    _quantity.dispose();
    _min.dispose();
    _cost.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiresAt ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) setState(() => _expiresAt = picked);
  }

  Future<void> _lookup() async {
    final messenger = ScaffoldMessenger.of(context);
    final service = context.read<OpenFoodFactsService>();
    FocusScope.of(context).unfocus();
    setState(() => _looking = true);
    ProductInfo? info;
    String? error;
    try {
      info = await service.findByBarcode(_barcode.text.trim());
    } on LookupException catch (e) {
      error = e.message;
    }
    if (!mounted) return;
    setState(() => _looking = false);
    final found = info;
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    } else if (found == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Produto não encontrado na base. Preencha manualmente.')),
      );
    } else if (_name.text.trim().isEmpty) {
      _name.text = found.name;
      messenger.showSnackBar(SnackBar(content: Text('Encontrado: ${found.label}')));
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Encontrado: ${found.label}'),
          action: SnackBarAction(label: 'Usar nome', onPressed: () => _name.text = found.name),
        ),
      );
    }
  }

  Future<void> _scan() async {
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );
    if (code == null || !mounted) return;
    _barcode.text = code;
    await _lookup();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<ProductProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final barcode = _barcode.text.trim();
    final product = Product(
      id: widget.product?.id,
      name: _name.text.trim(),
      barcode: barcode.isEmpty ? null : barcode,
      category: _category,
      unit: _unit,
      quantity: _editing ? widget.product!.quantity : parseDecimal(_quantity.text) ?? 0,
      minQuantity: parseDecimal(_min.text) ?? 0,
      costCents: parseCents(_cost.text) ?? 0,
      expiresAt: _expiresAt,
      createdAt: widget.product?.createdAt ?? DateTime.now(),
    );
    setState(() => _saving = true);
    final error = await provider.save(product);
    if (error == null) {
      navigator.pop();
    } else {
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Editar produto' : 'Novo produto')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _decoration('Nome *'),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Informe o nome' : null,
                ),
                _gap,
                TextFormField(
                  controller: _barcode,
                  keyboardType: TextInputType.number,
                  decoration: _decoration('Código de barras (opcional)').copyWith(
                    suffixIcon: _looking
                        ? const Padding(
                            padding: EdgeInsets.all(14),
                            child: SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.qr_code_scanner),
                                tooltip: 'Escanear código de barras',
                                onPressed: _scan,
                              ),
                              IconButton(
                                icon: const Icon(Icons.search),
                                tooltip: 'Buscar dados do produto',
                                onPressed: _lookup,
                              ),
                            ],
                          ),
                  ),
                ),
                _gap,
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: _category,
                        isExpanded: true,
                        decoration: _decoration('Categoria'),
                        items: [for (final c in categories) DropdownMenuItem(value: c, child: Text(c))],
                        onChanged: (v) => _category = v ?? _category,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _unit,
                        isExpanded: true,
                        decoration: _decoration('Unidade'),
                        items: [for (final u in units) DropdownMenuItem(value: u, child: Text(u))],
                        onChanged: (v) => _unit = v ?? _unit,
                      ),
                    ),
                  ],
                ),
                _gap,
                if (!_editing) ...[
                  TextFormField(
                    controller: _quantity,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: _decoration('Quantidade inicial'),
                    validator: _optionalNumber,
                  ),
                  _gap,
                ],
                TextFormField(
                  controller: _min,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: _decoration('Estoque mínimo'),
                  validator: _optionalNumber,
                ),
                _gap,
                TextFormField(
                  controller: _cost,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: _decoration('Custo unitário (R\$)'),
                  validator: _optionalNumber,
                ),
                _gap,
                ListTile(
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: Theme.of(context).colorScheme.outline),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  leading: const Icon(Icons.event_outlined),
                  title: Text(_expiresAt == null ? 'Validade (opcional)' : 'Validade: ${formatDate(_expiresAt!)}'),
                  trailing: _expiresAt == null
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          tooltip: 'Remover validade',
                          onPressed: () => setState(() => _expiresAt = null),
                        ),
                  onTap: _pickDate,
                ),
                _gap,
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Salvando...' : 'Salvar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
