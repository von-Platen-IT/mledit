/// Current state of the markdown editor.
///
/// Tracks all editor-specific state including content, cursor position,
/// selection, and metadata. Immutable — use [copyWith] for modifications.
class EditorState {
  final String? currentFilePath;
  final String editorContent;
  final int cursorPosition;
  final int? selectionStart;
  final int? selectionEnd;
  final bool isModified;
  final int wordCount;
  final int lineCount;

  const EditorState({
    this.currentFilePath,
    required this.editorContent,
    required this.cursorPosition,
    this.selectionStart,
    this.selectionEnd,
    required this.isModified,
    required this.wordCount,
    required this.lineCount,
  });

  /// Creates an initial empty [EditorState].
  factory EditorState.initial() {
    return const EditorState(
      editorContent: '',
      cursorPosition: 0,
      isModified: false,
      wordCount: 0,
      lineCount: 0,
    );
  }

  /// Creates an [EditorState] from content string, computing metadata.
  factory EditorState.fromContent(String content, {String? filePath}) {
    return EditorState(
      currentFilePath: filePath,
      editorContent: content,
      cursorPosition: content.length,
      isModified: false,
      wordCount: _countWords(content),
      lineCount: _countLines(content),
    );
  }

  /// Returns a copy with the given fields replaced.
  EditorState copyWith({
    String? currentFilePath,
    String? editorContent,
    int? cursorPosition,
    int? selectionStart,
    int? selectionEnd,
    bool? isModified,
    int? wordCount,
    int? lineCount,
  }) {
    return EditorState(
      currentFilePath: currentFilePath ?? this.currentFilePath,
      editorContent: editorContent ?? this.editorContent,
      cursorPosition: cursorPosition ?? this.cursorPosition,
      selectionStart: selectionStart ?? this.selectionStart,
      selectionEnd: selectionEnd ?? this.selectionEnd,
      isModified: isModified ?? this.isModified,
      wordCount: wordCount ?? this.wordCount,
      lineCount: lineCount ?? this.lineCount,
    );
  }

  /// Creates an updated state reflecting new content.
  EditorState withContent(String newContent) {
    return copyWith(
      editorContent: newContent,
      isModified: true,
      wordCount: _countWords(newContent),
      lineCount: _countLines(newContent),
    );
  }

  static int _countWords(String text) {
    if (text.trim().isEmpty) return 0;
    return text.trim().split(RegExp(r'\s+')).length;
  }

  static int _countLines(String text) {
    if (text.isEmpty) return 0;
    return '\n'.allMatches(text).length + 1;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EditorState &&
          runtimeType == other.runtimeType &&
          currentFilePath == other.currentFilePath &&
          editorContent == other.editorContent &&
          cursorPosition == other.cursorPosition &&
          selectionStart == other.selectionStart &&
          selectionEnd == other.selectionEnd &&
          isModified == other.isModified &&
          wordCount == other.wordCount &&
          lineCount == other.lineCount;

  @override
  int get hashCode => Object.hash(
    currentFilePath,
    editorContent,
    cursorPosition,
    selectionStart,
    selectionEnd,
    isModified,
    wordCount,
    lineCount,
  );
}
