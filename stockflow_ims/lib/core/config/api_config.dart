/// Central API Gateway and microservice base URLs for StockFlow IMS.
class ApiConfig {
  ApiConfig._();
  static const String internalHost = 'https://192.168.9.228';

  static const String externalHost = 'https://103.85.92.70';
  static const String gatewayBaseUrl =
      '$internalHost/api-gateway-0.0.1-SNAPSHOT';
  static const String internalBaseUrl =
      'https://192.168.9.228/api-gateway-0.0.1-SNAPSHOT';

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
