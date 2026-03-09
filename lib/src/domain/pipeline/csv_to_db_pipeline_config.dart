class CsvToDbPipelineConfig {
  const CsvToDbPipelineConfig({
    required this.sourcePath,
    required this.outputDbPath,
    required this.tagMappings,
    this.minFields = 2,
  });

  final String sourcePath;
  final String outputDbPath;
  final Map<String, String> tagMappings;
  final int minFields;
}
