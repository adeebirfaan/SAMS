// AppConstants [ADDITION - not in SDD]
// Centralizes constants referenced throughout the SDD:
// - Week 5 academic access block threshold (AcademicAccessController)
// - GPS campus radius 500m (GPSLocationService)
// - Role string values (User model, role-based routing)
// - Max curriculum activities per student = 4 (SRS rule 5, section 3.5)
class AppConstants {
  static const int academicWeekBlockThreshold = 5;
  static const double campusGpsRadiusMeters = 500.0;
  static const int maxCurriculumActivities = 4;
  static const String roleStudent = 'Student';
  static const String roleLecturer = 'Lecturer';
  static const String roleFacultyRegistrar = 'Faculty Registrar';
  static const String roleTreasury = 'Treasury';
  static const String rolePusatAdab = 'Pusat ADAB';
}
