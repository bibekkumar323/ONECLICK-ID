import 'package:flutter_test/flutter_test.dart';
import 'package:oneclick_id/main.dart';

void main() {
  group('DocItem', () {
    test('creates DocItem with all required fields', () {
      final doc = DocItem(
        id: 'test-1',
        title: 'My Passport',
        category: 'Passport',
        filePath: '/path/to/file.jpg',
        fileType: 'image',
        isQuickShow: false,
      );

      expect(doc.id, 'test-1');
      expect(doc.title, 'My Passport');
      expect(doc.category, 'Passport');
      expect(doc.filePath, '/path/to/file.jpg');
      expect(doc.fileType, 'image');
      expect(doc.isQuickShow, false);
    });

    test('creates DocItem with default isQuickShow', () {
      final doc = DocItem(
        id: 'test-2',
        title: 'My License',
        category: 'Driving Licence',
        filePath: '/path/to/file.pdf',
        fileType: 'pdf',
      );

      expect(doc.isQuickShow, false);
    });

    test('converts DocItem to Map', () {
      final doc = DocItem(
        id: 'test-3',
        title: 'My Certificate',
        category: 'Certificates',
        filePath: '/path/to/cert.pdf',
        fileType: 'pdf',
        isQuickShow: true,
      );

      final map = doc.toMap();

      expect(map['id'], 'test-3');
      expect(map['title'], 'My Certificate');
      expect(map['category'], 'Certificates');
      expect(map['filePath'], '/path/to/cert.pdf');
      expect(map['fileType'], 'pdf');
      expect(map['isQuickShow'], true);
    });

    test('creates DocItem from Map', () {
      final map = {
        'id': 'test-4',
        'title': 'My ID',
        'category': 'National ID',
        'filePath': '/path/to/id.jpg',
        'fileType': 'image',
        'isQuickShow': true,
      };

      final doc = DocItem.fromMap(map);

      expect(doc.id, 'test-4');
      expect(doc.title, 'My ID');
      expect(doc.category, 'National ID');
      expect(doc.filePath, '/path/to/id.jpg');
      expect(doc.fileType, 'image');
      expect(doc.isQuickShow, true);
    });

    test('handles missing fields in Map with defaults', () {
      final map = {
        'id': 'test-5',
        'title': 'Incomplete',
      };

      final doc = DocItem.fromMap(map);

      expect(doc.id, 'test-5');
      expect(doc.title, 'Incomplete');
      expect(doc.category, 'Other');
      expect(doc.filePath, '');
      expect(doc.fileType, 'image');
      expect(doc.isQuickShow, false);
    });

    test('roundtrip: toMap and fromMap preserve data', () {
      final original = DocItem(
        id: 'test-6',
        title: 'Roundtrip Test',
        category: 'BRP / Residence',
        filePath: '/path/to/brp.pdf',
        fileType: 'pdf',
        isQuickShow: false,
      );

      final map = original.toMap();
      final restored = DocItem.fromMap(map);

      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.category, original.category);
      expect(restored.filePath, original.filePath);
      expect(restored.fileType, original.fileType);
      expect(restored.isQuickShow, original.isQuickShow);
    });
  });
}
