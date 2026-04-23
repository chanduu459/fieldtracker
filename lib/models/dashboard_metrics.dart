class DashboardMetrics {
  const DashboardMetrics({
    required this.totalEmployees,
    required this.presentToday,
    required this.absentToday,
    required this.lateCheckIns,
    required this.activeEmployees,
  });

  final int totalEmployees;
  final int presentToday;
  final int absentToday;
  final int lateCheckIns;
  final int activeEmployees;
}
