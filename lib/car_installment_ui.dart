import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    String newText = newValue.text.replaceAll(',', '');

    if (int.tryParse(newText) == null) {
      return oldValue;
    }

    String formatted = _formatWithComma(newText);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  String _formatWithComma(String value) {
    if (value.isEmpty) return '';

    String reversed = value.split('').reversed.join('');
    String withComma = '';

    for (int i = 0; i < reversed.length; i++) {
      if (i > 0 && i % 3 == 0) {
        withComma += ',';
      }
      withComma += reversed[i];
    }

    return withComma.split('').reversed.join('');
  }
}

class CarInstallmentUi extends StatefulWidget {
  const CarInstallmentUi({super.key});

  @override
  State<CarInstallmentUi> createState() => _CarInstallmentUiState();
}

class _CarInstallmentUiState extends State<CarInstallmentUi> {
  final TextEditingController _carPriceController = TextEditingController();
  final TextEditingController _interestRateController = TextEditingController();

  double _carPrice = 0.0;
  int _downPaymentPercent = 10;
  String _duration = '24 เดือน';
  double _interestRate = 0.0;
  double _monthlyPayment = 0.0;

  @override
  void dispose() {
    _carPriceController.dispose();
    _interestRateController.dispose();
    super.dispose();
  }

  void _calculateMonthlyPayment() {
    // Debug: แสดงค่าตัวแปรทั้งหมด
    print('🔍 DEBUG - ราคารถ: $_carPrice');
    print('🔍 DEBUG - ดาวน์: $_downPaymentPercent%');
    print('🔍 DEBUG - ระยะเวลา: $_duration');
    print('🔍 DEBUG - อัตราดอกเบี้ย: $_interestRate');
    print('🔍 DEBUG - TextField ราคารถ: ${_carPriceController.text}');
    print('🔍 DEBUG - TextField ดอกเบี้ย: ${_interestRateController.text}');

    if (_carPrice <= 0) {
      print('❌ ERROR - ราคารถ <= 0');
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('แจ้งเตือน'),
          content: Text(
            'กรุณาป้อนราคารถให้ครบถ้วน\n\nDebug Info:\nราคารถ: $_carPrice\nTextField: ${_carPriceController.text}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('ตกลง'),
            ),
          ],
        ),
      );
      return;
    }

    print('✅ PASS - เริ่มคำนวณ');

    int months = int.parse(_duration.split(' ')[0]);

    setState(() {
      double loanAmount = _carPrice - (_carPrice * _downPaymentPercent / 100);

      double totalInterest = (loanAmount * _interestRate / 100) * (months / 12);

      _monthlyPayment = (loanAmount + totalInterest) / months;
    });
  }

  void _resetForm() {
    setState(() {
      _carPrice = 0.0;
      _downPaymentPercent = 10;
      _duration = '24 เดือน';
      _interestRate = 0.0;
      _monthlyPayment = 0.0;
      _carPriceController.clear();
      _interestRateController.clear();
    });
  }

  String _formatNumber(double value) {
    return value.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'^(\d+)(.\d{2})'),
      (match) {
        String intPart = match.group(1) ?? '0';
        String decimalPart = match.group(2) ?? '00';
        intPart = intPart.replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+$)'),
          (m) => ',',
        );
        return intPart + decimalPart;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF4CAF50),
        title: const Text(
          'CI Calculator',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'คำนวณค่างวดรถ',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF4CAF50), width: 3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/images/car.jpg',
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 180,
                        color: Colors.grey[300],
                        child: const Icon(Icons.directions_car, size: 60),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'ราคารถ (บาท)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _carPriceController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  ThousandsSeparatorInputFormatter(),
                ],
                onChanged: (value) {
                  String cleanValue = value.replaceAll(',', '');
                  _carPrice = double.tryParse(cleanValue) ?? 0.0;
                  print('💰 ราคารถอัพเดท: $_carPrice (จาก: $value)');
                },
                decoration: InputDecoration(
                  hintText: '0',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'จำนวนเงินดาวน์ (%)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [10, 20, 30, 40, 50].map((value) {
                  return Expanded(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Radio<int>(
                          value: value,
                          groupValue: _downPaymentPercent,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _downPaymentPercent = val);
                            }
                          },
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                        Text('$value'),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'ระยะเวลาผ่อน (เดือน)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _duration,
                items: const [
                  DropdownMenuItem(value: '24 เดือน', child: Text('24 เดือน')),
                  DropdownMenuItem(value: '36 เดือน', child: Text('36 เดือน')),
                  DropdownMenuItem(value: '48 เดือน', child: Text('48 เดือน')),
                  DropdownMenuItem(value: '60 เดือน', child: Text('60 เดือน')),
                  DropdownMenuItem(value: '72 เดือน', child: Text('72 เดือน')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _duration = value);
                  }
                },
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'อัตราดอกเบี้ย (%/ปี)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _interestRateController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (value) {
                  _interestRate = double.tryParse(value) ?? 0.0;
                },
                decoration: InputDecoration(
                  hintText: '0.00',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _calculateMonthlyPayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text(
                        'คำนวณ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _resetForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF5722),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text(
                        'ยกเลิก',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  border: Border.all(color: const Color(0xFF4CAF50), width: 2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    const Text(
                      'ค่างวดรถต่อเดือนเป็นเงิน',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _formatNumber(_monthlyPayment),
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFF5722),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'บาทต่อเดือน',
                      style: TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
