import 'dart:io' as io;
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'database.g.dart';

// ============ ENUM DEFINITIONS ============

/// Bildirim türü - UETS veya Fiziki
enum NotificationType {
  uets,     // Elektronik tebligat (15 gün kesin)
  physical, // Fiziki tebligat (7 gün kesin)
  manual,   // Manuel süre girişi
}

/// Görev durumu
enum TaskStatus {
  active,    // Aktif görev
  completed, // Tamamlandı
  cancelled, // İptal edildi
}

/// Dosya durumu
enum FileStatus {
  active,   // Açık dosya
  closed,   // Kapanmış dosya
  archived, // Arşivlenmiş
}

// ============ TABLE DEFINITIONS ============

/// Görevler tablosu - Süre takibi için ana tablo
class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  
  /// Görev açıklaması
  TextColumn get description => text().withLength(min: 1, max: 500)();
  
  /// Tebliğ/Başlangıç tarihi
  DateTimeColumn get startDate => dateTime()();
  
  /// Son tarih (hesaplanmış veya manuel)
  DateTimeColumn get dueDate => dateTime()();
  
  /// Süre (gün olarak)
  IntColumn get durationDays => integer().withDefault(const Constant(15))();
  
  /// Kesin süre mi? (Tatil günleri dahil) - isStrict yerine strictDeadline kullanıyoruz
  BoolColumn get strictDeadline => boolean().withDefault(const Constant(true))();
  
  /// Bildirim türü
  IntColumn get notificationType => intEnum<NotificationType>()();
  
  /// Görev durumu
  IntColumn get status => intEnum<TaskStatus>().withDefault(Constant(TaskStatus.active.index))();
  
  /// Hatırlatma saati (dakika olarak, örn: 540 = 09:00)
  IntColumn get reminderTime => integer().withDefault(const Constant(540))();
  
  /// Günlük hatırlatma aktif mi?
  BoolColumn get dailyReminder => boolean().withDefault(const Constant(true))();
  
  /// İlişkili dosya ID
  IntColumn get fileId => integer().nullable().references(Files, #id)();
  
  /// Oluşturulma tarihi
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  
  /// Güncellenme tarihi
  DateTimeColumn get updatedAt => dateTime().nullable()();
  
  /// Tamamlanma tarihi
  DateTimeColumn get completedAt => dateTime().nullable()();
}

/// Dosyalar (Davalar) tablosu
class Files extends Table {
  IntColumn get id => integer().autoIncrement()();
  
  /// Dosya numarası (Esas No vb.)
  TextColumn get fileNumber => text().withLength(min: 1, max: 100)();
  
  /// Mahkeme/Kurum adı
  TextColumn get courtName => text().nullable().withLength(max: 200)();
  
  /// Müvekkil adı
  TextColumn get clientName => text().withLength(min: 1, max: 200)();
  
  /// Karşı taraf
  TextColumn get opposingParty => text().nullable().withLength(max: 200)();
  
  /// Dosya açıklaması
  TextColumn get description => text().nullable()();
  
  /// Dosya durumu
  IntColumn get status => intEnum<FileStatus>().withDefault(Constant(FileStatus.active.index))();
  
  /// Renk etiketi (hex color)
  TextColumn get colorTag => text().nullable().withLength(max: 7)();
  
  /// Oluşturulma tarihi
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  
  /// Güncellenme tarihi
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

/// Belgeler tablosu - OCR taranmış belgeler
class Documents extends Table {
  IntColumn get id => integer().autoIncrement()();
  
  /// İlişkili dosya ID
  IntColumn get fileId => integer().references(Files, #id)();
  
  /// Belge adı
  TextColumn get name => text().withLength(min: 1, max: 200)();
  
  /// Dosya yolu (local storage)
  TextColumn get filePath => text()();
  
  /// Thumbnail yolu
  TextColumn get thumbnailPath => text().nullable()();
  
  /// OCR ile çıkarılan metin
  TextColumn get ocrText => text().nullable()();
  
  /// OCR tamamlandı mı?
  BoolColumn get ocrCompleted => boolean().withDefault(const Constant(false))();
  
  /// Dosya boyutu (bytes)
  IntColumn get fileSize => integer().nullable()();
  
  /// Mime type
  TextColumn get mimeType => text().nullable().withLength(max: 100)();
  
  /// Oluşturulma tarihi
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Notlar tablosu
class Notes extends Table {
  IntColumn get id => integer().autoIncrement()();
  
  /// İlişkili dosya ID
  IntColumn get fileId => integer().references(Files, #id)();
  
  /// İlişkili görev ID (opsiyonel)
  IntColumn get taskId => integer().nullable().references(Tasks, #id)();
  
  /// Not içeriği
  TextColumn get content => text()();
  
  /// Önemli mi?
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  
  /// Oluşturulma tarihi
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  
  /// Güncellenme tarihi
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

/// Sesli Notlar tablosu
class AudioNotes extends Table {
  IntColumn get id => integer().autoIncrement()();
  
  /// İlişkili dosya ID
  IntColumn get fileId => integer().references(Files, #id)();
  
  /// İlişkili görev ID (opsiyonel)
  IntColumn get taskId => integer().nullable().references(Tasks, #id)();
  
  /// Sesli not başlığı
  TextColumn get title => text().withLength(min: 1, max: 200)();
  
  /// Ses dosyası yolu
  TextColumn get filePath => text()();
  
  /// Ses süresi (saniye)
  IntColumn get durationSeconds => integer()();
  
  /// Transkript (opsiyonel - speech to text)
  TextColumn get transcript => text().nullable()();
  
  /// Oluşturulma tarihi
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// ============ DATABASE CLASS ============

@DriftDatabase(tables: [Tasks, Files, Documents, Notes, AudioNotes])
class AppDatabase extends _$AppDatabase {
  AppDatabase._internal(super.e);
  
  static AppDatabase? _instance;
  
  /// Singleton instance
  static AppDatabase get instance {
    _instance ??= AppDatabase._internal(_openConnection());
    return _instance!;
  }
  
  /// Veritabanı şema versiyonu
  @override
  int get schemaVersion => 2;
  
  /// Migration işlemleri
  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.createTable(audioNotes);
        }
      },
    );
  }
  
  // ============ TASK QUERIES ============
  
  /// Tüm aktif görevleri getir
  Future<List<Task>> getActiveTasks() {
    return (select(tasks)
      ..where((t) => t.status.equalsValue(TaskStatus.active))
      ..orderBy([(t) => OrderingTerm.asc(t.dueDate)]))
        .get();
  }
  
  /// Gecikmiş görevleri getir
  Future<List<Task>> getOverdueTasks() {
    final now = DateTime.now();
    return (select(tasks)
      ..where((t) => 
        t.status.equalsValue(TaskStatus.active) & 
        t.dueDate.isSmallerThanValue(now)))
        .get();
  }
  
  /// Bugün biten görevleri getir
  Future<List<Task>> getTodayTasks() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    
    return (select(tasks)
      ..where((t) => 
        t.status.equalsValue(TaskStatus.active) & 
        t.dueDate.isBiggerOrEqualValue(startOfDay) &
        t.dueDate.isSmallerThanValue(endOfDay)))
        .get();
  }
  
  /// Acil görevleri getir (3 gün içinde biten)
  Future<List<Task>> getUrgentTasks() {
    final now = DateTime.now();
    final threeDaysLater = now.add(const Duration(days: 3));
    
    return (select(tasks)
      ..where((t) => 
        t.status.equalsValue(TaskStatus.active) & 
        t.dueDate.isSmallerOrEqualValue(threeDaysLater)))
        .get();
  }
  
  /// Görev oluştur
  Future<int> createTask(TasksCompanion task) {
    return into(tasks).insert(task);
  }
  
  /// Görev güncelle
  Future<bool> updateTask(Task task) {
    return update(tasks).replace(task);
  }
  
  /// Görevi tamamla
  Future<int> completeTask(int taskId) {
    return (update(tasks)..where((t) => t.id.equals(taskId)))
      .write(TasksCompanion(
        status: const Value(TaskStatus.completed),
        completedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ));
  }
  
  // ============ FILE QUERIES ============
  
  /// Tüm aktif dosyaları getir
  Future<List<File>> getActiveFiles() {
    return (select(files)
      ..where((f) => f.status.equalsValue(FileStatus.active))
      ..orderBy([(f) => OrderingTerm.desc(f.createdAt)]))
        .get();
  }
  
  /// Dosya oluştur
  Future<int> createFile(FilesCompanion file) {
    return into(files).insert(file);
  }
  
  /// Dosya güncelle
  Future<bool> updateFile(File file) {
    return update(files).replace(file);
  }
  
  // ============ DOCUMENT QUERIES ============
  
  /// Dosyaya ait belgeleri getir
  Future<List<Document>> getDocumentsForFile(int fileId) {
    return (select(documents)
      ..where((d) => d.fileId.equals(fileId))
      ..orderBy([(d) => OrderingTerm.desc(d.createdAt)]))
        .get();
  }
  
  /// OCR metni ile belge ara
  Future<List<Document>> searchDocuments(String query) {
    return (select(documents)
      ..where((d) => d.ocrText.contains(query)))
        .get();
  }
  
  /// Belge oluştur
  Future<int> createDocument(DocumentsCompanion document) {
    return into(documents).insert(document);
  }
  
  /// OCR sonucunu güncelle
  Future<int> updateDocumentOcr(int documentId, String ocrText) {
    return (update(documents)..where((d) => d.id.equals(documentId)))
      .write(DocumentsCompanion(
        ocrText: Value(ocrText),
        ocrCompleted: const Value(true),
      ));
  }
  
  // ============ NOTE QUERIES ============
  
  /// Dosyaya ait notları getir
  Future<List<Note>> getNotesForFile(int fileId) {
    return (select(notes)
      ..where((n) => n.fileId.equals(fileId))
      ..orderBy([
        (n) => OrderingTerm.desc(n.isPinned),
        (n) => OrderingTerm.desc(n.createdAt),
      ]))
        .get();
  }
  
  /// Not oluştur
  Future<int> createNote(NotesCompanion note) {
    return into(notes).insert(note);
  }
  
  /// Not güncelle
  Future<bool> updateNote(Note note) {
    return update(notes).replace(note);
  }
  
  /// Not sil
  Future<int> deleteNote(int noteId) {
    return (delete(notes)..where((n) => n.id.equals(noteId))).go();
  }
  
  // ============ AUDIO NOTE QUERIES ============
  
  /// Dosyaya ait sesli notları getir
  Future<List<AudioNote>> getAudioNotesForFile(int fileId) {
    return (select(audioNotes)
      ..where((a) => a.fileId.equals(fileId))
      ..orderBy([(a) => OrderingTerm.desc(a.createdAt)]))
        .get();
  }
  
  /// Sesli not oluştur
  Future<int> createAudioNote(AudioNotesCompanion audioNote) {
    return into(audioNotes).insert(audioNote);
  }
  
  /// Sesli not sil
  Future<int> deleteAudioNote(int audioNoteId) {
    return (delete(audioNotes)..where((a) => a.id.equals(audioNoteId))).go();
  }
  
  /// Sesli not transkriptini güncelle
  Future<int> updateAudioNoteTranscript(int audioNoteId, String transcript) {
    return (update(audioNotes)..where((a) => a.id.equals(audioNoteId)))
      .write(AudioNotesCompanion(
        transcript: Value(transcript),
      ));
  }
  
  // ============ STATISTICS ============
  
  /// Dashboard istatistikleri
  Future<Map<String, int>> getDashboardStats() async {
    final activeTasks = await (select(tasks)
      ..where((t) => t.status.equalsValue(TaskStatus.active)))
        .get();
    
    final now = DateTime.now();
    final overdue = activeTasks.where((t) => t.dueDate.isBefore(now)).length;
    final today = activeTasks.where((t) {
      final dueDate = t.dueDate;
      return dueDate.year == now.year && 
             dueDate.month == now.month && 
             dueDate.day == now.day;
    }).length;
    final urgent = activeTasks.where((t) {
      final daysLeft = t.dueDate.difference(now).inDays;
      return daysLeft > 0 && daysLeft <= 3;
    }).length;
    
    return {
      'total': activeTasks.length,
      'overdue': overdue,
      'today': today,
      'urgent': urgent,
    };
  }
}

/// Veritabanı bağlantısını aç
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = io.File(p.join(dbFolder.path, 'avukat.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
