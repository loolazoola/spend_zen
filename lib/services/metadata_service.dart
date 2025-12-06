import 'package:ogp_data_extract/ogp_data_extract.dart';

class MetadataService {
  Future<OgpData?> fetchMetadata(String url) async {
    try {
      final OgpData? data = await OgpDataExtract.execute(url);
      return data;
    } catch (e) {
      // Return null or basic data if fetch fails
      return null;
    }
  }
}
