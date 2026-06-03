import 'package:equatable/equatable.dart';

class UploadedDocument extends Equatable {
  const UploadedDocument({
    required this.name,
    required this.extension,
    required this.sizeInBytes,
    this.path,
    this.bytes,
  });

  final String name;
  final String? path;
  final String extension;
  final int sizeInBytes;
  final List<int>? bytes;

  @override
  List<Object?> get props => <Object?>[
    name,
    path,
    extension,
    sizeInBytes,
    bytes,
  ];
}
