class DocumentModel {
  final String id;
  final String name;
  final String size;
  DocumentModel({
    required this.id,
    required this.name,
    required this.size
});
  factory DocumentModel.fromJson(Map<String,dynamic>json) {
return DocumentModel(id: json["id"], name: json["name"], size: json["size"]);

  }
}