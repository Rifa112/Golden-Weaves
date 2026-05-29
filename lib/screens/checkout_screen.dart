import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/colors.dart';
import '../services/cart_service.dart';
import '../services/order_service.dart';

class CheckoutScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  final int subTotal;
  final int total;

  const CheckoutScreen({
    super.key,
    required this.cartItems,
    required this.subTotal,
    required this.total,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int selectedPayment = 0;
  bool _isPlacing = false;

  final Color boxColor = const Color(0xFF1A1A5A);
  final Color teal = const Color(0xFF2EC4B6);

  final _nameController = TextEditingController();
  final _address1Controller = TextEditingController();
  final _address2Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _zipController = TextEditingController();
  final _phoneController = TextEditingController();

  final Map<String, bool> _fieldErrors = {};

  static const _paymentLabels = [
    'Cash On Delivery',
    'Credit / Debit Card',
    'Bank Payment',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _address1Controller.dispose();
    _address2Controller.dispose();
    _cityController.dispose();
    _zipController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  bool _validate() {
    final errors = <String, bool>{};
    if (_nameController.text.trim().isEmpty) errors['name'] = true;
    if (_address1Controller.text.trim().isEmpty) errors['address1'] = true;
    if (_cityController.text.trim().isEmpty) errors['city'] = true;
    if (_zipController.text.trim().isEmpty) errors['zip'] = true;
    if (_phoneController.text.trim().isEmpty) errors['phone'] = true;
    setState(() => _fieldErrors.addAll(errors));
    return errors.isEmpty;
  }

  Future<void> _placeOrder() async {
    if (!_validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill in all required fields."),
          backgroundColor: Colors.redAccent,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() => _isPlacing = true);

    final orderService = Provider.of<OrderService>(context, listen: false);
    final cartService = Provider.of<CartService>(context, listen: false);

    final error = await orderService.placeOrder(
      items: widget.cartItems,
      fullName: _nameController.text.trim(),
      address: '${_address1Controller.text.trim()} ${_address2Controller.text.trim()}'.trim(),
      city: _cityController.text.trim(),
      zip: _zipController.text.trim(),
      phone: _phoneController.text.trim(),
      paymentMethod: _paymentLabels[selectedPayment],
      totalAmount: widget.total,
    );

    if (!mounted) return;

    if (error != null) {
      setState(() => _isPlacing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.redAccent),
      );
      return;
    }

    // Clear the Firestore cart
    await cartService.clearCart();

    if (!mounted) return;
    setState(() => _isPlacing = false);
    _showSuccessPopUp();
  }

  void _showSuccessPopUp() {
    final overlayState = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 50,
        left: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF2EC4B6),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Colors.white, size: 24),
                  SizedBox(width: 12),
                  Text(
                    "Order Placed Successfully!",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    overlayState.insert(overlayEntry);

    Future.delayed(const Duration(milliseconds: 2500), () {
      overlayEntry.remove();
      // Pop both checkout and cart screens back to main
      Navigator.of(context).popUntil((route) => route.isFirst);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "CHECKOUT",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              /// FORM
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0A3C),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Shipping Address",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 10),
                    inputField("Full Name", _nameController, key: 'name'),
                    inputField("Address Line 1", _address1Controller, key: 'address1'),
                    inputField("Address Line 2 (Optional)", _address2Controller),
                    Row(
                      children: [
                        Expanded(child: inputField("City", _cityController, key: 'city')),
                        const SizedBox(width: 10),
                        Expanded(child: inputField("Zip Code", _zipController, key: 'zip')),
                      ],
                    ),
                    inputField("Phone Number", _phoneController, key: 'phone', keyboardType: TextInputType.phone),
                  ],
                ),
              ),

              /// PAYMENT
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0A3C),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Payment Method",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 10),
                    paymentOption("Cash On Delivery", 0),
                    paymentOption("Credit / Debit Card", 1),
                    paymentOption("Bank Payment", 2),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              /// SUMMARY (real values from cart)
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0A3C),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  children: [
                    summaryRow("SUB TOTAL", "\$${widget.subTotal}"),
                    summaryRow("SHIPPING", "\$110"),
                    summaryRow("DISCOUNT", "\$40"),
                    const Divider(color: Colors.white24, height: 20),
                    summaryRow("TOTAL", "\$${widget.total}", isBold: true),
                  ],
                ),
              ),

              /// PAY BUTTON
              GestureDetector(
                onTap: _isPlacing ? null : _placeOrder,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
                  height: 55,
                  decoration: BoxDecoration(
                    color: _isPlacing ? teal.withOpacity(0.5) : teal,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: teal.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Center(
                    child: _isPlacing
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text(
                            "PLACE ORDER",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget inputField(
    String hint,
    TextEditingController controller, {
    String? key,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final hasError = key != null && (_fieldErrors[key] ?? false);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      height: 50,
      decoration: BoxDecoration(
        color: boxColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: hasError ? Colors.redAccent : Colors.transparent),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
        onChanged: (_) {
          if (hasError) setState(() => _fieldErrors.remove(key));
        },
        decoration: InputDecoration(
          hintText: hasError ? "$hint *required" : hint,
          hintStyle: TextStyle(
            color: hasError ? Colors.redAccent.withOpacity(0.8) : Colors.white38,
            fontSize: 13,
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget paymentOption(String title, int value) {
    final isSelected = selectedPayment == value;
    return GestureDetector(
      onTap: () => setState(() => selectedPayment = value),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 15),
        height: 50,
        decoration: BoxDecoration(
          color: boxColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? teal.withOpacity(0.5) : Colors.transparent),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 13)),
            Icon(
              isSelected ? Icons.check_circle : Icons.radio_button_off,
              color: isSelected ? teal : Colors.white24,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget summaryRow(String title, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white70,
              fontSize: isBold ? 15 : 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: isBold ? 17 : 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
