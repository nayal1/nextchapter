import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../providers/cart_provider.dart';
import '../providers/orders_provider.dart';
import '../theme/app_theme.dart';
import '../utils/form_decoration.dart';
import '../utils/input_formatters.dart';
import '../widgets/app_bottom_nav.dart';
import 'success_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.items});

  final List<CartItem> items;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _numberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  bool _paying = false;

  double get _total =>
      widget.items.fold(0.0, (sum, item) => sum + item.total);

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if ((value ?? '').trim().length < 2) return 'Enter the name on the card';
    return null;
  }

  String? _validateNumber(String? value) {
    final digits = (value ?? '').replaceAll(' ', '');
    if (digits.isEmpty) return 'Enter the card number';
    if (digits.length != 16) return 'Card number must have 16 digits';
    return null;
  }

  String? _validateExpiry(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Enter MM/YY';

    final match = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(text);
    if (match == null) return 'Use the MM/YY format';

    final month = int.parse(match.group(1)!);
    final year = 2000 + int.parse(match.group(2)!);
    if (month < 1 || month > 12) return 'Invalid month';

    final now = DateTime.now();
    final expired =
        year < now.year || (year == now.year && month < now.month);
    if (expired) return 'This card has expired';
    return null;
  }

  String? _validateCvv(String? value) {
    if ((value ?? '').length != 3) return '3 digits';
    return null;
  }

  Future<void> _pay() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _paying = true);

    final orders = context.read<OrdersProvider>();
    final cart = context.read<CartProvider>();
    final navigator = Navigator.of(context);

    await Future<void>.delayed(const Duration(milliseconds: 1200));

    final order = await orders.placeOrder(widget.items);
    cart.removeMany(widget.items.map((item) => item.id));

    if (!mounted) return;
    navigator.pushReplacement(
      MaterialPageRoute(builder: (_) => SuccessScreen(order: order)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Card(
              margin: EdgeInsets.zero,
              color: c.surface,
              surfaceTintColor: Colors.transparent,
              elevation: 2,
              shadowColor: c.shadow,
              shape: AppTheme.cardShape,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order summary', style: text.titleMedium),
                    const SizedBox(height: 12),
                    for (final item in widget.items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                item.quantity > 1
                                    ? '${item.title} × ${item.quantity}'
                                    : item.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodyMedium,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '\$${item.total.toStringAsFixed(2)}',
                              style: text.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    Divider(color: c.border),
                    Row(
                      children: [
                        Expanded(child: Text('Total', style: text.titleMedium)),
                        Text(
                          '\$${_total.toStringAsFixed(2)}',
                          style: text.titleMedium?.copyWith(color: c.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Card details', style: text.titleMedium),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              style: text.bodyMedium,
              validator: _validateName,
              decoration: appInputDecoration(
                context,
                'Name on card',
                Icons.person_outline,
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _numberController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [CardNumberFormatter()],
              style: text.bodyMedium,
              validator: _validateNumber,
              decoration: appInputDecoration(
                context,
                'Card number',
                Icons.credit_card,
                hint: '1234 5678 9012 3456',
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _expiryController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [ExpiryFormatter()],
                    style: text.bodyMedium,
                    validator: _validateExpiry,
                    decoration: appInputDecoration(
                      context,
                      'Expiry',
                      Icons.event_outlined,
                      hint: 'MM/YY',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _cvvController,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
                    style: text.bodyMedium,
                    validator: _validateCvv,
                    decoration: appInputDecoration(
                      context,
                      'CVV',
                      Icons.lock_outline,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.shield_outlined, size: 16, color: c.muted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Demo payment: nothing is charged and card details '
                    'are not stored.',
                    style: text.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _paying ? null : _pay,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
              ),
              child: _paying
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: c.onPrimary,
                      ),
                    )
                  : Text('Pay \$${_total.toStringAsFixed(2)}'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}