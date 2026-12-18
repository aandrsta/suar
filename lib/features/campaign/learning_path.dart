enum LearningPath {
  devops('DevOps', 'Linux, Git, Docker dan CI/CD', 'campaign', 8),
  web('Web Dev', 'PHP dan Laravel', 'web', 4);

  final String label, subjects, folder;
  final int chapterCount;
  const LearningPath(this.label, this.subjects, this.folder, this.chapterCount);

  // Keep original DevOps saves readable, including old attempt history.
  String storageKey(String id) => this == devops ? id : 'web:$id';
}
