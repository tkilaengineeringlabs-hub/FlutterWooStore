import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';

/// Local transport: demo requests never reach a network socket.
class DemoAdapter implements HttpClientAdapter {
  static final categories = [
    for (final entry
        in {33: 'Best Sellers', 29: 'New Arrivals', 40: 'Accessories'}.entries)
      {
        'id': entry.key,
        'name': entry.value,
        'slug': 'demo-${entry.key}',
        'image': {'src': 'assets/images/headset.png'}
      }
  ];
  static final products = List.generate(
      12,
      (i) => <String, dynamic>{
            'id': i + 1,
            'name': '${[
              'Wireless Headset',
              'Studio Headphones',
              'Gaming Headset'
            ][i % 3]} ${i + 1}',
            'slug': 'demo-product-${i + 1}',
            'permalink': '',
            'description':
                '<p>Demo product with fictional specifications. Wireless audio, comfortable fit and rechargeable battery.</p>',
            'short_description': 'Demo audio accessory',
            'price': '${49 + i * 10}.00',
            'regular_price': '${69 + i * 10}.00',
            'sale_price': '${49 + i * 10}.00',
            'images': [
              {
                'id': i + 1,
                'src': 'assets/images/headset.png',
                'name': 'Headset',
                'alt': 'Demo headset'
              }
            ],
            'categories': [categories[i % 3]],
            'attributes': <dynamic>[],
            'tags': <dynamic>[],
            'default_attributes': <dynamic>[],
            'variations': <dynamic>[],
            'grouped_products': <dynamic>[],
            'menu_order': i,
            'price_html': '',
            'related_ids': [1, 2, 3],
            'meta_data': <dynamic>[],
            'stock_status': 'instock',
            'has_options': false,
            'post_password': '',
            'global_unique_id': '',
            'brands': <dynamic>[],
            '_links': <String, dynamic>{},
          });
  static final user = <String, dynamic>{
    'id': 1,
    'email': 'demo@example.invalid',
    'username': 'demo',
    'first_name': 'Demo',
    'last_name': 'Customer',
    'role': 'customer',
    'roles': ['customer'],
    'avatar_url': null,
    'billing': <String, dynamic>{},
    'shipping': <String, dynamic>{},
  };
  static final orders = <Map<String, dynamic>>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    final path = options.uri.path;
    final body = options.data is Map
        ? Map<String, dynamic>.from(options.data as Map)
        : <String, dynamic>{};
    dynamic result;
    int status = 200;
    if (path.endsWith('/products/categories')) {
      result = categories;
    } else if (path.endsWith('/products')) {
      var list = products.where((p) {
        final query =
            options.queryParameters['search']?.toString().toLowerCase() ?? '';
        final category = options.queryParameters['category']?.toString();
        return p['name'].toString().toLowerCase().contains(query) &&
            (category == null ||
                (p['categories'] as List)
                    .any((c) => c['id'].toString() == category));
      }).toList();
      final page = int.tryParse('${options.queryParameters['page']}') ?? 1;
      final count =
          int.tryParse('${options.queryParameters['per_page']}') ?? 10;
      result = list.skip((page - 1) * count).take(count).toList();
    } else if (RegExp(r'/products/\d+$').hasMatch(path)) {
      result = products.firstWhere((p) => '${p['id']}' == path.split('/').last);
    } else if (path.contains('jwt-auth')) {
      final payload = base64Url
          .encode(utf8.encode(jsonEncode({
            'sub': 1,
            'exp': DateTime.now()
                    .add(const Duration(days: 30))
                    .millisecondsSinceEpoch ~/
                1000
          })))
          .replaceAll('=', '');
      result = {
        'token': 'eyJhbGciOiJub25lIn0.$payload.demo',
        'user_email': user['email'],
        'user_display_name': 'Demo Customer'
      };
    } else if (path.endsWith('/users/me')) {
      result = user;
    } else if (path.contains('/customers')) {
      if (options.method != 'GET') user.addAll({...body}..remove('password'));
      result = user;
    } else if (path.endsWith('/lost-password')) {
      result = {'success': true};
    } else if (path.endsWith('/woocommerce_currency')) {
      result = {'id': 'woocommerce_currency', 'value': 'USD'};
    } else if (path.endsWith('/shipping/zones')) {
      result = [
        {'id': 1, 'name': 'Demo delivery', 'order': 0}
      ];
    } else if (path.endsWith('/methods')) {
      result = [
        {
          'id': 1,
          'method_id': 'flat_rate',
          'title': 'Demo delivery',
          'enabled': true,
          'settings': {
            'cost': {'value': '5.00'},
            'description': {'value': 'Simulated delivery'}
          }
        }
      ];
    } else if (path.endsWith('/payment_gateways')) {
      result = [
        {
          'id': 'cod',
          'title': 'Cash on delivery',
          'description': 'Demo order — no real payment',
          'enabled': true
        }
      ];
    } else if (path.endsWith('/coupons')) {
      result = <dynamic>[];
    } else if (path.endsWith('/orders') && options.method == 'POST') {
      final items = [
        for (final item in (body['line_items'] as List? ?? []))
          {
            ...Map<String, dynamic>.from(item),
            'id': item['product_id'],
            'name': products
                .firstWhere((p) => p['id'] == item['product_id'])['name'],
            'image': {'src': 'assets/images/headset.png'},
          }
      ];
      final subtotal = items.fold<double>(
          0, (sum, item) => sum + (double.tryParse('${item['total']}') ?? 0));
      result = {
        ...body,
        'id': orders.length + 1001,
        'status': 'pending',
        'date_created': DateTime.now().toIso8601String(),
        'line_items': items,
        'total': (subtotal + 5).toStringAsFixed(2),
        'total_tax': '0.00',
        'shipping_total': '5.00',
        'discount_total': '0.00'
      };
      orders.add(Map<String, dynamic>.from(result));
    } else if (path.endsWith('/orders')) {
      result = orders;
    } else if (RegExp(r'/orders/\d+$').hasMatch(path)) {
      final order =
          orders.firstWhere((o) => '${o['id']}' == path.split('/').last);
      if (options.method != 'GET') order.addAll(body);
      result = order;
    } else if (path.endsWith('/payments')) {
      result = {
        'status': 'SUCCESS',
        'message': 'Demo payment (no charge)',
        'transaction_id': 'DEMO',
        'order_id': body['order_id']
      };
    } else {
      status = 404;
      result = {'message': 'Unavailable in offline demo'};
    }
    return ResponseBody.fromString(jsonEncode(result), status, headers: {
      Headers.contentTypeHeader: ['application/json']
    });
  }

  @override
  void close({bool force = false}) {}
}
