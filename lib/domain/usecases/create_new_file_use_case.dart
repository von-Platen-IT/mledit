import '../../data/models/markdown_file.dart';
import '../../data/repositories/file_repository.dart';

/// Use case for creating a new empty markdown file.
///
/// Creates an in-memory [MarkdownFile] that has not been saved to disk yet.
class CreateNewFileUseCase {
  final FileRepository _fileRepository;

  CreateNewFileUseCase(this._fileRepository);

  /// Executes the creation of a new empty markdown file.
  ///
  /// Returns a new [MarkdownFile] with empty content and no file path.
  MarkdownFile execute() {
    return _fileRepository.createNewFile();
  }
}
