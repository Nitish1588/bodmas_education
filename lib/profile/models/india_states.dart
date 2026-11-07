class IndianState {
  final int id;
  final String name;

  const IndianState({
    required this.id,
    required this.name,
  });
}

/// Static state list.
///
/// UI mein `name` show hoga.
/// API mein `id` send hoga.
class IndianStates {
  static const List<IndianState> all = [
    IndianState(id: 1, name: 'Andhra Pradesh'),
    IndianState(id: 2, name: 'Arunachal Pradesh'),
    IndianState(id: 3, name: 'Assam'),
    IndianState(id: 4, name: 'Bihar'),
    IndianState(id: 5, name: 'Chhattisgarh'),
    IndianState(id: 6, name: 'Goa'),
    IndianState(id: 7, name: 'Gujarat'),
    IndianState(id: 8, name: 'Haryana'),
    IndianState(id: 9, name: 'Himachal Pradesh'),
    IndianState(id: 10, name: 'Jharkhand'),
    IndianState(id: 11, name: 'Karnataka'),
    IndianState(id: 12, name: 'Kerala'),
    IndianState(id: 13, name: 'Madhya Pradesh'),
    IndianState(id: 14, name: 'Maharashtra'),
    IndianState(id: 15, name: 'Manipur'),
    IndianState(id: 16, name: 'Meghalaya'),
    IndianState(id: 17, name: 'Mizoram'),
    IndianState(id: 18, name: 'Nagaland'),
    IndianState(id: 19, name: 'Odisha'),
    IndianState(id: 20, name: 'Punjab'),
    IndianState(id: 21, name: 'Rajasthan'),
    IndianState(id: 22, name: 'Sikkim'),
    IndianState(id: 23, name: 'Tamil Nadu'),
    IndianState(id: 24, name: 'Telangana'),
    IndianState(id: 25, name: 'Tripura'),
    IndianState(id: 26, name: 'Uttar Pradesh'),
    IndianState(id: 27, name: 'Uttarakhand'),
    IndianState(id: 28, name: 'West Bengal'),

    // Union Territories
    IndianState(id: 29, name: 'Andaman and Nicobar Islands'),
    IndianState(id: 30, name: 'Chandigarh'),
    IndianState(id: 31, name: 'Dadra and Nagar Haveli and Daman and Diu'),
    IndianState(id: 32, name: 'Delhi'),
    IndianState(id: 33, name: 'Jammu and Kashmir'),
    IndianState(id: 34, name: 'Ladakh'),
    IndianState(id: 35, name: 'Lakshadweep'),
    IndianState(id: 36, name: 'Puducherry'),
  ];
}