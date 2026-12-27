part of 'main.dart';

const forest = Color(0xff19483c), paper = Color(0xfff8f7f2);
const headline = TextStyle(
  fontWeight: FontWeight.bold,
  fontSize: 26,
  letterSpacing: -0.9,
  color: forest,
);
final box = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(18),
);
Widget action(String label, VoidCallback fn) => FilledButton(
  style: FilledButton.styleFrom(
    backgroundColor: forest,
    minimumSize: const Size.fromHeight(54),
  ),
  onPressed: fn,
  child: Text(
    label,
    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
  ),
);
Widget summary(int total, int number) => Container(
  decoration: box,
  padding: const EdgeInsets.all(19),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text('Subtotal ($number)'), Text(money(total))],
      ),
      const SizedBox(height: 10),
      const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text('Standard shipping'), Text('Free')],
      ),
      const Divider(height: 30),
      Text(
        'Total USD ${(total / 100).toStringAsFixed(2)}',
        style: const TextStyle(
          fontSize: 19,
          color: forest,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  ),
);
