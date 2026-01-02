import '../db/database_helper.dart';
import '../model/note_model.dart';

class DummyDataHelper {
  static final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  static Future<void> insertDummyNotes() async {
    final now = DateTime.now().toIso8601String();
    
    final dummyNotes = [
      Note(
        title: 'Welcome to Smart Notes! 📝',
        description: 'This is your first note. You can add images, edit content, and organize your thoughts here. Start creating amazing notes!',
        imagePath: null,
        createdAt: now,
        updatedAt: now,
      ),
      Note(
        title: 'Flutter Development Tips',
        description: 'Key points for Flutter development:\n\n1. Use StatefulWidget for dynamic UI\n2. Implement proper state management\n3. Follow Material Design guidelines\n4. Test on multiple devices\n5. Optimize app performance',
        imagePath: null,
        createdAt: now,
        updatedAt: now,
      ),
      Note(
        title: 'College Project Ideas 💡',
        description: 'Some interesting project ideas for college:\n\n• E-commerce App\n• Weather App\n• Todo List with Categories\n• Expense Tracker\n• Social Media App\n• Recipe Finder',
        imagePath: null,
        createdAt: now,
        updatedAt: now,
      ),
      Note(
        title: 'Important Reminder ⏰',
        description: 'Don\'t forget:\n\n- Submit assignment by Friday\n- Prepare for presentation\n- Review code before submission\n- Test all features thoroughly',
        imagePath: null,
        createdAt: now,
        updatedAt: now,
      ),
      Note(
        title: 'SQLite Database Notes',
        description: 'SQLite is perfect for local storage:\n\n✓ Lightweight and fast\n✓ No server required\n✓ ACID compliant\n✓ Supports CRUD operations\n✓ Great for mobile apps',
        imagePath: null,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    for (final note in dummyNotes) {
      await _dbHelper.insertNote(note);
    }
  }
}

