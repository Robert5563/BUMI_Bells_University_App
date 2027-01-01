import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class EventModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final DateTime eventDate;
  final String? location;
  final String category; // 'academic' | 'social' | 'sports' | 'ceremony' | 'other'
  final List<String> departments; // empty = university-wide
  final String createdBy;
  final DateTime createdAt;

  const EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.eventDate,
    this.location,
    this.category = 'other',
    this.departments = const [],
    required this.createdBy,
    required this.createdAt,
  });

  bool get isUniversityWide => departments.isEmpty;

  bool get isUpcoming => eventDate.isAfter(DateTime.now());
  bool get isToday {
    final now = DateTime.now();
    return eventDate.year == now.year &&
        eventDate.month == now.month &&
        eventDate.day == now.day;
  }

  factory EventModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EventModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      eventDate: (data['eventDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      location: data['location'] as String?,
      category: data['category'] as String? ?? 'other',
      departments: List<String>.from(data['departments'] as List? ?? []),
      createdBy: data['createdBy'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'eventDate': Timestamp.fromDate(eventDate),
      'location': location,
      'category': category,
      'departments': departments,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  @override
  List<Object?> get props =>
      [id, title, description, eventDate, location, category, departments];
}
