import 'package:flutter/material.dart';
import 'package:myfatoorah_flutter/MFModels.dart';
import 'package:payment_integration/core/helper/payment_helper/api_key.dart';
import '../../../core/helper/payment_helper/payment_helper.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final PaymentHelper _paymentHelper = PaymentHelper();

  bool _isLoading = false;
  String _statusMessage = '';
  List<MFPaymentMethod> _paymentMethods = [];
  int? _selectedMethodId;

  @override
  void initState() {
    super.initState();
    _initializePaymentSDK();
  }

  void _initializePaymentSDK() {
    PaymentHelper.init(
      apiKey: ApiKey.myFatourah,
      isLive: false,
    );
    PaymentHelper.setUpActionBar();
  }

  Future<void> _fetchPaymentMethods() async {
    _setLoading(true);
    try {
      final methods = await _paymentHelper.getPaymentMethodsSimple(5.0);
      setState(() {
        _paymentMethods = methods;
      });
    } catch (e) {
      _setStatusMessage("❌ فشل في جلب طرق الدفع: $e");
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _startPayment() async {
    if (_selectedMethodId == null) {
      _setStatusMessage("⚠ اختر طريقة دفع أولا");
      return;
    }
    _setLoading(true);
    try {
      await _paymentHelper.executePayment(5.0, _selectedMethodId!);
      _setStatusMessage("✅ تم فتح شاشة الدفع");
    } catch (e) {
      _setStatusMessage("❌ فشل تنفيذ الدفع: $e");
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _verifyPaymentStatus() async {
    final invoiceId = _paymentHelper.savedInvoiceId;
    if (invoiceId == null) {
      _setStatusMessage("⚠ لا يوجد Invoice ID محفوظ");
      return;
    }
    _setLoading(true);
    try {
      await _paymentHelper.getPaymentStatusByInvoiceId(invoiceId);
    } catch (e) {
      _setStatusMessage("❌ فشل التحقق من الدفع: $e");
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) => setState(() => _isLoading = value);

  void _setStatusMessage(String message) =>
      setState(() => _statusMessage = message);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(title: const Text("💳 MyFatoorah Payment")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            children: [
              ElevatedButton(
                onPressed: _isLoading ? null : _fetchPaymentMethods,
                child: const Text("1️⃣ Get Payment Methods"),
              ),
              const SizedBox(height: 10),
              if (_paymentMethods.isNotEmpty)
                _buildPaymentMethodsList(),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _isLoading ? null : _startPayment,
                child: const Text("2️⃣ Execute Payment"),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _isLoading ? null : _verifyPaymentStatus,
                child: const Text("3️⃣ Check Payment Status"),
              ),
              const SizedBox(height: 20),
              if (_isLoading) const CircularProgressIndicator(),
              if (_statusMessage.isNotEmpty) Text(_statusMessage),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("اختر طريقة الدفع:"),
        ..._paymentMethods.map((method) {
          final id = method.paymentMethodId ?? 0;
          final name = method.paymentMethodEn ?? "Method $id";
          return RadioListTile<int>(
            title: Text(name),
            value: id,
            groupValue: _selectedMethodId,
            onChanged: (val) {
              setState(() => _selectedMethodId = val);
            },
          );
        }),
      ],
    );
  }
}
