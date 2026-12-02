import 'package:dio/dio.dart';
import 'package:ecommerce_app/core/config/app_config.dart';
import 'package:ecommerce_app/core/network/api_response_handler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce_app/core/demo/demo_adapter.dart';
import 'package:ecommerce_app/features/products/data/models/product_model.dart';
import 'package:ecommerce_app/features/auth/data/models/auth_token_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => AppConfig.initialize());
  late Dio dio;
  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'https://demo.invalid'));
    dio.httpClientAdapter = DemoAdapter();
    DemoAdapter.orders.clear();
  });
  tearDown(() => dio.close());

  test('offline catalog supports model parsing, pagination and search',
      () async {
    final response = await dio.get('/wp-json/wc/v3/products');
    final products = (response.data as List)
        .map((p) => ProductModel.fromJson(p).toEntity())
        .toList();
    expect(products.length, 10);
    expect(products.first.imageUrls.first, startsWith('assets/'));
    final next =
        await dio.get('/wp-json/wc/v3/products', queryParameters: {'page': 2});
    expect(next.data.length, 2);
    final search = await dio
        .get('/wp-json/wc/v3/products', queryParameters: {'search': 'Gaming'});
    expect(search.data.length, 4);
    final category = await dio
        .get('/wp-json/wc/v3/products', queryParameters: {'category': 29});
    expect(category.data.length, 4);
  });

  test('demo login returns locally parseable, expiring token', () async {
    final response = await dio.post('/wp-json/jwt-auth/v1/token',
        data: {'username': 'demo', 'password': 'fictional'});
    expect(AuthTokenModel.fromWPJson(response.data).isValid, isTrue);
  });

  test('demo checkout creates and updates an order locally', () async {
    final response = await dio.post('/wp-json/wc/v3/orders', data: {
      'billing': {'first_name': 'Demo'},
      'payment_method': 'cod',
      'line_items': [
        {'product_id': 1, 'quantity': 2, 'total': '98.00'}
      ],
    });
    final id = response.data['id'];
    expect(response.data['total'], '103.00');
    await dio.put('/wp-json/wc/v3/orders/$id', data: {'status': 'processing'});
    final orders = await dio.get('/wp-json/wc/v3/orders');
    expect(orders.data.single['status'], 'processing');
    expect(
        orders.data.single['line_items'].single['name'], contains('Headset'));
  });

  test('API handler works without a connectivity plugin in demo mode',
      () async {
    final result = await ApiResponseHandler.handleResponse<List<ProductModel>>(
      request: () => dio.get('/wp-json/wc/v3/products'),
      onSuccess: (data) =>
          (data as List).map((p) => ProductModel.fromJson(p)).toList(),
    );
    expect(result.isRight(), isTrue);
  });

  test('unknown demo endpoints fail locally', () async {
    await expectLater(
        dio.get('/unexpected'),
        throwsA(isA<DioException>()
            .having((e) => e.response?.statusCode, 'status', 404)));
  });
}
