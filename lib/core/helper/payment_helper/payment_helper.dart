import 'package:flutter/material.dart';
import 'package:myfatoorah_flutter/myfatoorah_flutter.dart';

class PaymentHelper {
  String? savedInvoiceId;
  String? savedPaymentId;

  /// 1) تهيئة الـ SDK
  static void init({required String apiKey, bool isLive = false}) {
    MFSDK.init(
      apiKey,
      MFCountry.KUWAIT,
      isLive ? MFEnvironment.LIVE : MFEnvironment.TEST,
    );
  }

  /// 2) تعديل شكل واجهة الدفع (اختياري)
  static void setUpActionBar() {
    MFSDK.setUpActionBar(
      toolBarTitle: 'My Store',
      toolBarTitleColor: '#FFFFFF',
      toolBarBackgroundColor: '#000000',
      isShowToolBar: true,
    );
  }

  /// 3) جلب طرق الدفع
  Future<List<MFPaymentMethod>> getPaymentMethodsSimple(double amount) async {
    MFInitiatePaymentRequest request = MFInitiatePaymentRequest(
      invoiceAmount: amount,
      currencyIso: MFCurrencyISO.KUWAIT_KWD,
    );

    try {
      var response = await MFSDK.initiatePayment(request, MFLanguage.ENGLISH);
      debugPrint("Payment Methods Response: ${response.toJson()}");

      // ✅ استخدم whereType للفلترة الآمنة
      return (response.paymentMethods ?? [])
          .whereType<MFPaymentMethod>()
          .toList();
    } catch (e) {
      debugPrint("Error getting payment methods: $e");
      return [];
    }
  }


  /// 4) تنفيذ الدفع
  Future<void> executePayment(double amount, int paymentMethodId) async {
    MFExecutePaymentRequest request = MFExecutePaymentRequest(
      invoiceValue: amount,
    );
    request.paymentMethodId = paymentMethodId;

    try {
      await MFSDK.executePayment(
        request,
        MFLanguage.ENGLISH,
            (invoiceId) {
          savedInvoiceId = invoiceId;
          debugPrint("Invoice ID: $invoiceId");
        },
      );
    } catch (e) {
      debugPrint("Payment execution error: $e");
    }
  }

  /// 5) تنفيذ الدفع والتحقق مباشرة
  Future<void> executePaymentAndVerify(
      double amount, int paymentMethodId) async {
    await executePayment(amount, paymentMethodId);
    if (savedInvoiceId != null) {
      await getPaymentStatusByInvoiceId(savedInvoiceId!);
    }
  }

  /// 6) التحقق من الدفع بـ invoiceId
  Future getPaymentStatusByInvoiceId(String invoiceId) async {
    MFGetPaymentStatusRequest request = MFGetPaymentStatusRequest(
      key: invoiceId,
      keyType: MFKeyType.INVOICEID,
    );

    try {
      var response =
      await MFSDK.getPaymentStatus(request, MFLanguage.ENGLISH);
      debugPrint("Payment Status: ${response.toJson()}");

      if (response.invoiceStatus?.toLowerCase() == "paid") {
        debugPrint("✅ Payment successful");
      } else {
        debugPrint("❌ Payment not completed");
      }
    } catch (e) {
      debugPrint("Error checking status: $e");
    }
  }

  /// 7) التحقق من الدفع بـ paymentId
  Future<void> getPaymentStatusByPaymentId(String paymentId) async {
    MFGetPaymentStatusRequest request = MFGetPaymentStatusRequest(
      key: paymentId,
      keyType: MFKeyType.PAYMENTID,
    );

    try {
      var response =
      await MFSDK.getPaymentStatus(request, MFLanguage.ENGLISH);
      debugPrint("Payment Status: ${response.toJson()}");
    } catch (e) {
      debugPrint("Error checking status: $e");
    }
  }
}

//🔹 الفانكشنز اللي لازم تكون موجودة
// init → تهيئة الـ SDK .
//
// setUpActionBar → تعديل واجهة الدفع .
//
// getPaymentMethods → نفس فكرة initiatePayment لكن ترجع قائمة طرق الدفع والـ IDs بتاعتها.
//
// executePayment → تنفيذ الدفع
//
// executePaymentAndVerify → تعمل الدفع وبعده على طول تتحقق من الحالة.
//
// getPaymentStatusByInvoiceId → تتحقق من الدفع لو معاك invoiceId.
//
// getPaymentStatusByPaymentId → تتحقق لو معاك paymentId (ده بيرجع من بعض أنواع الدفع).
//
