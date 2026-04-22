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
    print("DEBUG: Loading initial data...");
    currentSession = supabase.auth.currentSession;
    
    if (isAuthenticated) {
      await fetchProfile();
      if (currentUserProfile?.role == 'admin') {
        await fetchAllProfiles();
      }
    }
    
    await fetchClubs();
    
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
  Future<void> signUp(String email, String password, String firstName, String lastName, String role) async {
    final response = await supabase.auth.signUp(
      email: email,
      password: password,
    );

    if (response.user != null) {
      // Create profile in public.profiles
      await supabase.from('profiles').insert({
        'id': response.user!.id,
        'email': email,
        'first_name': firstName,
        'last_name': lastName,
        'role': role,
      });
      await loadInitialData();
    }
  }

  /// 🔐 AUTH: Sign In
  Future<void> signIn(String email, String password) async {
    await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
    await loadInitialData();
  }

  /// 🔐 AUTH: Sign Out
  Future<void> signOut() async {
    await supabase.auth.signOut();
    currentUserProfile = null;
    currentSession = null;
    notifyListeners();
  }

  /// 🔐 AUTH: Fetch Profile
  Future<void> fetchProfile() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    try {
      final data = await supabase.from('profiles').select().eq('id', userId).single();
      currentUserProfile = UserProfile.fromJson(data);
    } catch (e) {
      print("DEBUG: Profile fetch error: $e");
    }
    notifyListeners();
  }

  Future<void> fetchAllProfiles() async {
    try {
      final data = await supabase.from('profiles').select();
      allProfiles = (data as List).map((e) => UserProfile.fromJson(e)).toList();
    } catch (e) {
      print("DEBUG: Error fetching all profiles: $e");
    }
    notifyListeners();
  }

  // --- DATA FETCHING ---
  Future<void> fetchClubs() async {
    try {
      final data = await supabase.from('clubs').select('id, name, address, dress_code, load_percent');
      clubs = (data as List).map((e) => Club.fromJson(e)).toList();
    } catch (e) {
      print("DEBUG: Error fetching clubs: $e");
    }
    notifyListeners();
  }

  Future<void> fetchMenu(String clubId) async {
    try {
      final data = await supabase.from('menu_items').select('id, club_id, name, category, price, description').eq('club_id', clubId);
      menus[clubId] = (data as List).map((e) => MenuItem.fromJson(e)).toList();
    } catch (e) {
      print("DEBUG: Error fetching menu: $e");
    }
  }

  Future<void> fetchOrders(String clubId) async {
    try {
      final data = await supabase.from('orders').select().eq('club_id', clubId);
      orders[clubId] = (data as List).map((e) => Order.fromJson(e)).toList();
    } catch (e) {}
  }

  Future<void> fetchBookings(String clubId) async {
    try {
      final data = await supabase.from('bookings').select().eq('club_id', clubId);
      bookings[clubId] = (data as List).map((e) => Booking.fromJson(e)).toList();
    } catch (e) {}
  }

  Future<void> fetchReviews(String clubId) async {
    try {
      final data = await supabase.from('reviews').select().eq('club_id', clubId);
      reviews[clubId] = (data as List).map((e) => Review.fromJson(e)).toList();
    } catch (e) {}
  }

  Future<void> fetchWaiterCalls(String clubId) async {
    try {
      final data = await supabase.from('waiter_calls').select().eq('club_id', clubId);
      waiterCalls[clubId] = (data as List).map((e) => WaiterCall.fromJson(e)).toList();
    } catch (e) {}
  }

  Future<void> createOrder(String clubId, int tableNumber, String itemName, int price) async {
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
      print("DEBUG: Error finding booking for order: $e");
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

  Future<void> createBooking(String clubId, int tableNumber, String visitorName, DateTime startTime) async {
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
  }

  Future<void> updateClubLoad(String clubId, int loadPercent) async {
    await supabase.from('clubs').update({'load_percent': loadPercent}).eq('id', clubId);
    await fetchClubs();
  }

  Future<void> updateOrderStatus(String clubId, String orderId, String status) async {
    await supabase.from('orders').update({'status': status}).eq('id', orderId);
    await fetchOrders(clubId);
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

    await supabase.from('profiles').update({'favorite_clubs': favorites}).eq('id', currentUserProfile!.id);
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

    await supabase.from('profiles').update({'favorite_menu_items': favorites}).eq('id', currentUserProfile!.id);
    await fetchProfile();
  }
}
