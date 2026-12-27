part of 'main.dart';

class Checkout extends StatefulWidget {
  final int total, count;
  const Checkout(this.total, this.count, {super.key});
  @override
  State<Checkout> createState() => _Checkout();
}

class _Checkout extends State<Checkout> {
  bool card = true, complete = false;
  String address = '', name = '', error = '';
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !complete,
    child: Scaffold(
      backgroundColor: paper,
      appBar: AppBar(
        backgroundColor: paper,
        automaticallyImplyLeading: !complete,
        title: const Text('Forma   /   Checkout'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(21),
        children: [
          if (complete) ...[
            const SizedBox(height: 100),
            const Icon(Icons.check_circle_rounded, color: forest, size: 84),
            const SizedBox(height: 24),
            const Text(
              'Demo order complete',
              textAlign: TextAlign.center,
              style: headline,
            ),
            const SizedBox(height: 16),
            const Text(
              'No payment was taken or order sent.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 26),
            summary(widget.total, widget.count),
            const SizedBox(height: 24),
            action('Continue shopping', () => Navigator.pop(context, true)),
          ] else ...[
            const Text('Delivery', style: headline),
            const SizedBox(height: 12),
            for (final label in ['Full name', 'Delivery address'])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextField(
                  maxLength: 120,
                  onChanged: (s) {
                    if (error.isNotEmpty) setState(() => error = '');
                    if (label == 'Full name') {
                      name = s;
                    } else {
                      address = s;
                    }
                  },
                  decoration: InputDecoration(
                    counterText: '',
                    labelText: label,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            const Text('Payment method', style: headline),
            const SizedBox(height: 10),
            for (final pick in [true, false])
              Container(
                decoration: box.copyWith(
                  border: Border.all(
                    color: card == pick ? forest : Colors.transparent,
                  ),
                ),
                margin: const EdgeInsets.only(bottom: 8),
                child: Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    onTap: () => setState(() => card = pick),
                    leading: Icon(
                      pick ? Icons.credit_card : Icons.local_shipping_outlined,
                    ),
                    title: Text(
                      pick ? 'Test card  ••••  4242' : 'Cash on delivery',
                    ),
                    trailing: Icon(
                      card == pick
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: forest,
                    ),
                  ),
                ),
              ),
            const Text(
              'Demo checkout only. Use sample details.',
              style: TextStyle(color: Colors.blueGrey),
            ),
            const SizedBox(height: 16),
            summary(widget.total, widget.count),
            if (error.isNotEmpty)
              Text(error, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            action(
              card ? 'Simulate payment' : 'Place demo order',
              () => setState(() {
                if (name.trim().length < 2 || address.trim().length < 6) {
                  error = 'Enter a name and delivery address.';
                } else {
                  complete = true;
                }
              }),
            ),
          ],
        ],
      ),
    ),
  );
}
