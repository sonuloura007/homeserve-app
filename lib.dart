import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const HomeServeApp());

class HomeServeApp extends StatelessWidget {
  const HomeServeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HomeServe Marketplace',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF111827)),
        useMaterial3: true,
      ),
      home: const MainShell(),
    );
  }
}

// --- MODELS ---
class ServicePackage {
  final String id;
  final String category;
  final String name;
  final double price;
  final int durationMins;
  final double rating;

  ServicePackage({
    required this.id,
    required this.category,
    required this.name,
    required this.price,
    required this.durationMins,
    required this.rating,
  });
}

enum BookingStatus { searching, accepted, inProgress, completed }

class BookingOrder {
  final String id;
  final String customerName;
  final String address;
  final String slot;
  final List<ServicePackage> items;
  final double totalAmount;
  final String startOtp;
  BookingStatus status;

  BookingOrder({
    required this.id,
    required this.customerName,
    required this.address,
    required this.slot,
    required this.items,
    required this.totalAmount,
    required this.startOtp,
    this.status = BookingStatus.searching,
  });
}

// --- MAIN SHELL (SHARED STATE FOR DEMO) ---
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _roleIndex = 0; // 0 = Customer, 1 = Provider
  final List<BookingOrder> _orders = [];

  void _createOrder(BookingOrder order) {
    setState(() {
      _orders.insert(0, order);
    });
  }

  void _updateOrderStatus(String id, BookingStatus newStatus) {
    setState(() {
      final idx = _orders.indexWhere((o) => o.id == id);
      if (idx != -1) _orders[idx].status = newStatus;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF111827),
        foregroundColor: Colors.white,
        title: Text(_roleIndex == 0 ? 'HomeServe (Customer)' : 'HomeServe Partner'),
        actions: [
          SegmentedButton<int>(
            style: SegmentedButton.styleFrom(
              backgroundColor: Colors.white12,
              foregroundColor: Colors.white,
              selectedBackgroundColor: Colors.white,
              selectedForegroundColor: Colors.black,
            ),
            segments: const [
              ButtonSegment(value: 0, label: Text('Customer')),
              ButtonSegment(value: 1, label: Text('Partner')),
            ],
            selected: {_roleIndex},
            onSelectionChanged: (val) => setState(() => _roleIndex = val.first),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _roleIndex == 0
          ? CustomerView(orders: _orders, onBook: _createOrder)
          : ProviderView(orders: _orders, onStatusChange: _updateOrderStatus),
    );
  }
}

// --- CUSTOMER VIEW ---
class CustomerView extends StatefulWidget {
  final List<BookingOrder> orders;
  final Function(BookingOrder) onBook;

  const CustomerView({super.key, required this.orders, required this.onBook});

  @override
  State<CustomerView> createState() => _CustomerViewState();
}

class _CustomerViewState extends State<CustomerView> {
  int _tab = 0;
  final List<ServicePackage> _catalog = [
    ServicePackage(id: 's1', category: 'AC Repair', name: 'Foam-Jet AC Service', price: 599, durationMins: 45, rating: 4.86),
    ServicePackage(id: 's2', category: 'Cleaning', name: '2 Bathrooms Deep Clean', price: 899, durationMins: 90, rating: 4.82),
    ServicePackage(id: 's3', category: 'Handyman', name: 'Furniture Assembly (1 Hr)', price: 349, durationMins: 60, rating: 4.91),
    ServicePackage(id: 's4', category: 'Electrician', name: 'Fan / Switchboard Repair', price: 199, durationMins: 30, rating: 4.79),
  ];

  final List<ServicePackage> _cart = [];
  String _selectedSlot = 'Today, 4:00 PM';
  final TextEditingController _addressCtrl = TextEditingController(text: '42 Green Park, Sector 14');

  double get _cartTotal => _cart.fold(0, (sum, item) => sum + item.price);

  void _submitBooking() {
    if (_cart.isEmpty) return;
    final otp = (1000 + Random().nextInt(9000)).toString();
    final order = BookingOrder(
      id: 'BK-${Random().nextInt(99999)}',
      customerName: 'Aarav Sharma',
      address: _addressCtrl.text,
      slot: _selectedSlot,
      items: List.from(_cart),
      totalAmount: _cartTotal,
      startOtp: otp,
    );
    widget.onBook(order);
    setState(() {
      _cart.clear();
      _tab = 1; // Switch to My Bookings
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Booking placed! Switch to Partner mode to accept it.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Explore Services')),
                  selected: _tab == 0,
                  onSelected: (_) => setState(() => _tab = 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text('My Bookings (${widget.orders.length})')),
                  selected: _tab == 1,
                  onSelected: (_) => setState(() => _tab = 1),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _tab == 0 ? _buildCatalog() : _buildBookingsList(),
        ),
        if (_tab == 0 && _cart.isNotEmpty) _buildCheckoutBar(),
      ],
    );
  }

  Widget _buildCatalog() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        TextField(
          controller: _addressCtrl,
          decoration: const InputDecoration(
            labelText: 'Service Address',
            prefixIcon: Icon(Icons.location_on),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _selectedSlot,
          decoration: const InputDecoration(labelText: 'Preferred Time Slot', border: OutlineInputBorder()),
          items: ['Today, 4:00 PM', 'Today, 6:30 PM', 'Tomorrow, 10:00 AM', 'Tomorrow, 2:00 PM']
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: (val) => setState(() => _selectedSlot = val!),
        ),
        const SizedBox(height: 16),
        ..._catalog.map((item) {
          final inCart = _cart.contains(item);
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${item.category} • ${item.durationMins} mins • ★ ${item.rating}\n₹${item.price.toStringAsFixed(0)}'),
              isThreeLine: true,
              trailing: ElevatedButton(
                onPressed: () {
                  setState(() {
                    inCart ? _cart.remove(item) : _cart.add(item);
                  });
                },
                child: Text(inCart ? 'Remove' : 'Add'),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCheckoutBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: const Color(0xFF111827),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('${_cart.length} Service(s) • ₹${_cartTotal.toStringAsFixed(0)}',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          ElevatedButton(onPressed: _submitBooking, child: const Text('Book Now')),
        ],
      ),
    );
  }

  Widget _buildBookingsList() {
    if (widget.orders.isEmpty) {
      return const Center(child: Text('No bookings yet. Add a service to get started.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.orders.length,
      itemBuilder: (ctx, i) {
        final o = widget.orders[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(o.id, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Chip(label: Text(o.status.name.toUpperCase())),
                  ],
                ),
                Text('Services: ${o.items.map((e) => e.name).join(', ')}'),
                Text('Slot: ${o.slot} | Address: ${o.address}'),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total: ₹${o.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(6)),
                      child: Text('Start OTP: ${o.startOtp}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// --- PROVIDER (PARTNER) VIEW ---
class ProviderView extends StatefulWidget {
  final List<BookingOrder> orders;
  final Function(String, BookingStatus) onStatusChange;

  const ProviderView({super.key, required this.orders, required this.onStatusChange});

  @override
  State<ProviderView> createState() => _ProviderViewState();
}

class _ProviderViewState extends State<ProviderView> {
  bool _isOnline = true;

  void _verifyOtpDialog(BookingOrder order) {
    final otpCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enter Customer Start OTP'),
        content: TextField(
          controller: otpCtrl,
          keyboardType: TextInputType.number,
          maxLength: 4,
          decoration: const InputDecoration(hintText: '4-digit OTP'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (otpCtrl.text == order.startOtp) {
                widget.onStatusChange(order.id, BookingStatus.inProgress);
                Navigator.pop(ctx);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid OTP!')));
              }
            },
            child: const Text('Start Job'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SwitchListTile(
          title: const Text('Duty Status', style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(_isOnline ? 'Online — Receiving nearby requests' : 'Offline'),
          value: _isOnline,
          onChanged: (val) => setState(() => _isOnline = val),
        ),
        const Divider(),
        Expanded(
          child: !_isOnline
              ? const Center(child: Text('Go Online to receive job requests.'))
              : widget.orders.isEmpty
                  ? const Center(child: Text('No active job requests right now.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: widget.orders.length,
                      itemBuilder: (ctx, i) {
                        final o = widget.orders[i];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${o.items.map((e) => e.name).join(', ')} (₹${o.totalAmount.toStringAsFixed(0)})',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const SizedBox(height: 4),
                                Text('Customer: ${o.customerName} • ${o.slot}'),
                                Text('Location: ${o.address}'),
                                const SizedBox(height: 12),
                                if (o.status == BookingStatus.searching)
                                  ElevatedButton(
                                    onPressed: () => widget.onStatusChange(o.id, BookingStatus.accepted),
                                    child: const Text('Accept Job'),
                                  ),
                                if (o.status == BookingStatus.accepted)
                                  ElevatedButton(
                                    onPressed: () => _verifyOtpDialog(o),
                                    child: const Text('Arrived & Enter OTP'),
                                  ),
                                if (o.status == BookingStatus.inProgress)
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                                    onPressed: () => widget.onStatusChange(o.id, BookingStatus.completed),
                                    child: const Text('Mark Job Completed'),
                                  ),
                                if (o.status == BookingStatus.completed)
                                  const Text('✓ Completed & Payout Credited',
                                      style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
