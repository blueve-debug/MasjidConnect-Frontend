import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/learning_model.dart';
import '../providers/learning_provider.dart';
import '../services/learning_service.dart';
import '../theme.dart';
import '../widgets.dart';

class MarketplacePage extends StatefulWidget {
  const MarketplacePage({super.key});

  @override
  State<MarketplacePage> createState() => _MarketplacePageState();
}

class _MarketplacePageState extends State<MarketplacePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LearningProvider>().loadMarketplace();
    });
  }

  Future<void> _orderProduct(ProductModel p) async {
    final addrCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Order ${p.title}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Price: ${inr(p.price)} • Stock: ${p.stock}'),
            const SizedBox(height: 10),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Quantity'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: addrCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Delivery Address',
                hintText: 'House no, street, city, pincode',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kGreen,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Place Order'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final addr = addrCtrl.text.trim();
    if (addr.isEmpty) {
      toast(context, 'Please enter delivery address');
      return;
    }
    final qty = (int.tryParse(qtyCtrl.text.trim()) ?? 1).clamp(1, 99);
    try {
      await LearningService().placeOrder(
        productId: p.id,
        quantity: qty,
        address: addr,
      );
      if (!mounted) return;
      await context.read<LearningProvider>().loadMarketplace();
      if (!mounted) return;
      toast(context, 'Order placed successfully');
    } catch (e) {
      if (!mounted) return;
      toast(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final lp = context.watch<LearningProvider>();
    return Scaffold(
      backgroundColor: kBg,
      appBar: const GreenHeader(
        title: 'Halal Marketplace',
        subtitle: 'Islamic books, prayer mats & essentials',
        back: true,
      ),
      body: lp.loading && lp.products.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => lp.loadMarketplace(),
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  if (lp.products.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: Text('No products available yet'),
                      ),
                    ),
                  for (final p in lp.products)
                    AppCard(
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: p.imageUrl != null && p.imageUrl!.isNotEmpty
                                ? Image.network(
                                    p.imageUrl!,
                                    width: 72,
                                    height: 72,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      width: 72,
                                      height: 72,
                                      color: kLight,
                                      child: const Icon(
                                        Icons.storefront,
                                        color: kGreen,
                                      ),
                                    ),
                                  )
                                : Container(
                                    width: 72,
                                    height: 72,
                                    color: kLight,
                                    child: const Icon(
                                      Icons.storefront,
                                      color: kGreen,
                                      size: 32,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                                if (p.description.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    p.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Text(
                                      inr(p.price),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                        color: kGreen,
                                      ),
                                    ),
                                    const Spacer(),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: kGreen,
                                        foregroundColor: Colors.white,
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      onPressed: p.stock > 0
                                          ? () => _orderProduct(p)
                                          : null,
                                      child: Text(
                                        p.stock > 0 ? 'Order' : 'Out of stock',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (lp.orders.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const SectionTitle(Icons.local_shipping, 'My Orders'),
                    for (final o in lp.orders)
                      AppCard(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            o.productTitle,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          subtitle: Text(
                            'Qty: ${o.quantity} • ${o.fulfilment}',
                          ),
                          trailing: Text(
                            inr(o.total),
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: kGreen,
                            ),
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
    );
  }
}
