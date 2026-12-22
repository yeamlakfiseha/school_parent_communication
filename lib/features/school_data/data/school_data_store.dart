export 'school_data_store_contract.dart';
export 'school_data_store_stub.dart'
    if (dart.library.io) 'school_data_store_io.dart'
    if (dart.library.html) 'school_data_store_web.dart';
