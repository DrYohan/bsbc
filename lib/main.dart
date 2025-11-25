import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/animation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:excel/excel.dart';

void main() => runApp(const BadmintonClubApp());

class BadmintonClubApp extends StatelessWidget {
  const BadmintonClubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Blue Star Badminton Club',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0066CC),
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: const RootShell(),
    );
  }
}

// ------------------------- CONSTANTS -------------------------
const List<String> kMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<int> kYears = [2023, 2024, 2025, 2026, 2027];

// ------------------------- ANIMATIONS -------------------------
class ShuttlecockAnimation extends StatefulWidget {
  final double size;
  const ShuttlecockAnimation({super.key, this.size = 100});

  @override
  State<ShuttlecockAnimation> createState() => _ShuttlecockAnimationState();
}

class _ShuttlecockAnimationState extends State<ShuttlecockAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);

    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(_animation.value * 2 * math.pi),
          child: Icon(
            Icons.sports_tennis,
            size: widget.size,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.7),
          ),
        );
      },
    );
  }
}

class BouncingButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onPressed;
  const BouncingButton({
    super.key,
    required this.child,
    required this.onPressed,
  });

  @override
  State<BouncingButton> createState() => _BouncingButtonState();
}

class AddPlayerPage extends StatefulWidget {
  final ClubData data;
  final Player? player;
  const AddPlayerPage({super.key, required this.data, this.player});

  @override
  State<AddPlayerPage> createState() => _AddPlayerPageState();
}

class PaymentsPage extends StatefulWidget {
  final ClubData data;
  const PaymentsPage({super.key, required this.data});

  @override
  State<PaymentsPage> createState() => _PaymentsPageState();
}

class _PaymentsPageState extends State<PaymentsPage> {
  final Map<String, TextEditingController> _controllers = {};
  String _currentMonth = '';
  int _currentYear = 0;

  @override
  void initState() {
    super.initState();
    _currentMonth = widget.data.selectedMonth;
    _currentYear = widget.data.selectedYear;
    _initializeControllers();
    widget.data.addListener(_onDataChanged);
  }

  @override
  void dispose() {
    widget.data.removeListener(_onDataChanged);
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onDataChanged() {
    if (_currentMonth != widget.data.selectedMonth ||
        _currentYear != widget.data.selectedYear) {
      _currentMonth = widget.data.selectedMonth;
      _currentYear = widget.data.selectedYear;
      _clearControllers();
    }
    _initializeControllers();
  }

  void _clearControllers() {
    for (var controller in _controllers.values) {
      controller.clear();
    }
  }

  void _initializeControllers() {
    for (final player in widget.data.players) {
      final yearPayments = player.payments[widget.data.selectedYear.toString()];
      final amount = yearPayments != null
          ? yearPayments[widget.data.selectedMonth] ?? 0.0
          : 0.0;

      if (!_controllers.containsKey(player.name)) {
        _controllers[player.name] = TextEditingController();
      }
      _controllers[player.name]!.text = amount > 0
          ? amount.toStringAsFixed(0)
          : '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.data,
      builder: (_, __) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MonthYearSelector(data: widget.data),
            const SizedBox(height: 20),
            const Text(
              'Enter Player Payments',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                itemCount: widget.data.players.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, index) {
                  final player = widget.data.players[index];
                  return _PaymentInputField(
                    player: player,
                    data: widget.data,
                    controller:
                        _controllers[player.name] ?? TextEditingController(),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Total Revenue for ${widget.data.selectedMonth} ${widget.data.selectedYear}:',
                      style: const TextStyle(
                        color: Color(0xFF475569),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    'Rs. ${widget.data.totalRevenueFor(widget.data.selectedMonth, widget.data.selectedYear).toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF0066CC),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentInputField extends StatefulWidget {
  final Player player;
  final ClubData data;
  final TextEditingController controller;

  const _PaymentInputField({
    required this.player,
    required this.data,
    required this.controller,
  });

  @override
  State<_PaymentInputField> createState() => _PaymentInputFieldState();
}

class _PaymentInputFieldState extends State<_PaymentInputField> {
  bool _showNumberPad = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFE6F7FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.person,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            title: Text(widget.player.name),
            trailing: SizedBox(
              width: 120,
              child: TextField(
                controller: widget.controller,
                textAlign: TextAlign.right,
                keyboardType: TextInputType.none,
                style: const TextStyle(fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  hintText: '0',
                  hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  suffixText: 'Rs.',
                  suffixStyle: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
                onTap: () {
                  setState(() {
                    _showNumberPad = true;
                  });
                },
              ),
            ),
          ),
        ),
        if (_showNumberPad)
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: NumberPad(
              controller: widget.controller,
              onDone: () {
                setState(() {
                  _showNumberPad = false;
                });
                final amount = double.tryParse(widget.controller.text) ?? 0.0;
                widget.data.setPayment(widget.player, amount);
              },
            ),
          ),
      ],
    );
  }
}

class NumberPad extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onDone;

  const NumberPad({super.key, required this.controller, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          childAspectRatio: 1.5,
          children: [
            for (int i = 1; i <= 9; i++)
              _NumberButton(
                number: i.toString(),
                onPressed: () {
                  controller.text += i.toString();
                },
              ),
            _NumberButton(
              number: '0',
              onPressed: () {
                controller.text += '0';
              },
            ),
            _NumberButton(
              number: '⌫',
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  controller.text = controller.text.substring(
                    0,
                    controller.text.length - 1,
                  );
                }
              },
            ),
            _NumberButton(
              number: '✓',
              onPressed: onDone,
              backgroundColor: Colors.green,
            ),
          ],
        ),
      ],
    );
  }
}

class _NumberButton extends StatelessWidget {
  final String number;
  final VoidCallback onPressed;
  final Color? backgroundColor;

  const _NumberButton({
    required this.number,
    required this.onPressed,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Material(
        color: backgroundColor ?? Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: Colors.grey.shade300),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: Center(
            child: Text(
              number,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: backgroundColor != null ? Colors.white : Colors.black,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddPlayerPageState extends State<AddPlayerPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.player != null) {
      _nameController.text = widget.player!.name;
      _phoneController.text = widget.player!.phoneNumber;
      _addressController.text = widget.player!.address;
      _descriptionController.text = widget.player!.description;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.player == null ? 'Add Player' : 'Edit Player'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Player Name *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter player name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              BouncingButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    if (widget.player == null) {
                      widget.data.addPlayer(
                        _nameController.text,
                        phoneNumber: _phoneController.text,
                        address: _addressController.text,
                        description: _descriptionController.text,
                      );
                    } else {
                      // For editing existing player
                      widget.player!.name = _nameController.text;
                      widget.player!.phoneNumber = _phoneController.text;
                      widget.player!.address = _addressController.text;
                      widget.player!.description = _descriptionController.text;
                      widget.data.notifyListeners();
                    }

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          widget.player == null
                              ? 'Player added successfully'
                              : 'Player updated successfully',
                        ),
                      ),
                    );
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0066CC), Color(0xFF004D99)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.player == null ? 'Add Player' : 'Update Player',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BouncingButtonState extends State<BouncingButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTap() {
    _controller.forward().then((_) => _controller.reverse());
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _animation,
      child: GestureDetector(onTap: _onTap, child: widget.child),
    );
  }
}

// ------------------------- MODELS -------------------------
class Player {
  String name;
  String phoneNumber;
  String address;
  String description;
  final Map<String, Map<String, double>> payments; // year -> month -> amount

  Player({
    required this.name,
    this.phoneNumber = '',
    this.address = '',
    this.description = '',
    Map<String, Map<String, double>>? payments,
  }) : payments = payments ?? {};
}

class ClubData extends ChangeNotifier {
  List<Player> players = [];
  final Map<String, Map<String, Map<String, double>>> expenses = {
    for (final year in kYears.map((y) => y.toString()))
      year: {
        for (final m in kMonths)
          m: {'Shuttles': 0.0, 'Court hire': 0.0, 'Other expenses': 0.0},
      },
  };

  String selectedMonth = _initialMonth();
  int selectedYear = DateTime.now().year;

  static String _initialMonth() {
    final now = DateTime.now();
    return kMonths[now.month - 1];
  }

  void setMonth(String m) {
    selectedMonth = m;
    notifyListeners();
  }

  void setYear(int year) {
    selectedYear = year;
    notifyListeners();
  }

  void addPlayer(
    String name, {
    String phoneNumber = '',
    String address = '',
    String description = '',
  }) {
    players.add(
      Player(
        name: name,
        phoneNumber: phoneNumber,
        address: address,
        description: description,
      ),
    );
    notifyListeners();
  }

  void removePlayer(Player player) {
    players.remove(player);
    notifyListeners();
  }

  void setPayment(Player p, double amount) {
    final yearStr = selectedYear.toString();
    if (!p.payments.containsKey(yearStr)) {
      p.payments[yearStr] = {};
    }
    p.payments[yearStr]![selectedMonth] = amount;
    notifyListeners();
  }

  void setExpense(String category, double amount) {
    expenses[selectedYear.toString()]![selectedMonth]![category] = amount;
    notifyListeners();
  }

  double totalRevenueFor(String month, int year) {
    return players.fold(0.0, (sum, p) {
      final yearPayments = p.payments[year.toString()];
      if (yearPayments == null) return sum;
      return sum + (yearPayments[month] ?? 0.0);
    });
  }

  double totalRevenueYear(int year) {
    return kMonths.fold(0.0, (sum, m) => sum + totalRevenueFor(m, year));
  }

  double totalExpensesFor(String month, int year) {
    final map = expenses[year.toString()]![month]!;
    return map.values.fold(0.0, (a, b) => a + b);
  }

  double totalExpensesYear(int year) {
    return kMonths.fold(0.0, (sum, m) => sum + totalExpensesFor(m, year));
  }

  double balanceFor(String month, int year) {
    final monthIndex = kMonths.indexOf(month);
    double previousBalance = 0.0;

    if (monthIndex > 0) {
      previousBalance = balanceFor(kMonths[monthIndex - 1], year);
    }

    return totalRevenueFor(month, year) -
        totalExpensesFor(month, year) +
        previousBalance;
  }

  // ----------------- IMPORT -----------------
  Future<void> importExcel() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
      );

      if (result != null) {
        File file = File(result.files.single.path!);
        var bytes = file.readAsBytesSync();
        var excel = Excel.decodeBytes(bytes);

        for (var table in excel.tables.keys) {
          var sheet = excel.tables[table]!;

          // Clear existing data
          players.clear();

          // Find player data rows
          for (var row in sheet.rows) {
            if (row.isNotEmpty &&
                row[1] != null &&
                row[1]!.value.toString().isNotEmpty) {
              String playerName = row[1]!.value.toString();

              // Skip header rows
              if (playerName == 'Name' || playerName == 'Total Revenue')
                continue;

              // Create new player
              Player player = Player(name: playerName);

              // Read payment data
              for (int i = 0; i < kMonths.length; i++) {
                if (i + 2 < row.length && row[i + 2] != null) {
                  double amount =
                      double.tryParse(row[i + 2]!.value.toString()) ?? 0.0;
                  if (amount > 0) {
                    if (!player.payments.containsKey(selectedYear.toString())) {
                      player.payments[selectedYear.toString()] = {};
                    }
                    player.payments[selectedYear.toString()]![kMonths[i]] =
                        amount;
                  }
                }
              }

              players.add(player);
            }
          }

          // Find expense data
          bool foundExpenses = false;
          for (var row in sheet.rows) {
            if (row.isNotEmpty && row[0] != null) {
              String cellValue = row[0]!.value.toString();

              if (cellValue == 'Expenses') {
                foundExpenses = true;
                continue;
              }

              if (foundExpenses) {
                if (cellValue == 'Shuttles' ||
                    cellValue == 'Court hire' ||
                    cellValue == 'Other expenses') {
                  for (int i = 0; i < kMonths.length; i++) {
                    if (i + 1 < row.length && row[i + 1] != null) {
                      double amount =
                          double.tryParse(row[i + 1]!.value.toString()) ?? 0.0;
                      expenses[selectedYear
                              .toString()]![kMonths[i]]![cellValue] =
                          amount;
                    }
                  }
                }

                if (cellValue == 'Total Expenses') break;
              }
            }
          }
        }

        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  // ----------------- EXPORT -----------------
  Future<String> exportExcel() async {
    final excel = Excel.createExcel();
    final sheet = excel['Sheet1'];

    // Title row
    sheet.appendRow([
      'Blue Star Badminton Club Financial Statement - $selectedYear',
    ]);
    sheet.appendRow(['']);

    // Header row - removed the empty first column
    sheet.appendRow(['Name', ...kMonths, 'Total']);

    // Player rows
    for (final p in players) {
      double total = 0;
      final row = [p.name]; // Start with player name directly

      for (final m in kMonths) {
        final yearPayments = p.payments[selectedYear.toString()];
        final v = yearPayments != null ? yearPayments[m] ?? 0.0 : 0.0;
        total += v;
        row.add(v.toStringAsFixed(0));
      }

      row.add(total.toStringAsFixed(0));
      sheet.appendRow(row);
    }

    // Total Revenue row - removed the empty first column
    final monthlyTotals = [
      for (final m in kMonths)
        totalRevenueFor(m, selectedYear).toStringAsFixed(0),
    ];
    final grandRevenue = totalRevenueYear(selectedYear).toStringAsFixed(0);

    sheet.appendRow(['Total Revenue', ...monthlyTotals, grandRevenue]);

    // Empty spacer
    sheet.appendRow(['']);

    // Expenses header
    sheet.appendRow(['Expenses']);
    sheet.appendRow(['']); // Added empty row after Expenses header

    // Expense rows
    for (final cat in ['Shuttles', 'Court hire', 'Other expenses']) {
      final row = [cat];
      double rowTotal = 0;

      for (final m in kMonths) {
        final v = expenses[selectedYear.toString()]![m]![cat] ?? 0.0;
        rowTotal += v;
        row.add(v.toStringAsFixed(0));
      }

      row.add(rowTotal.toStringAsFixed(0));
      sheet.appendRow(row);
    }

    // Total Expenses row
    final expMonthlyTotals = [
      for (final m in kMonths)
        totalExpensesFor(m, selectedYear).toStringAsFixed(0),
    ];
    final expGrand = totalExpensesYear(selectedYear).toStringAsFixed(0);

    sheet.appendRow(['Total Expenses', ...expMonthlyTotals, expGrand]);

    // Balance section
    sheet.appendRow(['']);
    sheet.appendRow(['Balance']);

    final balanceRow = [];
    for (final m in kMonths) {
      balanceRow.add(balanceFor(m, selectedYear).toStringAsFixed(0));
    }
    sheet.appendRow(balanceRow);

    final dir = await getApplicationDocumentsDirectory();
    final path =
        '${dir.path}/Blue_Star_Financial_Statement_${selectedYear}_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    final out = File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(excel.encode()!);

    return path;
  }

  Future<String> exportPDF() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              'Blue Star Badminton Club Financial Statement - $selectedYear',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 20),

          // Revenue Table
          pw.Text(
            'Revenue',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 10),
          pw.Table(
            border: pw.TableBorder.all(),
            children: [
              pw.TableRow(
                children: [
                  pw.Text(
                    'Name',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  ...kMonths.map(
                    (m) => pw.Text(
                      m,
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                  pw.Text(
                    'Total',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),
              ...players.map((p) {
                double total = 0;
                return pw.TableRow(
                  children: [
                    pw.Text(p.name),
                    ...kMonths.map((m) {
                      final yearPayments = p.payments[selectedYear.toString()];
                      final v = yearPayments != null
                          ? yearPayments[m] ?? 0.0
                          : 0.0;
                      total += v;
                      return pw.Text(v.toStringAsFixed(0));
                    }),
                    pw.Text(total.toStringAsFixed(0)),
                  ],
                );
              }),
              pw.TableRow(
                children: [
                  pw.Text(
                    'TOTAL REVENUE',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  ...kMonths.map(
                    (m) => pw.Text(
                      totalRevenueFor(m, selectedYear).toStringAsFixed(0),
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                  pw.Text(
                    totalRevenueYear(selectedYear).toStringAsFixed(0),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),

          pw.SizedBox(height: 20),

          // Expenses Table
          pw.Text(
            'Expenses',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 10),
          pw.Table(
            border: pw.TableBorder.all(),
            children: [
              pw.TableRow(
                children: [
                  pw.Text(
                    'Category',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  ...kMonths.map(
                    (m) => pw.Text(
                      m,
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                  pw.Text(
                    'Total',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),
              ...['Shuttles', 'Court hire', 'Other expenses'].map((cat) {
                double total = 0;
                return pw.TableRow(
                  children: [
                    pw.Text(cat),
                    ...kMonths.map((m) {
                      final v =
                          expenses[selectedYear.toString()]![m]![cat] ?? 0.0;
                      total += v;
                      return pw.Text(v.toStringAsFixed(0));
                    }),
                    pw.Text(total.toStringAsFixed(0)),
                  ],
                );
              }),
              pw.TableRow(
                children: [
                  pw.Text(
                    'TOTAL EXPENSES',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  ...kMonths.map(
                    (m) => pw.Text(
                      totalExpensesFor(m, selectedYear).toStringAsFixed(0),
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                  pw.Text(
                    totalExpensesYear(selectedYear).toStringAsFixed(0),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),

          pw.SizedBox(height: 20),

          // Balance
          pw.Text(
            'Balance',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 10),
          pw.Table(
            border: pw.TableBorder.all(),
            children: [
              pw.TableRow(
                children: [
                  pw.Text(
                    'Month',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(
                    'Balance',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),
              ...kMonths.map(
                (m) => pw.TableRow(
                  children: [
                    pw.Text(m),
                    pw.Text(
                      balanceFor(m, selectedYear).toStringAsFixed(0),
                      style: pw.TextStyle(
                        color: balanceFor(m, selectedYear) < 0
                            ? PdfColors.red
                            : PdfColors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final path =
        '${dir.path}/Blue_Star_Financial_Statement_${selectedYear}_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File(path);
    await file.writeAsBytes(await pdf.save());
    return path;
  }
}

// ------------------------- SHELL -------------------------
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  final ClubData data = ClubData();
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      PaymentsPage(data: data),
      PlayersPage(data: data),
      ExpensesPage(data: data),
      FinancialOverviewPage(data: data),
      ExportPage(data: data),
    ];

    return AnimatedBuilder(
      animation: data,
      builder: (_, __) => Scaffold(
        backgroundColor: const Color(0xFFF8FAFD),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Blue Star Badminton Club',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
        ),
        body: Stack(
          children: [
            // Background elements
            Positioned(
              top: -50,
              right: -50,
              child: ShuttlecockAnimation(size: 200),
            ),
            Positioned(
              bottom: -30,
              left: -30,
              child: Transform.rotate(
                angle: 0.5,
                child: const ShuttlecockAnimation(size: 150),
              ),
            ),
            pages[index],
          ],
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: NavigationBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedIndex: index,
            onDestinationSelected: (i) => setState(() => index = i),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.attach_money_outlined),
                selectedIcon: Icon(Icons.attach_money),
                label: 'Payments',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people),
                label: 'Players',
              ),

              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'Expenses',
              ),
              NavigationDestination(
                icon: Icon(Icons.analytics_outlined),
                selectedIcon: Icon(Icons.analytics),
                label: 'Overview',
              ),
              NavigationDestination(
                icon: Icon(Icons.share_outlined),
                selectedIcon: Icon(Icons.share),
                label: 'Export',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _showError(BuildContext context, String msg) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Error', style: TextStyle(fontWeight: FontWeight.bold)),
      content: Text(msg),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

// ------------------------- UI PAGES -------------------------
class MonthYearSelector extends StatelessWidget {
  final ClubData data;
  const MonthYearSelector({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.calendar_today, size: 20, color: Color(0xFF0066CC)),
          const SizedBox(width: 8),
          const Text('Month:', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          DropdownButton<String>(
            value: data.selectedMonth,
            items: kMonths
                .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                .toList(),
            onChanged: (v) => v == null ? null : data.setMonth(v),
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
            underline: const SizedBox(),
          ),
          const SizedBox(width: 16),
          const Text('Year:', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          DropdownButton<int>(
            value: data.selectedYear,
            items: kYears
                .map(
                  (y) => DropdownMenuItem(value: y, child: Text(y.toString())),
                )
                .toList(),
            onChanged: (v) => v == null ? null : data.setYear(v),
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
            underline: const SizedBox(),
          ),
        ],
      ),
    );
  }
}

class YearSelector extends StatelessWidget {
  final ClubData data;
  const YearSelector({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.calendar_today, size: 20, color: Color(0xFF0066CC)),
          const SizedBox(width: 8),
          const Text('Year:', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          DropdownButton<int>(
            value: data.selectedYear,
            items: kYears
                .map(
                  (y) => DropdownMenuItem(value: y, child: Text(y.toString())),
                )
                .toList(),
            onChanged: (v) => v == null ? null : data.setYear(v),
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
            underline: const SizedBox(),
          ),
        ],
      ),
    );
  }
}

class PlayersPage extends StatelessWidget {
  final ClubData data;
  const PlayersPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: data,
      builder: (_, __) => Scaffold(
        appBar: AppBar(
          title: const Text('Players List'),
          backgroundColor: Colors.white,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddPlayerPage(data: data),
                  ),
                );
              },
            ),
          ],
        ),
        body: Stack(
          children: [
            // Background elements
            Positioned(
              top: -30,
              right: -30,
              child: ShuttlecockAnimation(size: 150),
            ),
            Positioned(
              bottom: -20,
              left: -20,
              child: Transform.rotate(
                angle: 0.3,
                child: const ShuttlecockAnimation(size: 120),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      itemCount: data.players.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, index) {
                        final player = data.players[index];
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE6F7FF),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.person,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            title: Text(player.name),
                            subtitle: player.phoneNumber.isNotEmpty
                                ? Text(player.phoneNumber)
                                : null,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                  ),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => AddPlayerPage(
                                          data: data,
                                          player: player,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () {
                                    _showDeleteConfirmation(context, player);
                                  },
                                ),
                              ],
                            ),
                            onTap: () {
                              _showPlayerDetails(context, player);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Player player) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Player'),
        content: Text('Are you sure you want to delete ${player.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              data.removePlayer(player);
              Navigator.pop(context);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Player removed')));
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showPlayerDetails(BuildContext context, Player player) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(player.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (player.phoneNumber.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Text('Phone: ${player.phoneNumber}'),
                ),
              if (player.address.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Text('Address: ${player.address}'),
                ),
              if (player.description.isNotEmpty)
                Text('Description: ${player.description}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class ExpensesPage extends StatefulWidget {
  final ClubData data;
  const ExpensesPage({super.key, required this.data});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, bool> _showNumberPad = {};

  @override
  void initState() {
    super.initState();
    for (final cat in ['Shuttles', 'Court hire', 'Other expenses']) {
      _controllers[cat] = TextEditingController();
      _showNumberPad[cat] = false;
    }
    _updateControllers();
  }

  @override
  void didUpdateWidget(ExpensesPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateControllers();
  }

  void _updateControllers() {
    for (final cat in ['Shuttles', 'Court hire', 'Other expenses']) {
      final yearExpenses =
          widget.data.expenses[widget.data.selectedYear.toString()];
      final amount = yearExpenses != null
          ? yearExpenses[widget.data.selectedMonth]![cat] ?? 0.0
          : 0.0;
      _controllers[cat]!.text = amount > 0 ? amount.toStringAsFixed(0) : '';
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.data,
      builder: (_, __) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MonthYearSelector(data: widget.data),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                children: [
                  ...['Shuttles', 'Court hire', 'Other expenses'].map((cat) {
                    return Column(
                      children: [
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF7E6),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    cat == 'Shuttles'
                                        ? Icons.sports_tennis
                                        : cat == 'Court hire'
                                        ? Icons.location_city
                                        : Icons.receipt,
                                    color: const Color(0xFFFF9900),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    cat,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 120,
                                  child: TextField(
                                    controller: _controllers[cat],
                                    textAlign: TextAlign.right,
                                    keyboardType: TextInputType.none,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: '0',
                                      hintStyle: const TextStyle(
                                        color: Color(0xFF94A3B8),
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                          color: Color(0xFFE2E8F0),
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                          color: Color(0xFFE2E8F0),
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                      ),
                                      isDense: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
                                      suffixText: 'Rs.',
                                      suffixStyle: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                    onTap: () {
                                      setState(() {
                                        _showNumberPad[cat] = true;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_showNumberPad[cat] == true)
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: NumberPad(
                              controller: _controllers[cat]!,
                              onDone: () {
                                setState(() {
                                  _showNumberPad[cat] = false;
                                });
                                final amount =
                                    double.tryParse(_controllers[cat]!.text) ??
                                    0.0;
                                widget.data.setExpense(cat, amount);
                              },
                            ),
                          ),
                      ],
                    );
                  }).toList(),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Total Expenses for ${widget.data.selectedMonth} ${widget.data.selectedYear}:',
                            style: const TextStyle(
                              color: Color(0xFF475569),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          'Rs. ${widget.data.totalExpensesFor(widget.data.selectedMonth, widget.data.selectedYear).toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FinancialOverviewPage extends StatelessWidget {
  final ClubData data;
  const FinancialOverviewPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: data,
      builder: (_, __) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              YearSelector(data: data),
              const SizedBox(height: 20),
              Expanded(
                child: DefaultTabController(
                  length: 2,
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const TabBar(
                          labelColor: Color(0xFF0066CC),
                          unselectedLabelColor: Color(0xFF64748B),
                          indicator: BoxDecoration(
                            color: Color(0xFFE6F7FF),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          tabs: [
                            Tab(text: 'Revenue'),
                            Tab(text: 'Expenses'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _RevenueTable(data: data),
                            _ExpensesTable(data: data),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RevenueTable extends StatelessWidget {
  final ClubData data;
  const _RevenueTable({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowHeight: 50,
            dataRowHeight: 40,
            headingTextStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
            columns: [
              const DataColumn(label: Text('Name')),
              ...kMonths.map((m) => DataColumn(label: Text(m), numeric: true)),
              const DataColumn(label: Text('Total'), numeric: true),
            ],
            rows: [
              ...data.players.map((p) {
                double total = 0;
                final cells = <DataCell>[DataCell(Text(p.name))];

                for (final m in kMonths) {
                  final yearPayments = p.payments[data.selectedYear.toString()];
                  final v = yearPayments != null ? yearPayments[m] ?? 0.0 : 0.0;
                  total += v;
                  cells.add(DataCell(Text(v > 0 ? v.toStringAsFixed(0) : '')));
                }

                cells.add(
                  DataCell(Text(total > 0 ? total.toStringAsFixed(0) : '')),
                );
                return DataRow(cells: cells);
              }),
              // Total Revenue row
              DataRow(
                color: MaterialStateProperty.all(const Color(0xFFF1F5F9)),
                cells: [
                  const DataCell(
                    Text(
                      'TOTAL REVENUE',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...kMonths.map((m) {
                    final total = data.totalRevenueFor(m, data.selectedYear);
                    return DataCell(
                      Text(
                        total > 0 ? total.toStringAsFixed(0) : '',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    );
                  }).toList(),
                  DataCell(
                    Text(
                      data
                          .totalRevenueYear(data.selectedYear)
                          .toStringAsFixed(0),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpensesTable extends StatelessWidget {
  final ClubData data;
  const _ExpensesTable({required this.data});

  @override
  Widget build(BuildContext context) {
    final cats = ['Shuttles', 'Court hire', 'Other expenses'];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowHeight: 50,
            dataRowHeight: 40,
            headingTextStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
            columns: [
              const DataColumn(label: Text('Category')),
              ...kMonths.map((m) => DataColumn(label: Text(m), numeric: true)),
              const DataColumn(label: Text('Total'), numeric: true),
            ],
            rows: [
              ...cats.map((cat) {
                double total = 0;
                final cells = <DataCell>[DataCell(Text(cat))];

                for (final m in kMonths) {
                  final v =
                      data.expenses[data.selectedYear.toString()]![m]![cat] ??
                      0.0;
                  total += v;
                  cells.add(DataCell(Text(v > 0 ? v.toStringAsFixed(0) : '')));
                }

                cells.add(
                  DataCell(Text(total > 0 ? total.toStringAsFixed(0) : '')),
                );
                return DataRow(cells: cells);
              }),
              // Total Expenses row
              DataRow(
                color: MaterialStateProperty.all(const Color(0xFFF1F5F9)),
                cells: [
                  const DataCell(
                    Text(
                      'TOTAL EXPENSES',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...kMonths.map((m) {
                    final total = data.totalExpensesFor(m, data.selectedYear);
                    return DataCell(
                      Text(
                        total > 0 ? total.toStringAsFixed(0) : '',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    );
                  }).toList(),
                  DataCell(
                    Text(
                      data
                          .totalExpensesYear(data.selectedYear)
                          .toStringAsFixed(0),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              // Balance row
              DataRow(
                color: MaterialStateProperty.all(const Color(0xFFE6F7FF)),
                cells: [
                  const DataCell(
                    Text(
                      'BALANCE',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...kMonths.map((m) {
                    final balance = data.balanceFor(m, data.selectedYear);
                    return DataCell(
                      Text(
                        balance != 0 ? balance.toStringAsFixed(0) : '',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: balance < 0
                              ? const Color(0xFFDC2626)
                              : const Color(0xFF16A34A),
                        ),
                      ),
                    );
                  }).toList(),
                  const DataCell(Text('')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ExportPage extends StatelessWidget {
  final ClubData data;
  const ExportPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          MonthYearSelector(data: data),
          const SizedBox(height: 40),
          BouncingButton(
            onPressed: () async {
              try {
                final path = await data.exportExcel();
                await Share.shareFiles([
                  path,
                ], text: 'Blue Star Financial Statement');
              } catch (e) {
                _showError(context, e.toString());
              }
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0066CC), Color(0xFF004D99)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  Icon(Icons.table_chart, size: 48, color: Colors.white),
                  SizedBox(height: 12),
                  Text(
                    'Export to Excel',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Share via WhatsApp or other apps',
                    style: TextStyle(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          BouncingButton(
            onPressed: () async {
              try {
                final path = await data.exportPDF();
                await Share.shareFiles([
                  path,
                ], text: 'Blue Star Financial Statement');
              } catch (e) {
                _showError(context, e.toString());
              }
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFDC2626), Color(0xFFB91C1C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  Icon(Icons.picture_as_pdf, size: 48, color: Colors.white),
                  SizedBox(height: 12),
                  Text(
                    'Export to PDF',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Share via WhatsApp or other apps',
                    style: TextStyle(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          BouncingButton(
            onPressed: () async {
              try {
                await data.importExcel();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Data imported successfully from Excel'),
                  ),
                );
              } catch (e) {
                _showError(context, 'Failed to import Excel: ${e.toString()}');
              }
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF16A34A), Color(0xFF15803D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  Icon(Icons.file_download, size: 48, color: Colors.white),
                  SizedBox(height: 12),
                  Text(
                    'Import from Excel',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Load data from existing Excel file',
                    style: TextStyle(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
