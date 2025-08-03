import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Isay import karein
import 'package:rxdart/rxdart.dart';

// Models ko import karein
import '../models/supervisor.dart';
import '../models/foreman.dart';
import '../models/vehicle.dart';
import '../models/driver.dart';
import '../models/attendance_log.dart';
import '../models/inventory_item.dart';
import '../models/labour.dart';
import '../models/complaint.dart';
import '../models/daily_complaint_entry.dart';
import '../models/area_profile.dart';
import '../models/enriched_supervisor.dart';

class AppDataService extends ChangeNotifier {
  // Firebase Firestore ka instance
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Generic function for all collection streams (DRY Principle)
  Stream<List<T>> _getCollectionStream<T>({
    required String collectionPath,
    required T Function(Map<String, dynamic> data, String id) fromJson,
  }) {
    return _db
        .collection(collectionPath)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => fromJson(doc.data(), doc.id)).toList(),
        );
  }

  // Generic function for CRUD operations (DRY Principle)
  Future<void> _addDocument<T>({
    required String collectionPath,
    required Map<String, dynamic> data,
  }) async {
    await _db.collection(collectionPath).add(data);
  }

  Future<void> _updateDocument<T>({
    required String collectionPath,
    required String documentId,
    required Map<String, dynamic> data,
  }) async {
    await _db.collection(collectionPath).doc(documentId).update(data);
  }

  Future<void> _deleteDocument({
    required String collectionPath,
    required String documentId,
  }) async {
    await _db.collection(collectionPath).doc(documentId).delete();
  }

  // --- Supervisor Functions ---

  // Data ko Firestore se real-time mein hasil karna
  Stream<List<Supervisor>> getSupervisorsStream() {
    return _getCollectionStream<Supervisor>(
      collectionPath: 'supervisors',
      fromJson: Supervisor.fromJson,
    );
  }

  // Naya supervisor Firestore mein add karna
  Future<void> addSupervisor(Supervisor supervisor) async {
    await _addDocument(
      collectionPath: 'supervisors',
      data: supervisor.toJson(),
    );
  }

  // Supervisor ko update karna
  Future<void> updateSupervisor(Supervisor supervisor) async {
    await _updateDocument(
      collectionPath: 'supervisors',
      documentId: supervisor.id,
      data: supervisor.toJson(),
    );
  }

  // Supervisor ko delete karna
  Future<void> deleteSupervisor(String supervisorId) async {
    await _deleteDocument(
      collectionPath: 'supervisors',
      documentId: supervisorId,
    );
  }

  // --- Area Functions ---

  // Data ko Firestore se real-time mein hasil karna
  Stream<List<AreaProfile>> getAreasStream() {
    return _getCollectionStream<AreaProfile>(
      collectionPath: 'areas',
      fromJson: AreaProfile.fromJson,
    );
  }

  // Naya area Firestore mein add karna
  Future<void> addArea(AreaProfile area) async {
    await _addDocument(collectionPath: 'areas', data: area.toJson());
  }

  // Area ko update karna
  Future<void> updateArea(AreaProfile area) async {
    await _updateDocument(
      collectionPath: 'areas',
      documentId: area.id,
      data: area.toJson(),
    );
  }

  // Area ko delete karna
  Future<void> deleteArea(String areaId) async {
    await _deleteDocument(collectionPath: 'areas', documentId: areaId);
  }

  // --- Enriched Supervisor Functions ---

  // Get enriched supervisors with area information
  Stream<List<EnrichedSupervisor>> getEnrichedSupervisorsStream() {
    // Pehle dono collections se streams hasil karein
    Stream<List<Supervisor>> supervisorsStream = _db
        .collection('supervisors')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Supervisor.fromJson(doc.data(), doc.id))
            .toList());

    Stream<List<AreaProfile>> areasStream = _db
        .collection('areas')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AreaProfile.fromJson(doc.data(), doc.id))
            .toList());

    // RxDart ka jadu: in dono streams ko jorein
    return Rx.combineLatest2(
      supervisorsStream,
      areasStream,
      (List<Supervisor> supervisors, List<AreaProfile> areas) {
        // Areas ki list ko ek map mein convert karein taake dhoondna aasan ho
        final areaMap = {for (var area in areas) area.id: area};
        
        // Default Area (agar kisi supervisor ka area na mile)
        final unknownArea = AreaProfile(id: '', name_en: 'Unassigned', name_ar: 'غير معين');

        // Har supervisor ke saath uska area ka poora profile jorein
        return supervisors.map((supervisor) {
          return EnrichedSupervisor(
            supervisor: supervisor,
            area: areaMap[supervisor.areaId] ?? unknownArea,
          );
        }).toList();
      },
    );
  }

  // --- Foreman Functions ---

  // Data ko Firestore se real-time mein hasil karna
  Stream<List<Foreman>> getForemenStream() {
    return _getCollectionStream<Foreman>(
      collectionPath: 'foremen',
      fromJson: Foreman.fromJson,
    );
  }

  // Naya foreman Firestore mein add karna
  Future<void> addForeman(Foreman foreman) async {
    await _addDocument(collectionPath: 'foremen', data: foreman.toJson());
  }

  // Foreman ko update karna
  Future<void> updateForeman(Foreman foreman) async {
    await _updateDocument(
      collectionPath: 'foremen',
      documentId: foreman.id,
      data: foreman.toJson(),
    );
  }

  // Foreman ko delete karna
  Future<void> deleteForeman(String foremanId) async {
    await _deleteDocument(collectionPath: 'foremen', documentId: foremanId);
  }

  // --- Vehicle Functions ---

  // Data ko Firestore se real-time mein hasil karna
  Stream<List<Vehicle>> getVehiclesStream() {
    return _getCollectionStream<Vehicle>(
      collectionPath: 'vehicles',
      fromJson: Vehicle.fromJson,
    );
  }

  // Naya vehicle Firestore mein add karna
  Future<void> addVehicle(Vehicle vehicle) async {
    await _addDocument(collectionPath: 'vehicles', data: vehicle.toJson());
  }

  // Vehicle ko update karna
  Future<void> updateVehicle(Vehicle vehicle) async {
    await _updateDocument(
      collectionPath: 'vehicles',
      documentId: vehicle.id,
      data: vehicle.toJson(),
    );
  }

  // Vehicle ko delete karna
  Future<void> deleteVehicle(String vehicleId) async {
    await _deleteDocument(collectionPath: 'vehicles', documentId: vehicleId);
  }

  // --- Driver Functions ---

  // Data ko Firestore se real-time mein hasil karna
  Stream<List<Driver>> getDriversStream() {
    return _getCollectionStream<Driver>(
      collectionPath: 'drivers',
      fromJson: Driver.fromJson,
    );
  }



  // Naya driver Firestore mein add karna
  Future<void> addDriver(Driver driver) async {
    await _addDocument(collectionPath: 'drivers', data: driver.toJson());
  }

  // Driver ko update karna
  Future<void> updateDriver(Driver driver) async {
    await _updateDocument(
      collectionPath: 'drivers',
      documentId: driver.id,
      data: driver.toJson(),
    );
  }

  // Driver ko delete karna
  Future<void> deleteDriver(String driverId) async {
    await _deleteDocument(collectionPath: 'drivers', documentId: driverId);
  }

  // --- Labour Functions ---

  // Data ko Firestore se real-time mein hasil karna
  Stream<List<Labour>> getLabourStream() {
    return _getCollectionStream<Labour>(
      collectionPath: 'labour',
      fromJson: Labour.fromJson,
    );
  }

  // Naya labour Firestore mein add karna
  Future<void> addLabour(Labour labour) async {
    await _addDocument(collectionPath: 'labour', data: labour.toJson());
  }

  // Labour ko update karna
  Future<void> updateLabour(Labour labour) async {
    await _updateDocument(
      collectionPath: 'labour',
      documentId: labour.id,
      data: labour.toJson(),
    );
  }

  // Labour ko delete karna
  Future<void> deleteLabour(String labourId) async {
    await _deleteDocument(collectionPath: 'labour', documentId: labourId);
  }

  // --- Complaint Functions ---

  // Data ko Firestore se real-time mein hasil karna
  Stream<List<Complaint>> getComplaintsStream() {
    return _getCollectionStream<Complaint>(
      collectionPath: 'complaints',
      fromJson: Complaint.fromJson,
    );
  }

  // Naya complaint Firestore mein add karna
  Future<void> addComplaint(Complaint complaint) async {
    await _addDocument(collectionPath: 'complaints', data: complaint.toJson());
  }

  // Complaint ko update karna
  Future<void> updateComplaint(Complaint complaint) async {
    await _updateDocument(
      collectionPath: 'complaints',
      documentId: complaint.id,
      data: complaint.toJson(),
    );
  }

  // Complaint ko delete karna
  Future<void> deleteComplaint(String complaintId) async {
    await _deleteDocument(
      collectionPath: 'complaints',
      documentId: complaintId,
    );
  }

  // --- Attendance Functions ---

  // Data ko Firestore se real-time mein hasil karna
  Stream<List<AttendanceLog>> getAttendanceStream() {
    return _getCollectionStream<AttendanceLog>(
      collectionPath: 'attendance_logs',
      fromJson: AttendanceLog.fromJson,
    );
  }

  // Naya attendance log Firestore mein add karna
  Future<void> addAttendanceLog(AttendanceLog log) async {
    await _addDocument(collectionPath: 'attendance_logs', data: log.toJson());
  }

  // --- Daily Complaint Entry Functions ---

  // Data ko Firestore se real-time mein hasil karna
  Stream<List<DailyComplaintEntry>> getDailyComplaintEntriesStream() {
    return _getCollectionStream<DailyComplaintEntry>(
      collectionPath: 'daily_complaint_entries',
      fromJson: DailyComplaintEntry.fromJson,
    );
  }

  // Naya daily complaint entry Firestore mein add karna
  Future<void> addDailyComplaintEntry(DailyComplaintEntry entry) async {
    await _addDocument(
      collectionPath: 'daily_complaint_entries',
      data: entry.toJson(),
    );
  }

  // Daily complaint entry ko update karna
  Future<void> updateDailyComplaintEntry(DailyComplaintEntry entry) async {
    await _updateDocument(
      collectionPath: 'daily_complaint_entries',
      documentId: entry.id,
      data: entry.toJson(),
    );
  }

  // Daily complaint entry ko delete karna
  Future<void> deleteDailyComplaintEntry(String entryId) async {
    await _deleteDocument(
      collectionPath: 'daily_complaint_entries',
      documentId: entryId,
    );
  }

  // --- Inventory Functions ---

  // Data ko Firestore se real-time mein hasil karna
  Stream<List<InventoryItem>> getInventoryStream() {
    return _getCollectionStream<InventoryItem>(
      collectionPath: 'inventory',
      fromJson: InventoryItem.fromJson,
    );
  }

  // Naya inventory item Firestore mein add karna
  Future<void> addInventoryItem(InventoryItem item) async {
    await _addDocument(collectionPath: 'inventory', data: item.toJson());
  }

  // Inventory item ko update karna
  Future<void> updateInventoryItem(InventoryItem item) async {
    await _updateDocument(
      collectionPath: 'inventory',
      documentId: item.id,
      data: item.toJson(),
    );
  }

  // Inventory item ko delete karna
  Future<void> deleteInventoryItem(String itemId) async {
    await _deleteDocument(collectionPath: 'inventory', documentId: itemId);
  }

  // --- Helper Functions for Reports ---

  // Area ke tamam Foremen hasil karna (NEW)
  Stream<List<Foreman>> getForemenForArea(String areaId) {
    return _db
        .collection('foremen')
        .where('areaId', isEqualTo: areaId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Foreman.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  // Supervisor ke tamam Foremen hasil karna (DEPRECATED - use getForemenForArea instead)
  Stream<List<Foreman>> getForemenForSupervisor(String supervisorId) {
    return _db
        .collection('foremen')
        .where('supervisorId', isEqualTo: supervisorId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Foreman.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  // Supervisor ke tamam Vehicles hasil karna
  Stream<List<Vehicle>> getVehiclesForSupervisor(String supervisorId) {
    return _db
        .collection('vehicles')
        .where('assignedSupervisorId', isEqualTo: supervisorId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Vehicle.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  // Supervisor ki Attendance hasil karna
  Stream<List<AttendanceLog>> getAttendanceForSupervisor(String supervisorId) {
    return _db
        .collection('attendance')
        .where('supervisorId', isEqualTo: supervisorId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AttendanceLog.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  // Supervisor ke complaints hasil karna
  Stream<List<Complaint>> getComplaintsForSupervisor(String supervisorId) {
    return _db
        .collection('complaints')
        .where('supervisorId', isEqualTo: supervisorId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Complaint.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  // Foreman ke labour hasil karna
  Stream<List<Labour>> getLabourForForeman(String foremanId) {
    return _db
        .collection('labour')
        .where('foremanId', isEqualTo: foremanId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Labour.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  // Foreman ke vehicles hasil karna
  Stream<List<Vehicle>> getVehiclesForForeman(String foremanId) {
    return _db
        .collection('vehicles')
        .where('assignedForemanId', isEqualTo: foremanId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Vehicle.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  // Ek makhsoos ID se ek supervisor hasil karna
  Stream<Supervisor> getSupervisorById(String id) {
    return _db
        .collection('supervisors')
        .doc(id)
        .snapshots()
        .map((doc) => Supervisor.fromJson(doc.data()!, doc.id));
  }

  // Complaint entry add ya update karna
  Future<void> addOrUpdateComplaintEntry(DailyComplaintEntry entry) async {
    await _db.collection('daily_complaint_entries').add(entry.toJson());
  }

  // Check if supervisor has marked attendance today
  Future<bool> hasMarkedAttendanceToday(String supervisorId) async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final query = await _db
        .collection('attendance_logs')
        .where('supervisorId', isEqualTo: supervisorId)
        .where('timestamp', isGreaterThanOrEqualTo: startOfDay)
        .where('timestamp', isLessThan: endOfDay)
        .get();

    return query.docs.isNotEmpty;
  }

  // Mark attendance for supervisor
  Future<void> markAttendance(
    String supervisorId,
    double latitude,
    double longitude,
  ) async {
    final attendanceLog = AttendanceLog(
      id: DateTime.now().toString(),
      supervisorId: supervisorId,
      timestamp: DateTime.now(),
      latitude: latitude,
      longitude: longitude,
    );

    await _db.collection('attendance_logs').add(attendanceLog.toJson());
  }

  // Get complaint entries for a supervisor (STREAM VERSION)
  Stream<List<DailyComplaintEntry>> getEntriesForSupervisorStream(
    String supervisorId,
    ComplaintType type,
  ) {
    return _db
        .collection('daily_complaint_entries')
        .where('supervisorId', isEqualTo: supervisorId)
        .where('type', isEqualTo: type.name)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => DailyComplaintEntry.fromJson(doc.data(), doc.id))
            .toList());
  }

  // Get complaint entries for a supervisor (LEGACY)
  List<DailyComplaintEntry> getEntriesForSupervisor(
    String supervisorId,
    ComplaintType type,
  ) {
    // This will be implemented with StreamBuilder later
    return [];
  }

  // Get or create daily complaint log (NEW)
  DailyComplaintEntry getOrCreateLog(
    String supervisorId,
    ComplaintType type,
    DateTime date,
  ) {
    // This will be implemented with StreamBuilder later
    return DailyComplaintEntry(
      id: DateTime.now().toString(),
      type: type,
      date: date,
      area: '',
      supervisorId: supervisorId,
      totalReceived: 0,
      totalSolved: 0,
    );
  }

  // Get total pending complaints for supervisor (NEW)
  int getTotalPendingForSupervisor(
    String supervisorId,
    ComplaintType type,
  ) {
    // This will be implemented with StreamBuilder later
    return 0;
  }

  // Update daily complaint counts (NEW)
  void updateDailyCounts(
    DailyComplaintEntry log,
    int receivedCount,
    int solvedCount,
  ) {
    // This will be implemented with StreamBuilder later
    print('Updating daily counts: $receivedCount received, $solvedCount solved');
  }

  // Get complaint stats from entries
  Map<String, int> getComplaintStatsFromEntries(
    String supervisorId,
    ComplaintType type,
  ) {
    // This will be implemented with StreamBuilder later
    return {'received': 0, 'solved': 0, 'pending': 0};
  }

  // Area-based complaint stats (NEW)
  Stream<Map<String, int>> getComplaintStatsForArea(String areaId) {
    return _db
        .collection('complaints')
        .where('areaId', isEqualTo: areaId)
        .snapshots()
        .map((snapshot) {
          int received = snapshot.docs.length;
          int solved = snapshot.docs
              .where((doc) => doc.data()['status'] == 'solved')
              .length;
          int pending = received - solved;
          return {'received': received, 'solved': solved, 'pending': pending};
        });
  }

  // Stream to check if supervisor has marked attendance today
  Stream<bool> hasMarkedAttendanceTodayStream(String supervisorId) {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _db
        .collection('attendance_logs')
        .where('supervisorId', isEqualTo: supervisorId)
        .where('timestamp', isGreaterThanOrEqualTo: startOfDay)
        .where('timestamp', isLessThan: endOfDay)
        .snapshots()
        .map((snapshot) => snapshot.docs.isNotEmpty);
  }
}
