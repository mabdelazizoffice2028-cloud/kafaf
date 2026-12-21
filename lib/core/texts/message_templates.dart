/// WhatsApp message templates only. No logic or colours here.
class Msg {
  static String hello() => 'السلام عليكم، عايز أطلب من كفاف';
  static String ask(String n) => 'السلام عليكم، عايز أستفسر عن: $n';
  static String product(String n, String w, int price) =>
      'السلام عليكم، عايز أطلب: $n $w بسعر $price جنيه';
  static String shareProduct(String n, String w, int price) =>
      'شوف المنتج الطبيعي ده من كفاف: $n $w بسعر $price جنيه. '
      'للطلب واتساب 01017515919';
  static String referral(String code) =>
      'جرّب منتجات كفاف الطبيعية واستخدم كودي $code لخصم 10%. '
      'للطلب واتساب 01017515919';
  static String storyAsk() => 'السلام عليكم، عايز أستفسر عن منتجات كفاف';
  static String shippingAsk(String zone) =>
      'السلام عليكم، عايز أعرف رسوم شحن طلبي من كفاف لمكان: $zone';
  static String outsideEgypt() =>
      'السلام عليكم، أنا خارج مصر وعايز أطلب من كفاف، الشحن والسعر إزاي؟';
  static String askReceipt(String id) =>
      'السلام عليكم، طلبي من كفاف رقم $id اتشحن، ممكن إيصال الشحنة؟';
  static String order(String items, int total, String name, String phone,
          String address, String gov, String gift,
          {String shipping = ''}) =>
      'طلب جديد من تطبيق كفاف\n$items\nالإجمالي التقديري: $total جنيه\n'
      '${shipping.isEmpty ? '' : 'الشحن: $shipping\n'}'
      'الاسم: $name\nالموبايل: $phone\nالمحافظة: $gov\nالعنوان: $address'
      '${gift.isEmpty ? '' : '\nهدية: $gift'}'
      '\nمن فضلك أكد لي رسوم الشحن النهائية والإجمالي قبل الشحن.';
  static String invoice(String id, String items, int total) =>
      'فاتورة كفاف رقم $id\n$items\nالإجمالي: $total جنيه\nشكرًا لثقتك في كفاف';
  static String tplConfirm(String name) =>
      'أهلًا $name، طلبك من كفاف اتأكد وبيتجهز.';
  static String tplShipped(String name) =>
      'أهلًا $name، طلبك من كفاف اتشحن وهيوصلك قريب.';
  static String tplThanks(String name) =>
      'شكرًا $name لطلبك من كفاف، نتمنى يعجبك.';
}
