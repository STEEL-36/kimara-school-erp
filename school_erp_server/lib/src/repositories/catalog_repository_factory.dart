import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/in_memory_catalog_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/domain_relational_catalog_store.dart';
import 'package:school_erp_server/src/repositories/repository_factory.dart';

CatalogStore buildCatalogStore(DotEnv env) {
  if (useMysqlRepositories(env)) {
    return DomainRelationalCatalogStore(MysqlDatabase.shared(env));
  }
  return InMemoryCatalogRepository();
}
