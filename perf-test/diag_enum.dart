import 'package:dart_json_mapper/dart_json_mapper.dart';
import 'test/unit/_test.mapper.g.dart' as mapper;
import 'package:unit_testing/unit_testing.dart';

void main() {
  mapper.initializeJsonMapper();
  final typeInfo = JsonMapper().typeInfoHandler.getTypeInfo(Color);
  print('Color isEnum: ${typeInfo.isEnum}');
}
