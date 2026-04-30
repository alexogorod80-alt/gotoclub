import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/club.dart';
import '../models/menu_item.dart';
import '../models/order.dart';
import '../models/booking.dart';
import '../models/review.dart';
import '../models/waiter_call.dart';
import '../models/user_profile.dart';

class AppProvider extends ChangeNotifier {
  final SupabaseClient supabase = Supabase.instance.client;

  List<Club> clubs = [];
  Map<String, List<MenuItem>> menus = {};
  Map<String, List<Order>> orders = {};
  Map<String, List<Booking>> bookings = {};
  Map<String, List<Review>> reviews = {};
  Map<String, List<WaiterCall>> waiterCalls = {};

  UserProfile? currentUserProfile;
  List<UserProfile> allProfiles = [];
  Session? currentSession;

  bool get isAuthenticated => supabase.auth.currentSession != null;

  Future<void> loadInitialData() async {
    debugPrint("DEBUG: Loading initial data...");
    currentSession = supabase.auth.currentSession;

    if (isAuthenticated) {
      await fetchProfile(silent: true);
      if (currentUserProfile?.role == 'admin') {
        await fetchAllProfiles(silent: true);
      }
    }

    await fetchClubs(silent: true);

    if (clubs.isNotEmpty) {
      for (var club in clubs) {
        await fetchMenu(club.id);
        await fetchOrders(club.id);
        await fetchBookings(club.id);
        await fetchReviews(club.id);
        await fetchWaiterCalls(club.id);
      }
    }
    notifyListeners();
  }

  /// 🔐 AUTH: Sign Up
  Future<void> signUp(String email, String password, String firstName,
      String lastName, String role) async {
    try {
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'first_name': firstName,
          'last_name': lastName,
        },
      );

      if (response.user != null) {
        await supabase.from('profiles').upsert({
          'id': response.user!.id,
          'email': email,
          'first_name': firstName,
          'last_name': lastName,
          'role': role,
        });
        currentSession = response.session ?? supabase.auth.currentSession;
        await loadInitialData();
      }
    } on AuthException catch (e) {
      if (e.code == 'user_already_exists' ||
          e.message.contains('already registered')) {
        // Silent switch to sign in, passing names to recover profile if needed
        await signIn(email, password, firstName: firstName, lastName: lastName);
      } else {
        rethrow;
      }
    }
  }

  /// 🔐 AUTH: Sign In
  Future<void> signIn(String email, String password,
      {String? firstName, String? lastName}) async {
    try {
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      currentSession = response.session;

      // If we have names (from a failed signUp attempt), update the profile
      if (firstName != null && lastName != null && response.user != null) {
        await supabase.from('profiles').upsert({
          'id': response.user!.id,
          'email': email,
          'first_name': firstName,
          'last_name': lastName,
        });
      }

      await loadInitialData();
    } catch (e) {
      debugPrint("DEBUG: Unexpected signIn error: $e");
      rethrow;
    }
  }

  /// 🔐 AUTH: Sign Out
  Future<void> signOut() async {
    await supabase.auth.signOut();
    currentUserProfile = null;
    currentSession = null;
    notifyListeners();
  }

  /// 🔐 AUTH: Fetch Profile
  Future<void> fetchProfile({bool silent = false}) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final data = await supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (data == null) {
        // Fallback: create basic profile if it missing but user exists in Auth
        final newProfile = {
          'id': user.id,
          'email': user.email,
          'role': 'visitor',
          'first_name': 'User',
          'last_name': user.id.substring(0, 5),
        };
        await supabase.from('profiles').insert(newProfile);
        currentUserProfile = UserProfile.fromJson(newProfile);
      } else {
        currentUserProfile = UserProfile.fromJson(data);
      }
    } catch (e) {
      debugPrint("DEBUG: Profile fetch/create error: $e");
    }
    if (!silent) notifyListeners();
  }

  Future<void> fetchAllProfiles({bool silent = false}) async {
    try {
      final data = await supabase.from('profiles').select();
      allProfiles = (data as List).map((e) => UserProfile.fromJson(e)).toList();
    } catch (e) {
      debugPrint("DEBUG: Error fetching all profiles: $e");
    }
    if (!silent) notifyListeners();
  }

  // --- DATA FETCHING ---
  Future<void> fetchClubs({bool silent = false}) async {
    try {
      final data = await supabase.from('clubs').select('*');
      clubs = (data as List).map((e) => Club.fromJson(e)).toList();
    } catch (e) {
      debugPrint("DEBUG: Error fetching clubs: $e");
    }
    if (!silent) notifyListeners();
  }

  Future<void> fetchMenu(String clubId) async {
    try {
      final data =
          await supabase.from('menu_items').select('*').eq('club_id', clubId);
      menus[clubId] = (data as List).map((e) => MenuItem.fromJson(e)).toList();
    } catch (e) {
      debugPrint("DEBUG: Error fetching menu: $e");
    }
  }

  Future<void> fetchOrders(String clubId) async {
    try {
      final data = await supabase
          .from('orders')
          .select()
          .eq('club_id', clubId)
          .order('created_at', ascending: true);
      orders[clubId] = (data as List).map((e) => Order.fromJson(e)).toList();
    } catch (e) {}
  }

  Future<void> fetchBookings(String clubId) async {
    try {
      final data = await supabase
          .from('bookings')
          .select()
          .eq('club_id', clubId)
          .order('start_time', ascending: true);
      bookings[clubId] =
          (data as List).map((e) => Booking.fromJson(e)).toList();
    } catch (e) {}
  }

  Future<void> fetchReviews(String clubId) async {
    try {
      final data =
          await supabase.from('reviews').select().eq('club_id', clubId);
      reviews[clubId] = (data as List).map((e) => Review.fromJson(e)).toList();
    } catch (e) {}
  }

  Future<void> fetchWaiterCalls(String clubId) async {
    try {
      final data = await supabase
          .from('waiter_calls')
          .select()
          .eq('club_id', clubId)
          .order('created_at', ascending: true);
      waiterCalls[clubId] =
          (data as List).map((e) => WaiterCall.fromJson(e)).toList();
    } catch (e) {}
  }

  Future<void> createOrder(
      String clubId, int tableNumber, String itemName, int price) async {
    final userId = supabase.auth.currentUser?.id;

    // Find active booking for this user/table
    String? bookingId;
    try {
      final bookingData = await supabase
          .from('bookings')
          .select('id')
          .eq('club_id', clubId)
          .eq('table_number', tableNumber)
          .eq('status', 'active')
          .maybeSingle();
      if (bookingData != null) {
        bookingId = bookingData['id'];
      }
    } catch (e) {
      debugPrint("DEBUG: Error finding booking for order: $e");
    }

    await supabase.from('orders').insert({
      'club_id': clubId,
      'user_id': userId,
      'booking_id': bookingId,
      'table_number': tableNumber,
      'item_name': itemName,
      'price': price,
    });
    await fetchOrders(clubId);
  }

  Future<void> createBooking(String clubId, int tableNumber, String visitorName,
      DateTime startTime) async {
    final userId = supabase.auth.currentUser?.id;
    await supabase.from('bookings').insert({
      'club_id': clubId,
      'user_id': userId,
      'table_number': tableNumber,
      'visitor_name': visitorName,
      'start_time': startTime.toIso8601String(),
    });
    await fetchBookings(clubId);
  }

  Future<void> callWaiter(String clubId, int tableNumber) async {
    await supabase.from('waiter_calls').insert({
      'club_id': clubId,
      'table_number': tableNumber,
    });
    await fetchWaiterCalls(clubId);
  }

  Future<void> resolveWaiterCall(String clubId, String callId) async {
    await supabase.from('waiter_calls').delete().eq('id', callId);
    await fetchWaiterCalls(clubId);
    notifyListeners();
  }

  Future<void> updateClubLoad(String clubId, int loadPercent) async {
    await supabase
        .from('clubs')
        .update({'load_percent': loadPercent}).eq('id', clubId);
    await fetchClubs();
    notifyListeners();
  }

  Future<void> updateOrderStatus(
      String clubId, String orderId, String status) async {
    await supabase.from('orders').update({'status': status}).eq('id', orderId);
    await fetchOrders(clubId);
    notifyListeners();
  }

  /// Mark every order tied to [bookingId] as paid. Card details are accepted
  /// only for UI plausibility — nothing is sent anywhere.
  Future<void> payBooking(String clubId, String bookingId) async {
    await supabase
        .from('orders')
        .update({'payment_status': 'paid'}).eq('booking_id', bookingId);
    await fetchOrders(clubId);
    notifyListeners();
  }

  /// Admin: change role for a staff profile.
  Future<void> updateProfileRole(String profileId, String role) async {
    await supabase.from('profiles').update({'role': role}).eq('id', profileId);
    await fetchAllProfiles();
  }

  /// Admin: bind a staff profile (waiter/admin) to a specific club.
  Future<void> updateProfileClub(String profileId, String? clubId) async {
    await supabase
        .from('profiles')
        .update({'club_id': clubId}).eq('id', profileId);
    await fetchAllProfiles();
  }

  double getAverageRating(String clubId) {
    final clubReviews = reviews[clubId] ?? [];
    if (clubReviews.isEmpty) return 0.0;
    final total = clubReviews.fold<int>(0, (sum, r) => sum + r.rating);
    return total / clubReviews.length;
  }

  Future<void> toggleFavoriteClub(String clubId) async {
    if (currentUserProfile == null) return;

    final favorites = List<String>.from(currentUserProfile!.favoriteClubs);
    if (favorites.contains(clubId)) {
      favorites.remove(clubId);
    } else {
      favorites.add(clubId);
    }

    await supabase
        .from('profiles')
        .update({'favorite_clubs': favorites}).eq('id', currentUserProfile!.id);
    await fetchProfile();
  }

  Future<void> toggleFavoriteMenuItem(String itemId) async {
    if (currentUserProfile == null) return;

    final favorites = List<String>.from(currentUserProfile!.favoriteMenuItems);
    if (favorites.contains(itemId)) {
      favorites.remove(itemId);
    } else {
      favorites.add(itemId);
    }

    await supabase.from('profiles').update(
        {'favorite_menu_items': favorites}).eq('id', currentUserProfile!.id);
    await fetchProfile();
  }

  // --- Compatibility Methods ---
  Map<String, dynamic> getClubData(String clubName) {
    final club = clubs.firstWhere((c) => c.name == clubName,
        orElse: () => Club(id: '', name: clubName, tables: []));
    final clubBookings = bookings[club.id] ?? [];
    final clubOrders = orders[club.id] ?? [];

    return {
      "loadPercent": club.loadPercent,
      "bookingsList": clubBookings
          .map((b) => {
                "table": b.tableNumber,
                "time": b.startTime.toIso8601String(),
                "visitor": b.visitorName,
              })
          .toList(),
      "ordersList": clubOrders
          .map((o) => {
                "table": o.tableNumber,
                "drink": o.itemName,
                "price": o.price,
              })
          .toList(),
    };
  }

  Future<void> bookTable(String clubName, int tableNumber) async {
    final club = clubs.firstWhere((c) => c.name == clubName);
    await createBooking(
        club.id,
        tableNumber,
        "${currentUserProfile?.firstName ?? ""} ${currentUserProfile?.lastName ?? ""}"
            .trim(),
        DateTime.now());
  }

  Future<void> cancelBooking(String clubName, int tableNumber) async {
    final club = clubs.firstWhere((c) => c.name == clubName);
    final booking = bookings[club.id]?.firstWhere(
        (b) => b.tableNumber == tableNumber && b.status == 'active');
    if (booking != null) {
      await supabase
          .from('bookings')
          .update({'status': 'cancelled'}).eq('id', booking.id);
      await fetchBookings(club.id);
    }
  }

  List<Map<String, dynamic>> getOrdersByTable(
      String clubName, int tableNumber) {
    final club = clubs.firstWhere((c) => c.name == clubName);
    return (orders[club.id] ?? [])
        .where((o) => o.tableNumber == tableNumber)
        .map((o) => {"drink": o.itemName, "price": o.price})
        .toList();
  }

  int getTableTotal(String clubName, int tableNumber) {
    final club = clubs.firstWhere((c) => c.name == clubName);
    return (orders[club.id] ?? [])
        .where((o) => o.tableNumber == tableNumber)
        .fold(0, (sum, o) => sum + o.price);
  }

  List<MenuItem> getMenu(String clubName, String category) {
    final club = clubs.firstWhere((c) => c.name == clubName,
        orElse: () => Club(id: '', name: clubName, tables: []));
    return (menus[club.id] ?? []).where((m) => m.category == category).toList();
  }

  Future<void> addOrder(
      String clubName, int tableNumber, String drink, int price) async {
    final club = clubs.firstWhere((c) => c.name == clubName);
    await createOrder(club.id, tableNumber, drink, price);
  }
}
