/// Central API Gateway and microservice base URLs for StockFlow IMS.
class ApiConfig {
  ApiConfig._();

  static const String gatewayBaseUrl = 'http://192.168.8.28:8080';

  static const String userServiceUrl = '$gatewayBaseUrl/user-service/api/v1';
  static const String catalogServiceUrl =
      '$gatewayBaseUrl/catalog-service/api/v1';
  static const String inventoryServiceUrl =
      '$gatewayBaseUrl/inventory-service/api/v1';
  static const String requestServiceUrl =
      '$gatewayBaseUrl/request-service/api/v1';
  static const String auditServiceUrl = '$gatewayBaseUrl/audit-service/api/v1';

  static const Duration requestTimeout = Duration(seconds: 15);
}
