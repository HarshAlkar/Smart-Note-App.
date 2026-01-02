# CRUD Operations Documentation

## Overview
This document provides a comprehensive guide to all CRUD (Create, Read, Update, Delete) operations implemented in the Smart Notes & Gallery App. It includes code examples, usage locations, and database schema details.

---

## Table of Contents
1. [What is CRUD?](#what-is-crud)
2. [Database Schema](#database-schema)
3. [Database Helper Class](#database-helper-class)
4. [CREATE Operation](#create-operation)
5. [READ Operation](#read-operation)
6. [UPDATE Operation](#update-operation)
7. [DELETE Operation](#delete-operation)
8. [Complete Code Examples](#complete-code-examples)
9. [Usage Summary](#usage-summary)

---

## What is CRUD?

**CRUD** stands for the four basic operations of persistent storage:

- **C**reate - Insert new records into the database
- **R**ead - Retrieve/Query existing records from the database
- **U**pdate - Modify existing records in the database
- **D**elete - Remove records from the database

In this project, CRUD operations are performed on a `notes` table using SQLite database.

---

## Database Schema

### Table: `notes`

```sql
CREATE TABLE notes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  description TEXT,
  imagePath TEXT,
  createdAt TEXT NOT NULL,
  updatedAt TEXT NOT NULL
)
```

### Table Structure

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | INTEGER | PRIMARY KEY, AUTOINCREMENT | Unique identifier for each note |
| `title` | TEXT | NOT NULL | Title of the note |
| `description` | TEXT | NULLABLE | Description/content of the note |
| `imagePath` | TEXT | NULLABLE | File path to associated image |
| `createdAt` | TEXT | NOT NULL | ISO 8601 timestamp of creation |
| `updatedAt` | TEXT | NOT NULL | ISO 8601 timestamp of last update |

---

## Database Helper Class

**File:** `lib/db/database_helper.dart`

The `DatabaseHelper` class is a singleton that manages all database operations using the `sqflite` package.

```dart
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('notes.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textTypeNullable = 'TEXT';

    await db.execute('''
      CREATE TABLE notes (
        id $idType,
        title $textType,
        description $textTypeNullable,
        imagePath $textTypeNullable,
        createdAt $textType,
        updatedAt $textType
      )
    ''');
  }
}
```

---

## CREATE Operation

### Method: `insertNote(Note note)`

**Location:** `lib/db/database_helper.dart` (Lines 44-47)

**Purpose:** Inserts a new note into the database.

**Code:**
```dart
Future<int> insertNote(Note note) async {
  final db = await database;
  return await db.insert('notes', note.toMap());
}
```

**Parameters:**
- `note` (Note): The note object to insert

**Returns:**
- `Future<int>`: The ID of the newly inserted note

**SQL Equivalent:**
```sql
INSERT INTO notes (title, description, imagePath, createdAt, updatedAt)
VALUES (?, ?, ?, ?, ?)
```

### Usage Locations

#### 1. Add Note Screen
**File:** `lib/screens/add_note_screen.dart` (Lines 92-123)

**Code:**
```dart
Future<void> _saveNote() async {
  if (!_formKey.currentState!.validate()) {
    return;
  }

  setState(() => _isSaving = true);

  try {
    final now = DateTime.now().toIso8601String();

    final note = Note(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      imagePath: _selectedImage?.path,
      createdAt: now,
      updatedAt: now,
    );

    await _dbHelper.insertNote(note);

    if (mounted) {
      Navigator.pop(context, true);
    }
  } catch (e) {
    setState(() => _isSaving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving note: $e')),
      );
    }
  }
}
```

**When it's called:**
- User fills the form in Add Note Screen
- Clicks "Save Note" button
- Form validation passes
- Note is created with title, description, optional image, and timestamps

#### 2. Dummy Data Helper
**File:** `lib/utils/dummy_data_helper.dart` (Lines 7-51)

**Code:**
```dart
static Future<void> insertDummyNotes() async {
  final now = DateTime.now().toIso8601String();
  
  final dummyNotes = [
    Note(
      title: 'Welcome to Smart Notes! 📝',
      description: 'This is your first note...',
      imagePath: null,
      createdAt: now,
      updatedAt: now,
    ),
    // ... more dummy notes
  ];

  for (final note in dummyNotes) {
    await _dbHelper.insertNote(note);
  }
}
```

**When it's called:**
- App first launch (one-time initialization)
- Creates 5 sample notes for demonstration

---

## READ Operation

### Method 1: `getAllNotes()`

**Location:** `lib/db/database_helper.dart` (Lines 49-56)

**Purpose:** Retrieves all notes from the database, ordered by most recently updated.

**Code:**
```dart
Future<List<Note>> getAllNotes() async {
  final db = await database;
  final result = await db.query(
    'notes',
    orderBy: 'updatedAt DESC',
  );
  return result.map((map) => Note.fromMap(map)).toList();
}
```

**Returns:**
- `Future<List<Note>>`: List of all notes sorted by updatedAt descending

**SQL Equivalent:**
```sql
SELECT * FROM notes ORDER BY updatedAt DESC
```

### Method 2: `getNote(int id)`

**Location:** `lib/db/database_helper.dart` (Lines 58-70)

**Purpose:** Retrieves a single note by its ID.

**Code:**
```dart
Future<Note?> getNote(int id) async {
  final db = await database;
  final maps = await db.query(
    'notes',
    where: 'id = ?',
    whereArgs: [id],
  );

  if (maps.isNotEmpty) {
    return Note.fromMap(maps.first);
  }
  return null;
}
```

**Parameters:**
- `id` (int): The ID of the note to retrieve

**Returns:**
- `Future<Note?>`: The note if found, null otherwise

**SQL Equivalent:**
```sql
SELECT * FROM notes WHERE id = ?
```

### Usage Locations

#### 1. Home Screen - Load All Notes
**File:** `lib/screens/home_screen.dart` (Lines 97-116)

**Code:**
```dart
Future<void> _loadNotes() async {
  setState(() => _isLoading = true);
  
  try {
    final notes = await _dbHelper.getAllNotes();
    setState(() {
      _notes = notes;
      _filteredNotes = List.from(notes);
      _isLoading = false;
    });
    _applySort();
  } catch (e) {
    setState(() => _isLoading = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading notes: $e')),
      );
    }
  }
}
```

**When it's called:**
- Screen initialization (`initState`)
- After adding a new note
- After updating a note
- After deleting a note
- Pull-to-refresh gesture
- App returns from background

**Display:**
- Notes are displayed in a `ListView` using `NoteCard` widgets
- Supports search and sorting (latest, oldest, alphabetical)

---

## UPDATE Operation

### Method: `updateNote(Note note)`

**Location:** `lib/db/database_helper.dart` (Lines 72-80)

**Purpose:** Updates an existing note in the database.

**Code:**
```dart
Future<int> updateNote(Note note) async {
  final db = await database;
  return await db.update(
    'notes',
    note.toMap(),
    where: 'id = ?',
    whereArgs: [note.id],
  );
}
```

**Parameters:**
- `note` (Note): The note object with updated values (must include id)

**Returns:**
- `Future<int>`: Number of rows affected (should be 1 if successful)

**SQL Equivalent:**
```sql
UPDATE notes 
SET title = ?, description = ?, imagePath = ?, updatedAt = ?
WHERE id = ?
```

### Usage Locations

#### Edit Note Screen
**File:** `lib/screens/edit_note_screen.dart` (Lines 108-147)

**Code:**
```dart
Future<void> _updateNote() async {
  if (!_formKey.currentState!.validate()) {
    return;
  }

  setState(() => _isSaving = true);

  try {
    final now = DateTime.now().toIso8601String();

    String? imagePath;
    if (_imageRemoved) {
      imagePath = null;
    } else if (_selectedImage != null) {
      imagePath = _selectedImage!.path;
    } else {
      imagePath = widget.note.imagePath;
    }

    final updatedNote = widget.note.copy(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      imagePath: imagePath,
      updatedAt: now,
    );

    await _dbHelper.updateNote(updatedNote);

    if (mounted) {
      Navigator.pop(context, true);
    }
  } catch (e) {
    setState(() => _isSaving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating note: $e')),
      );
    }
  }
}
```

**When it's called:**
- User opens Edit Note Screen from Home Screen
- User modifies title, description, or image
- User clicks "Update Note" button
- Form validation passes
- Note is updated with new values and current timestamp

**Features:**
- Preserves original `createdAt` timestamp
- Updates `updatedAt` timestamp
- Handles image removal/replacement
- Uses `copy()` method to create updated note object

---

## DELETE Operation

### Method 1: `deleteNote(int id)`

**Location:** `lib/db/database_helper.dart` (Lines 82-85)

**Purpose:** Deletes a single note by its ID.

**Code:**
```dart
Future<int> deleteNote(int id) async {
  final db = await database;
  return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
}
```

**Parameters:**
- `id` (int): The ID of the note to delete

**Returns:**
- `Future<int>`: Number of rows deleted (should be 1 if successful)

**SQL Equivalent:**
```sql
DELETE FROM notes WHERE id = ?
```

### Method 2: `clearAllNotes()`

**Location:** `lib/db/database_helper.dart` (Lines 87-90)

**Purpose:** Deletes all notes from the database.

**Code:**
```dart
Future<int> clearAllNotes() async {
  final db = await database;
  return await db.delete('notes');
}
```

**Returns:**
- `Future<int>`: Number of rows deleted

**SQL Equivalent:**
```sql
DELETE FROM notes
```

### Usage Locations

#### 1. Edit Note Screen - Delete Single Note
**File:** `lib/screens/edit_note_screen.dart` (Lines 149-196)

**Code:**
```dart
Future<void> _deleteNote() async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete Note'),
      content: const Text('Are you sure you want to delete this note? This action cannot be undone.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: const Text(
            'Delete',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ),
  );

  if (confirm == true) {
    setState(() => _isSaving = true);

    try {
      await _dbHelper.deleteNote(widget.note.id!);

      if (mounted) {
        Navigator.pop(context, 'deleted');
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting note: $e')),
        );
      }
    }
  }
}
```

**When it's called:**
- User opens Edit Note Screen
- User clicks delete icon in AppBar
- User confirms deletion in AlertDialog
- Note is permanently deleted from database

**Safety Features:**
- Confirmation dialog before deletion
- Error handling with user feedback
- Navigation back to home screen after deletion

#### 2. Settings Screen - Clear All Notes
**File:** `lib/screens/settings_screen.dart` (Lines 163-231)

**Code:**
```dart
Future<void> _clearAllNotes() async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Clear All Notes'),
      content: const Text(
        'Are you sure you want to delete all notes? '
        'This action cannot be undone and will permanently remove all your notes.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: const Text(
            'Delete All',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
  );

  if (confirm == true) {
    setState(() => _isClearing = true);

    try {
      final deletedCount = await _dbHelper.clearAllNotes();

      if (mounted) {
        setState(() => _isClearing = false);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              deletedCount > 0
                  ? '$deletedCount notes deleted successfully'
                  : 'No notes to delete',
            ),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 2),
          ),
        );
        
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            Navigator.pop(context);
          }
        });
      }
    } catch (e) {
      setState(() => _isClearing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error clearing notes: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
```

**When it's called:**
- User navigates to Settings Screen
- User taps "Clear All Notes" option
- User confirms deletion in AlertDialog
- All notes are permanently deleted from database

**Safety Features:**
- Warning message about permanent deletion
- Confirmation dialog
- Shows count of deleted notes
- Error handling

---

## Complete Code Examples

### Full Database Helper Implementation

```dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../model/note_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('notes.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textTypeNullable = 'TEXT';

    await db.execute('''
      CREATE TABLE notes (
        id $idType,
        title $textType,
        description $textTypeNullable,
        imagePath $textTypeNullable,
        createdAt $textType,
        updatedAt $textType
      )
    ''');
  }

  // CREATE
  Future<int> insertNote(Note note) async {
    final db = await database;
    return await db.insert('notes', note.toMap());
  }

  // READ - Get All
  Future<List<Note>> getAllNotes() async {
    final db = await database;
    final result = await db.query(
      'notes',
      orderBy: 'updatedAt DESC',
    );
    return result.map((map) => Note.fromMap(map)).toList();
  }

  // READ - Get Single
  Future<Note?> getNote(int id) async {
    final db = await database;
    final maps = await db.query(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Note.fromMap(maps.first);
    }
    return null;
  }

  // UPDATE
  Future<int> updateNote(Note note) async {
    final db = await database;
    return await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  // DELETE - Single
  Future<int> deleteNote(int id) async {
    final db = await database;
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  // DELETE - All
  Future<int> clearAllNotes() async {
    final db = await database;
    return await db.delete('notes');
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
```

### Note Model Class

```dart
class Note {
  final int? id;
  final String title;
  final String description;
  final String? imagePath;
  final String createdAt;
  final String updatedAt;

  Note({
    this.id,
    required this.title,
    required this.description,
    this.imagePath,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imagePath': imagePath,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String,
      imagePath: map['imagePath'] as String?,
      createdAt: map['createdAt'] as String,
      updatedAt: map['updatedAt'] as String,
    );
  }

  Note copy({
    int? id,
    String? title,
    String? description,
    String? imagePath,
    String? createdAt,
    String? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
```

---

## Usage Summary

### CRUD Operations Flow

```
┌─────────────────────────────────────────────────────────────┐
│                    CRUD Operations Flow                     │
└─────────────────────────────────────────────────────────────┘

CREATE (Insert)
├── Add Note Screen → insertNote() → Database
└── Dummy Data Helper → insertNote() → Database (on first launch)

READ (Select)
├── Home Screen → getAllNotes() → Display in ListView
└── (Future) Detail Screen → getNote(id) → Display single note

UPDATE (Modify)
└── Edit Note Screen → updateNote() → Database

DELETE (Remove)
├── Edit Note Screen → deleteNote(id) → Delete single note
└── Settings Screen → clearAllNotes() → Delete all notes
```

### File Locations

| Operation | Method | Database Helper | Usage Location |
|-----------|--------|----------------|----------------|
| **CREATE** | `insertNote()` | `lib/db/database_helper.dart:44` | `lib/screens/add_note_screen.dart:110`<br>`lib/utils/dummy_data_helper.dart:49` |
| **READ** | `getAllNotes()` | `lib/db/database_helper.dart:49` | `lib/screens/home_screen.dart:101` |
| **READ** | `getNote(id)` | `lib/db/database_helper.dart:58` | (Available for future use) |
| **UPDATE** | `updateNote()` | `lib/db/database_helper.dart:72` | `lib/screens/edit_note_screen.dart:134` |
| **DELETE** | `deleteNote(id)` | `lib/db/database_helper.dart:82` | `lib/screens/edit_note_screen.dart:182` |
| **DELETE** | `clearAllNotes()` | `lib/db/database_helper.dart:87` | `lib/screens/settings_screen.dart:196` |

### Operation Statistics

- **CREATE**: 2 usage locations
- **READ**: 1 primary usage location (getAllNotes)
- **UPDATE**: 1 usage location
- **DELETE**: 2 usage locations (single + bulk)

---

## Best Practices Implemented

1. **Singleton Pattern**: DatabaseHelper uses singleton pattern to ensure single database instance
2. **Error Handling**: All CRUD operations wrapped in try-catch blocks
3. **User Feedback**: SnackBar messages for success/error states
4. **Confirmation Dialogs**: Delete operations require user confirmation
5. **Data Validation**: Form validation before CREATE/UPDATE operations
6. **Timestamp Management**: Automatic createdAt and updatedAt handling
7. **Null Safety**: Proper handling of nullable fields (imagePath, description)
8. **State Management**: Proper setState calls for UI updates

---

## Dependencies

**Required Packages:**
```yaml
dependencies:
  sqflite: ^2.3.0              # SQLite database
  sqflite_common_ffi: ^2.3.0   # Desktop platform support
  path_provider: ^2.1.1         # Database path
  path: ^1.9.0                  # Path manipulation
```

---

## Testing CRUD Operations

### Manual Testing Steps

1. **CREATE Test:**
   - Open app → Tap "+" button
   - Fill form → Add image (optional) → Save
   - Verify note appears in home screen

2. **READ Test:**
   - Open app → Verify all notes load
   - Pull to refresh → Verify notes reload
   - Search notes → Verify filtering works

3. **UPDATE Test:**
   - Tap a note → Tap Edit
   - Modify title/description/image → Save
   - Verify changes appear in home screen

4. **DELETE Test:**
   - Tap a note → Tap Edit → Tap delete icon
   - Confirm deletion → Verify note removed
   - Settings → Clear All Notes → Confirm
   - Verify all notes deleted

---

## SQL Queries Reference

### CREATE
```sql
INSERT INTO notes (title, description, imagePath, createdAt, updatedAt)
VALUES ('My Note', 'Description here', NULL, '2025-12-01T10:00:00', '2025-12-01T10:00:00');
```

### READ (All)
```sql
SELECT * FROM notes ORDER BY updatedAt DESC;
```

### READ (Single)
```sql
SELECT * FROM notes WHERE id = 1;
```

### UPDATE
```sql
UPDATE notes 
SET title = 'Updated Title', description = 'Updated Description', updatedAt = '2025-12-01T11:00:00'
WHERE id = 1;
```

### DELETE (Single)
```sql
DELETE FROM notes WHERE id = 1;
```

### DELETE (All)
```sql
DELETE FROM notes;
```

---

## Conclusion

This project implements a complete CRUD system for managing notes:

✅ **CREATE** - Add new notes with title, description, and optional images  
✅ **READ** - Retrieve and display all notes with sorting  
✅ **UPDATE** - Modify existing notes with validation  
✅ **DELETE** - Remove single or all notes with confirmation  

All operations include proper error handling, user feedback, and follow Flutter best practices.

---

**Last Updated:** December 2025  
**Project:** Smart Notes & Gallery App  
**Technology:** Flutter + SQLite (sqflite)

