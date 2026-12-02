// import 'package:flutter/material.dart';

// // void main() => runApp(const ShopApp());

// class ShopApp extends StatelessWidget {
//   const ShopApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Shop',
//       theme: ThemeData(
//         useMaterial3: true,
//         colorSchemeSeed: const Color(0xFF2F5D50),
//         scaffoldBackgroundColor: const Color(0xFFF6F7F5),
//       ),
//       home: const ProfilePage(),
//     );
//   }
// }

// // ---------- Simple model + dummy data ----------

// enum OrderStatus { processing, shipped, delivered, cancelled }

// class Order {
//   final String id;
//   final String item;
//   final String date;
//   final double total;
//   final int itemCount;
//   OrderStatus status;

//   Order(this.id, this.item, this.date, this.total, this.itemCount, this.status);
// }

// extension StatusStyle on OrderStatus {
//   String get label => switch (this) {
//     OrderStatus.processing => 'Processing',
//     OrderStatus.shipped => 'Shipped',
//     OrderStatus.delivered => 'Delivered',
//     OrderStatus.cancelled => 'Cancelled',
//   };

//   Color get color => switch (this) {
//     OrderStatus.processing => const Color(0xFFB7791F),
//     OrderStatus.shipped => const Color(0xFF2B6CB0),
//     OrderStatus.delivered => const Color(0xFF2F855A),
//     OrderStatus.cancelled => const Color(0xFFC53030),
//   };
// }

// // ---------- Profile page ----------

// class ProfilePage extends StatefulWidget {
//   const ProfilePage({super.key});

//   @override
//   State<ProfilePage> createState() => _ProfilePageState();
// }

// class _ProfilePageState extends State<ProfilePage> {
//   int _tab = 0; // 0 = All, 1 = Active, 2 = Past

//   final List<Order> _orders = [
//     Order(
//       '#10482',
//       'Wireless headphones',
//       '28 Nov 2026',
//       89.99,
//       1,
//       OrderStatus.processing,
//     ),
//     Order(
//       '#10455',
//       'Running shoes + 2 more',
//       '24 Nov 2026',
//       164.50,
//       3,
//       OrderStatus.shipped,
//     ),
//     Order(
//       '#10391',
//       'Ceramic coffee mug set',
//       '12 Nov 2026',
//       34.00,
//       1,
//       OrderStatus.delivered,
//     ),
//     Order(
//       '#10307',
//       'Cotton hoodie',
//       '30 Oct 2026',
//       59.00,
//       1,
//       OrderStatus.delivered,
//     ),
//     Order(
//       '#10244',
//       'Desk lamp',
//       '14 Oct 2026',
//       42.75,
//       1,
//       OrderStatus.cancelled,
//     ),
//   ];

//   List<Order> get _visible {
//     switch (_tab) {
//       case 1:
//         return _orders
//             .where(
//               (o) =>
//                   o.status == OrderStatus.processing ||
//                   o.status == OrderStatus.shipped,
//             )
//             .toList();
//       case 2:
//         return _orders
//             .where(
//               (o) =>
//                   o.status == OrderStatus.delivered ||
//                   o.status == OrderStatus.cancelled,
//             )
//             .toList();
//       default:
//         return _orders;
//     }
//   }

//   void _cancel(Order o) {
//     setState(() => o.status = OrderStatus.cancelled);
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(SnackBar(content: Text('Order ${o.id} cancelled')));
//   }

//   void _confirmCancel(Order o) {
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Cancel this order?'),
//         content: Text('${o.item} (${o.id}) will not be shipped.'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text('Keep order'),
//           ),
//           FilledButton(
//             onPressed: () {
//               Navigator.pop(ctx);
//               _cancel(o);
//             },
//             child: const Text('Cancel order'),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final orders = _visible;

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'My account',
//           style: TextStyle(fontWeight: FontWeight.w700),
//         ),
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         actions: [
//           IconButton(
//             onPressed: () {},
//             icon: const Icon(Icons.settings_outlined),
//           ),
//         ],
//       ),
//       body: ListView(
//         padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
//         children: [
//           const _ProfileHeader(),
//           const SizedBox(height: 16),
//           const _QuickLinks(),
//           const SizedBox(height: 24),
//           const Text(
//             'My orders',
//             style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
//           ),
//           const SizedBox(height: 12),
//           SegmentedButton<int>(
//             showSelectedIcon: false,
//             segments: const [
//               ButtonSegment(value: 0, label: Text('All')),
//               ButtonSegment(value: 1, label: Text('Active')),
//               ButtonSegment(value: 2, label: Text('Past')),
//             ],
//             selected: {_tab},
//             onSelectionChanged: (s) => setState(() => _tab = s.first),
//           ),
//           const SizedBox(height: 12),
//           if (orders.isEmpty)
//             const _EmptyOrders()
//           else
//             ...orders.map(
//               (o) => Padding(
//                 padding: const EdgeInsets.only(bottom: 12),
//                 child: _OrderCard(order: o, onCancel: () => _confirmCancel(o)),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }

// // ---------- Widgets ----------

// class _ProfileHeader extends StatelessWidget {
//   const _ProfileHeader();

//   @override
//   Widget build(BuildContext context) {
//     final primary = Theme.of(context).colorScheme.primary;
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 32,
//             backgroundColor: primary.withOpacity(0.12),
//             child: Text(
//               'AK',
//               style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w700,
//                 color: primary,
//               ),
//             ),
//           ),
//           const SizedBox(width: 16),
//           const Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Ayesha Khan',
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
//                 ),
//                 SizedBox(height: 2),
//                 Text(
//                   'ayesha.khan@email.com',
//                   style: TextStyle(color: Colors.black54),
//                 ),
//               ],
//             ),
//           ),
//           OutlinedButton(onPressed: () {}, child: const Text('Edit')),
//         ],
//       ),
//     );
//   }
// }

// class _QuickLinks extends StatelessWidget {
//   const _QuickLinks();

//   @override
//   Widget build(BuildContext context) {
//     const items = [
//       (Icons.location_on_outlined, 'Addresses'),
//       (Icons.credit_card_outlined, 'Payments'),
//       (Icons.favorite_border, 'Wishlist'),
//       (Icons.support_agent_outlined, 'Help'),
//     ];
//     return Row(
//       children: items
//           .map(
//             (e) => Expanded(
//               child: InkWell(
//                 borderRadius: BorderRadius.circular(12),
//                 onTap: () {},
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 8),
//                   child: Column(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Icon(
//                           e.$1,
//                           color: Theme.of(context).colorScheme.primary,
//                         ),
//                       ),
//                       const SizedBox(height: 6),
//                       Text(e.$2, style: const TextStyle(fontSize: 12)),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           )
//           .toList(),
//     );
//   }
// }

// class _OrderCard extends StatelessWidget {
//   final Order order;
//   final VoidCallback onCancel;

//   const _OrderCard({required this.order, required this.onCancel});

//   @override
//   Widget build(BuildContext context) {
//     final canCancel = order.status == OrderStatus.processing;
//     final s = order.status;

//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Text(
//                 order.id,
//                 style: const TextStyle(fontWeight: FontWeight.w700),
//               ),
//               const Spacer(),
//               Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 10,
//                   vertical: 4,
//                 ),
//                 decoration: BoxDecoration(
//                   color: s.color.withOpacity(0.12),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(
//                   s.label,
//                   style: TextStyle(
//                     color: s.color,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Row(
//             children: [
//               Container(
//                 width: 56,
//                 height: 56,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFEDF1EF),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: const Icon(
//                   Icons.inventory_2_outlined,
//                   color: Colors.black45,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       order.item,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(fontSize: 15),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       'Placed ${order.date} • ${order.itemCount} item${order.itemCount > 1 ? 's' : ''}',
//                       style: const TextStyle(
//                         color: Colors.black54,
//                         fontSize: 12,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Text(
//                 '\$${order.total.toStringAsFixed(2)}',
//                 style: const TextStyle(
//                   fontWeight: FontWeight.w700,
//                   fontSize: 15,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           const Divider(height: 1),
//           const SizedBox(height: 8),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.end,
//             children: [
//               if (canCancel)
//                 TextButton(
//                   onPressed: onCancel,
//                   style: TextButton.styleFrom(
//                     foregroundColor: const Color(0xFFC53030),
//                   ),
//                   child: const Text('Cancel order'),
//                 ),
//               if (s == OrderStatus.shipped)
//                 TextButton(onPressed: () {}, child: const Text('Track order')),
//               if (s == OrderStatus.delivered || s == OrderStatus.cancelled)
//                 TextButton(onPressed: () {}, child: const Text('Buy again')),
//               const SizedBox(width: 4),
//               OutlinedButton(
//                 onPressed: () {},
//                 child: const Text('View details'),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _EmptyOrders extends StatelessWidget {
//   const _EmptyOrders();

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 40),
//       alignment: Alignment.center,
//       child: const Column(
//         children: [
//           Icon(Icons.shopping_bag_outlined, size: 48, color: Colors.black38),
//           SizedBox(height: 8),
//           Text('No orders here yet', style: TextStyle(fontSize: 16)),
//           SizedBox(height: 4),
//           Text(
//             'Orders you place will show up in this list.',
//             style: TextStyle(color: Colors.black54),
//           ),
//         ],
//       ),
//     );
//   }
// }
