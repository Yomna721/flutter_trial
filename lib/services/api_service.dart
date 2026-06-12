import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'storage_service.dart';

class ApiService {

  /// ================= HOST =================
  final String baseUrl =
      "https://nonimperialistically-unlibellous-tanika.ngrok-free.dev";

  /// ================= CHAT ENDPOINT =================
  static const String chatEndpoint =
      "/api/chatbot/chat";

  /// ================= SAFE JSON PARSER =================
  Map<String, dynamic> parseResponse(http.Response response) {
    if (response.body.isEmpty) return {};

    try {
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("JSON PARSE ERROR: $e");
      return {};
    }
  }

  /// ================= AUTH HEADERS =================
  Future<Map<String, String>> authHeaders({
    bool requireAuth = true,
  }) async {
    final headers = {
      "Content-Type": "application/json",
    };

    if (requireAuth) {
      final token = await StorageService.getToken();

      if (token == null || token.isEmpty) {
        throw Exception("User not authenticated");
      }

      headers["Authorization"] = "Bearer $token";
    }

    return headers;
  }

  /// ================= SIGN UP =================
  Future<void> signUpUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final url = Uri.parse("$baseUrl/api/auth/register");

    final response = await http.post(
      url,
      headers: await authHeaders(requireAuth: false),
      body: jsonEncode({
        "name": name.trim(),
        "email": email.trim(),
        "password": password.trim(),
      }),
    );

    debugPrint("SIGN UP STATUS: ${response.statusCode}");
    debugPrint("SIGN UP BODY: ${response.body}");

    final data = parseResponse(response);

    if (response.statusCode != 200 &&
        response.statusCode != 201) {
      throw Exception(
        data['message'] ?? response.body,
      );
    }
  }

  /// ================= LOGIN =================
  Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse("$baseUrl/api/auth/login");

    final response = await http.post(
      url,
      headers: await authHeaders(requireAuth: false),
      body: jsonEncode({
        "email": email.trim(),
        "password": password.trim(),
      }),
    );

    debugPrint("LOGIN STATUS: ${response.statusCode}");
    debugPrint("LOGIN BODY: ${response.body}");

    final data = parseResponse(response);

    if (response.statusCode == 200) {
      final token = data['data']?['token'];
      final user = data['data']?['user'];


    if (token != null && token is String) {
    await StorageService.saveToken(token);
    }

    if (user != null && user is Map<String, dynamic>) {
    await StorageService.saveUserData(user);
    }

    return data;


    }

    throw Exception(
    data['message'] ?? response.body,
    );
  }

  /// ================= SOCIAL LOGIN =================
  Future<void> socialLogin({
    required String token,
    required String provider,
  }) async {
    final url = Uri.parse("$baseUrl/api/auth/social-login");

    final response = await http.post(
      url,
      headers: await authHeaders(requireAuth: false),
      body: jsonEncode({
        "token": token.trim(),
        "provider": provider.trim(),
      }),
    );

    final data = parseResponse(response);

    if (response.statusCode == 200) {
      final authToken = data['data']?['token'];

      if (authToken != null && authToken is String) {
        await StorageService.saveToken(authToken);
      }
    } else {
      throw Exception(data['message'] ?? response.body);
    }
  }

  /// ================= SEND OTP =================
  Future<void> sendOtp({
    String? email,
    String? phone,
  }) async {
    final url = Uri.parse("$baseUrl/api/auth/send-otp");

    if (email == null && phone == null) {
      throw Exception("Email or Phone is required");
    }

    final body = {
      "value": (email ?? phone)!.trim(),
      "contactMethod": email != null ? "Email" : "Phone",
    };

    final response = await http.post(
      url,
      headers: await authHeaders(requireAuth: false),
      body: jsonEncode(body),
    );

    final data = parseResponse(response);

    if (response.statusCode != 200) {
      throw Exception(data['message'] ?? response.body);
    }
  }

  /// ================= VERIFY OTP =================
  Future<void> verifyOtp({
    required String otp,
    required String emailOrPhone,
  }) async {
    final url = Uri.parse("$baseUrl/api/auth/verify-otp");

    final response = await http.post(
      url,
      headers: await authHeaders(requireAuth: false),
      body: jsonEncode({
        "otpCode": otp.trim(),
        "emailOrPhone": emailOrPhone.trim(),
      }),
    );

    final data = parseResponse(response);

    if (response.statusCode != 200) {
      throw Exception(
        data['message'] ?? "Invalid or expired OTP",
      );
    }
  }

  /// ================= RESET PASSWORD =================
  Future<void> resetPassword({
    required String emailOrPhone,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final url = Uri.parse("$baseUrl/api/auth/reset-password");

    final response = await http.post(
      url,
      headers: await authHeaders(requireAuth: false),
      body: jsonEncode({
        "EmailOrPhone": emailOrPhone.trim(),
        "NewPassword": newPassword.trim(),
        "ConfirmNewPassword": confirmPassword.trim(),
      }),
    );

    final data = parseResponse(response);

    if (response.statusCode != 200) {
      throw Exception(data['message'] ?? response.body);
    }
  }

  /// ================= PROFILE =================
  Future<Map<String, dynamic>> getProfile() async {
    final url = Uri.parse("$baseUrl/api/account/profile");

    final response = await http.get(
      url,
      headers: await authHeaders(),
    );

    debugPrint("PROFILE STATUS: ${response.statusCode}");
    debugPrint("PROFILE BODY: ${response.body}");

    final data = parseResponse(response);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(data['data'] ?? {});
    }

    throw Exception(
      data['message'] ?? "Failed to load profile",
    );
  }

  /// ================= UPDATE PROFILE =================
  Future<void> updateProfile({
    required String name,
    required String email,
    String? profileImageUrl,
    String? location,
  }) async {

    final url = Uri.parse(
      "$baseUrl/api/account/profile",
    );

    final response = await http.put(

      url,

      headers:
      await authHeaders(),

      body: jsonEncode({

        "name":
        name.trim(),

        "email":
        email.trim(),

        "profileImageUrl":
        profileImageUrl,

        "location":
        location,
      }),
    );

    debugPrint(
      "UPDATE PROFILE STATUS: ${response.statusCode}",
    );

    debugPrint(
      "UPDATE PROFILE BODY: ${response.body}",
    );

    final data =
    parseResponse(response);

    if (response.statusCode == 200) {

      final updatedUser =
      data['data'];

      if (updatedUser != null &&
          updatedUser
          is Map<String, dynamic>) {

        /// KEEP OLD DATA
        final oldUser =
        await StorageService.getUserData();

        await StorageService
            .saveUserData({

          ...?oldUser,

          ...updatedUser,
        });
      }

    } else {

      throw Exception(

        data['message']
            ??
            "Failed to update profile",
      );
    }
  }

  /// ================= LOGOUT =================
  Future<void> logoutUser() async {
    final url = Uri.parse("$baseUrl/api/auth/logout");

    final response = await http.post(
      url,
      headers: await authHeaders(),
    );

    debugPrint("LOGOUT STATUS: ${response.statusCode}");
    debugPrint("LOGOUT BODY: ${response.body}");

    final data = parseResponse(response);

    if (response.statusCode != 200) {
      throw Exception(data['message'] ?? response.body);
    }

    await StorageService.clearUserData();
  }

  /// ================= DELETE ACCOUNT =================
  Future<void> deleteAccount() async {
    final url = Uri.parse("$baseUrl/api/account/delete");

    final response = await http.delete(
      url,
      headers: await authHeaders(),
    );

    debugPrint("DELETE ACCOUNT STATUS: ${response.statusCode}");
    debugPrint("DELETE ACCOUNT BODY: ${response.body}");

    final data = parseResponse(response);

    if (response.statusCode != 200) {
      throw Exception(
        data['message'] ?? "Failed to delete account",
      );
    }

    await StorageService.clearUserData();
  }

  /// ================= CONTACT =================
  Future<void> sendContactMessage({
    required String name,
    required String email,
    required String message,
  }) async {
    final url = Uri.parse("$baseUrl/api/support/contact");

    final response = await http.post(
      url,
      headers: await authHeaders(requireAuth: false),
      body: jsonEncode({
        "name": name.trim(),
        "email": email.trim(),
        "message": message.trim(),
      }),
    );

    final data = parseResponse(response);

    if (response.statusCode != 200 &&
        response.statusCode != 201) {
      throw Exception(data['message'] ?? response.body);
    }
  }

  /// ====================== SENSOR DATA ===================


  Future<Map<String, dynamic>> getSensorData() async {

    final url = Uri.parse(
      "$baseUrl/api/sensors/latest",
    );

    final response = await http.get(

      url,

      headers: await authHeaders(
        requireAuth: false,
      ),
    );

    debugPrint(
      "SENSOR STATUS: ${response.statusCode}",
    );

    debugPrint(
      "SENSOR BODY: ${response.body}",
    );

    final data = parseResponse(response);

    if (response.statusCode == 200 &&
        data is Map<String, dynamic>) {

      return data;
    }

    throw Exception(

      data is Map
          ? data["message"] ??
          "Failed to load sensor data"
          : "Failed to load sensor data",
    );
  }

  /// ======================================================
  /// ALERT
  /// ======================================================

  Future<Map<String, dynamic>> getAlert() async {

    final url = Uri.parse(
      "$baseUrl/api/alerts",
    );

    final response = await http.get(

      url,

      headers: await authHeaders(
        requireAuth: false,
      ),
    );

    debugPrint(
      "ALERT STATUS: ${response.statusCode}",
    );

    debugPrint(
      "ALERT BODY: ${response.body}",
    );

    final data = parseResponse(response);

    if (response.statusCode == 200 &&
        data is Map<String, dynamic>) {

      return data;
    }

    throw Exception(

      data is Map
          ? data["message"] ??
          "Failed to load alert"
          : "Failed to load alert",
    );
  }

  /// ======================================================
  /// GAS / FAN  CONTROL
  /// ======================================================

  Future<Map<String, dynamic>> toggleGas({

    required bool enableGas,

    bool? enableFan,


  }) async {

    final url = Uri.parse(
      "$baseUrl/api/gas/control",
    );

    final Map<String, dynamic> body = {

      "enableGas": enableGas,

      "enableFan": enableFan,

    };

    body.removeWhere(
          (key, value) => value == null,
    );

    final response = await http.post(

      url,

      headers: await authHeaders(
        requireAuth: false,
      ),

      body: jsonEncode(body),
    );

    debugPrint(
      "GAS STATUS: ${response.statusCode}",
    );

    debugPrint(
      "GAS BODY: ${response.body}",
    );

    final data = parseResponse(response);

    if (response.statusCode == 200 &&
        data is Map<String, dynamic>) {

      return data;
    }

    if (response.statusCode == 409) {

      throw Exception(

        data is Map
            ? data["message"] ??
            "Manual control is disabled during Critical safety mode."
            : "Manual control is disabled during Critical safety mode.",
      );
    }

    throw Exception(

      data is Map
          ? data["message"] ??
          "Failed to control gas"
          : "Failed to control gas",
    );
  }

  /// ================= Activity Log =================

  Future<List<dynamic>> getActivityLog(
      String filter,
      ) async {
    final allowedFilters = [

      "Today",
      "Yesterday",
      "Last 7 days",
      "All",
    ];

    final selectedFilter =
    allowedFilters.contains(filter) ? filter : "All";

    final url = Uri.parse(
      "$baseUrl/api/activity-log",
    ).replace(
      queryParameters: {
        "filter": selectedFilter,
      },
    );

    final response = await http.get(
      url,
      headers: await authHeaders(
        requireAuth: false,
      ),
    );

    debugPrint(
      "ACTIVITY STATUS: ${response.statusCode}",
    );

    debugPrint(
      "ACTIVITY BODY: ${response.body}",
    );

    final dynamic data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      if (data is List) {
        return List<dynamic>.from(data);
      }

      if (data is Map && data["data"] is List) {
        return List<dynamic>.from(data["data"]);
      }

      return <dynamic>[];
    }

    throw Exception(
      data is Map
          ? data["message"] ?? "Failed to load activity log"
          : "Failed to load activity log",
    );
  }
  /// ================= RECIPES =================

  Future<List<Map<String, dynamic>>> getRecipes(
      String category,
      String subCategory, {
        String? dish,
      }) async {

    final queryParams = {

      "category": category,

      "subcategory": subCategory,
    };

    if (dish != null &&
        dish.trim().isNotEmpty) {

      queryParams["dish"] = dish;
    }

    final url = Uri.parse(
      "$baseUrl/api/recipes",
    ).replace(
      queryParameters: queryParams,
    );

    debugPrint("CATEGORY => $category");
    debugPrint("SUBCATEGORY => $subCategory");
    debugPrint("URL => $url");

    final response = await http.get(

      url,

      headers: await authHeaders(
        requireAuth: false,
      ),
    );

    debugPrint(
      "RECIPES STATUS: ${response.statusCode}",
    );

    debugPrint(
      "RECIPES BODY: ${response.body}",
    );

    final data = parseResponse(response);

    if (response.statusCode == 200) {

      final List<dynamic> list =
          data['data']?['items'] ?? [];

      return list
          .map(
            (e) =>
        Map<String, dynamic>.from(e),
      )
          .toList();
    }

    throw Exception(

      data['message'] ??
          "Failed to load recipes",
    );
  }

  /// ================= TRENDING =================

  Future<List<dynamic>> getTrendingRecipes() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/api/home/trending"),
        headers: await authHeaders(requireAuth: true),
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return decoded["data"] ?? [];
      }

      return [];
    } catch (e) {
      debugPrint("TRENDING ERROR: $e");
      return [];
    }
  }

  /// ================= SUGGESTED =================

  Future<List<dynamic>> getSuggestedRecipes() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/api/home/suggested"),
        headers: await authHeaders(requireAuth: true),
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return decoded["data"] ?? [];
      }

      return [];
    } catch (e) {
      debugPrint("SUGGESTED ERROR: $e");
      return [];
    }
  }

  /// ================= SEASONAL =================

  Future<List<dynamic>> getSeasonalRecipes() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/api/home/seasonal"),
        headers: await authHeaders(requireAuth: true),
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return decoded["data"] ?? [];
      }

      return [];
    } catch (e) {
      debugPrint("SEASONAL ERROR: $e");
      return [];
    }
  }

  /// ================= CATEGORIES =================

  Future<List<dynamic>> getRecipesByCategory(
      String category,
      String value,
      ) async {
    try {
      final url = Uri.parse(
        "$baseUrl/api/categories/$category/$value/recipes",
      );

      final response = await http.get(
        url,
        headers: await authHeaders(
          requireAuth: true,
        ),
      );

      debugPrint(
        "CATEGORY RECIPES STATUS: ${response.statusCode}",
      );

      debugPrint(
        "CATEGORY RECIPES BODY: ${response.body}",
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return [];
    } catch (e) {
      debugPrint(
        "CATEGORY RECIPES ERROR: $e",
      );
      return [];
    }
  }


  /// ================= SAVED RECIPES =================

  Future<List<Map<String, dynamic>>> getSavedRecipes({
    String? difficulty,
    String? mealType,
    bool? isVegetarian,
  }) async {
    try {

      final queryParams = <String, String>{};

      if (difficulty != null) {
        queryParams["difficulty"] = difficulty;
      }

      if (mealType != null) {
        queryParams["mealType"] = mealType;
      }

      if (isVegetarian != null) {
        queryParams["isVegetarian"] =
            isVegetarian.toString();
      }

      final url = Uri.parse(
        "$baseUrl/api/favorites",
      ).replace(
        queryParameters: queryParams,
      );

      debugPrint("FAVORITES URL => $url");

      final response = await http.get(
        url,
        headers: await authHeaders(
          requireAuth: true,
        ),
      );

      debugPrint(
        "GET SAVED STATUS: ${response.statusCode}",
      );

      debugPrint(
        "GET SAVED BODY: ${response.body}",
      );

      if (response.statusCode == 404 ||
          response.body.trim().isEmpty) {
        return [];
      }

      final data = parseResponse(response);

      if (response.statusCode == 200) {
        final raw = data["data"];

        if (raw is Map &&
            raw["items"] is List) {
          return List<Map<String, dynamic>>.from(
            raw["items"],
          );
        }

        return [];
      }

      throw Exception(
        data["message"] ??
            "Failed to load saved recipes",
      );
    } catch (e) {
      debugPrint(
        "GET SAVED ERROR: $e",
      );

      return [];
    }
  }

  /// ================= ADD TO SAVED =================

  Future<void> saveRecipe(String recipeId) async {
    final url = Uri.parse("$baseUrl/api/favorites");

    final headers =
    await authHeaders(requireAuth: true);

    headers["Content-Type"] =
    "application/json";

    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode({
        "recipeId": int.parse(recipeId),
      }),
    );

    debugPrint("SAVE STATUS: ${response.statusCode}");
    debugPrint("SAVE BODY: ${response.body}");

    if (response.statusCode != 200 &&
        response.statusCode != 201) {
      throw Exception(
        "Failed to save recipe",
      );
    }
  }

  /// ================= REMOVE SAVED =================

  Future<void> removeSavedRecipe(
      String recipeId,
      ) async {
    final url =
    Uri.parse("$baseUrl/api/favorites/$recipeId");

    final response = await http.delete(
      url,
      headers:
      await authHeaders(requireAuth: true),
    );

    debugPrint("REMOVE STATUS: ${response.statusCode}");

    if (response.statusCode != 200) {
      throw Exception(
        "Failed to remove recipe",
      );
    }
  }

  /// ================= CHECK SAVED =================

  Future<bool> isRecipeSaved(
      String recipeId,
      ) async {
    try {
      final url = Uri.parse(
        "$baseUrl/api/favorites/$recipeId/is-favorite",
      );

      final response = await http.get(
        url,
        headers:
        await authHeaders(requireAuth: true),
      );

      final data =
      parseResponse(response);

      if (response.statusCode == 200) {
        return data["data"] ?? false;
      }

      return false;
    } catch (_) {
      return false;
    }
  }




  /// =================== RECIPE DETAILS =================

  Future<Map<String, dynamic>> getRecipeDetails(String id) async {
    try {
      final url = Uri.parse("$baseUrl/api/recipes/$id");

      final response = await http.get(
        url,
        headers: {
          "accept": "application/json",
        },
      ).timeout(
        const Duration(seconds: 15),
      );

      debugPrint("DETAILS STATUS: ${response.statusCode}");

      if (response.body.isNotEmpty) {
        debugPrint("DETAILS BODY: ${response.body}");
      }

      if (response.statusCode == 404) {
        return {};
      }

      final data = parseResponse(response);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final recipeData = data['data'];

        if (recipeData is Map<String, dynamic>) {
          return recipeData;
        }

        debugPrint("Unexpected recipeData format: $recipeData");
        return {};
      }

      throw Exception(
        data is Map<String, dynamic>
            ? (data['message'] ?? "Failed to load recipe details")
            : "Failed to load recipe details",
      );
    } on TimeoutException {
      debugPrint("RECIPE DETAILS TIMEOUT ERROR");
      throw Exception("Connection timeout. Please try again.");
    } on SocketException {
      debugPrint("RECIPE DETAILS NETWORK ERROR");
      throw Exception("No internet connection.");
    } catch (e) {
      debugPrint("GET RECIPE DETAILS ERROR: $e");
      return {};
    }
  }



  /// ================= RECIPE STEPS =================

  Future<List<Map<String, dynamic>>> getRecipeSteps(
      String id,
      ) async {

    final url = Uri.parse(
      "$baseUrl/api/recipes/$id/steps",
    );

    final headers = await authHeaders(
      requireAuth: true,
    );

    final response = await http.get(
      url,
      headers: headers,
    );

    if (response.statusCode == 200) {

      final data = jsonDecode(response.body);

      final List list =
          data["steps"] ??
              data["data"]?["steps"] ??
              data["recipe"]?["steps"] ??
              [];

      return list
          .map(
            (e) => Map<String, dynamic>.from(e),
      )
          .toList();
    }

    throw Exception(
      "Failed to load recipe steps",
    );
  }

  /// ================= RECIPE INGREDIENTS =================

  Future<List<String>>
  getRecipeIngredients(String id) async {

    final recipe =
    await getRecipeDetails(id);

    final List list =
        recipe['ingredients'] ?? [];

    return List<String>.from(list);
  }

  /// =============== RECIPES BY INGREDIENTS ===============

  Future<List<Map<String, dynamic>>>
  getRecipesByIngredients(
      List<String> ingredients,
      ) async {

    try {

      /// ================= API URL =================

      final url = Uri.parse(
        "$baseUrl/api/recipes/by-ingredients",
      );

      /// ================= HEADERS =================

      final headers =
      await authHeaders(
        requireAuth: true,
      );

      headers["Content-Type"] =
      "application/json";

      /// ================= REQUEST BODY =================

      final body = jsonEncode({

        "ingredients":
        ingredients,
      });

      debugPrint(
        "RECIPES BODY: $body",
      );

      /// ================= REQUEST =================

      final response = await http.post(
        url,
        headers: headers,
        body: body,
      );

      /// ================= DEBUG =================

      debugPrint(
        "RECIPES STATUS: ${response.statusCode}",
      );

      debugPrint(
        "RECIPES RESPONSE: ${response.body}",
      );

      /// ================= EMPTY =================

      if (

      response.statusCode == 404 ||

          response.body.isEmpty

      ) {

        return [];
      }

      /// ================= PARSE =================

      final data =
      parseResponse(
        response,
      );

      /// ================= SUCCESS =================

      if (
      response.statusCode == 200
      ) {

        final items =
        data["data"]?["items"];

        if (items is List) {

          return items
              .map<Map<String, dynamic>>(

                (e) => {

              "id":
              e["id"]
                  ?.toString() ??

                  "",

              "title":
              e["name"] ??
                  "Recipe",

              "image":
              e["imageUrl"] ??
                  "",

              "calories":
              e["calories"] ??
                  0,

              "time":

              e["cookingTimeRange"] ??

                  "${e["minutes"] ?? 0} min",

              "isFavorite":
              e["isFavorite"] ??
                  false,

              "matchCount":
              e["matchCount"] ??
                  0,

              "missingIngredients":
              e["missingIngredients"] ??
                  0,

              "confidenceScore":
              e["confidenceScore"] ??
                  0,
            },
          )
              .toList();
        }

        return [];
      }

      /// ================= ERROR =================

      throw Exception(

        data["message"] ??

            "Failed to load recipes",
      );

    }



    /// ================= NETWORK =================

    on SocketException {

      throw Exception(
        "No internet connection",
      );
    }

    /// ================= GENERAL ERROR =================

    catch (e) {

      debugPrint(
        "RECIPES BY INGREDIENTS ERROR: $e",
      );

      return [];
    }
  }

  /// ================= SEARCH RECIPES =================

  Future<List<dynamic>> searchRecipes(String query) async {
    try {
      final url = Uri.parse(
        "$baseUrl/api/search",
      ).replace(
        queryParameters: {
          "q": query.trim(),
          "page": "1",
          "pageSize": "20",
        },
      );

      final response = await http.get(
        url,


        headers: await authHeaders(
          requireAuth: true,
        ),
      );

      debugPrint("SEARCH URL: $url");
      debugPrint("SEARCH STATUS: ${response.statusCode}");
      debugPrint("SEARCH BODY: ${response.body}");

      final data = parseResponse(response);

      if (response.statusCode == 200) {
        final raw = data["data"];

        if (raw is Map && raw["items"] is List) {
          return List<dynamic>.from(raw["items"]);
        }

        return [];
      }

      throw Exception(
        data["message"] ?? "Failed to search recipes",
      );
    } catch (e, stack) {
      debugPrint("SEARCH ERROR: $e");
      debugPrint("STACK: $stack");

      return [];
    }
  }

  /// ================= RECENT SEARCHES =================

  Future<List<String>> getRecentSearches() async {
    try {
      final url =
      Uri.parse("$baseUrl/api/search/recent");

      final response = await http.post(
        url,
        headers: await authHeaders(
          requireAuth: true,
        ),
      );

      debugPrint(
        "RECENT SEARCHES STATUS: ${response.statusCode}",
      );

      debugPrint(
        "RECENT SEARCHES BODY: ${response.body}",
      );

      if (
      response.statusCode == 404 ||
          response.body.trim().isEmpty
      ) {
        return [];
      }

      final data =
      parseResponse(response);

      if (response.statusCode == 200) {
        final raw =
        data["data"];

        if (raw is List) {
          return raw
              .map(
                (e) => e.toString(),
          )
              .toList();
        }

        return [];
      }

      throw Exception(
        data["message"]
            ??
            "Failed to load recent searches",
      );

    } catch (e, stack) {
      debugPrint(
        "GET RECENT SEARCHES ERROR: $e",
      );

      debugPrint(
        "STACK: $stack",
      );

      return [];
    }
  }

  /// ================= SAVE SEARCH =================


  Future<void> saveRecentSearch(
      Map<String, dynamic> recipe,
      ) async {
    return;
  }


  /// =============== RECENT INGREDIENTS ===============

  Future<List<dynamic>> getRecentIngredients() async {
    try {
      final url =
      Uri.parse(
        "$baseUrl/api/ingredients/recent",
      );

      final response =
      await http.get(
        url,
        headers:
        await authHeaders(
          requireAuth: true,
        ),
      );

      debugPrint(
        "RECENT INGREDIENTS STATUS: ${response.statusCode}",
      );

      debugPrint(
        "RECENT INGREDIENTS BODY: ${response.body}",
      );

      if (
      response.statusCode == 404 ||
          response.body.trim().isEmpty
      ) {
        return [];
      }

      final data =
      parseResponse(response);

      if (response.statusCode == 200) {
        final raw =
        data["data"];

        if (raw is List) {
          return List<dynamic>.from(raw);
        }

        if (
        raw is Map &&
            raw["items"] is List
        ) {
          return List<dynamic>.from(
            raw["items"],
          );
        }

        return [];
      }

      throw Exception(
        data["message"]
            ??
            "Failed to load recent ingredients",
      );

    } catch (e, stack) {
      debugPrint(
        "GET RECENT INGREDIENTS ERROR: $e",
      );

      debugPrint(
        "STACK: $stack",
      );

      return [];
    }
  }

  Future<void> saveRecentIngredient(
      Map<String, dynamic> ingredient,
      ) async {
    try {
      final url =
      Uri.parse(
        "$baseUrl/api/ingredients/recent",
      );

      final headers =
      await authHeaders(
        requireAuth: true,
      );

      headers["Content-Type"] =
      "application/json";

      final body = {
        "id":
        ingredient["id"]
            ??
            "",

        "name":
        ingredient["name"]
            ??
            "",

        "imageUrl":
        ingredient["imageUrl"]
            ??
            "",
      };

      final response =
      await http.post(
        url,
        headers: headers,
        body:
        jsonEncode(body),
      );

      debugPrint(
        "SAVE INGREDIENT STATUS: ${response.statusCode}",
      );

      debugPrint(
        "SAVE INGREDIENT BODY: ${response.body}",
      );

      if (
      response.statusCode == 200 ||
          response.statusCode == 201
      ) {
        return;
      }

      throw Exception(
        "API ERROR: ${response.statusCode}",
      );

    } catch (e, stack) {
      debugPrint(
        "SAVE RECENT INGREDIENT ERROR: $e",
      );

      debugPrint(
        "STACK: $stack",
      );

      rethrow;
    }
  }

  /// =============== REMOVE RECENT INGREDIENTS ===============

  Future<void> removeRecentIngredient(
      String ingredientId,
      ) async {
    final url = Uri.parse(
      "$baseUrl/api/ingredients/delete-recent/$ingredientId",
    );

    debugPrint(
      "DELETE RECENT INGREDIENT URL: $url",
    );

    final response = await http.delete(
      url,
      headers: await authHeaders(
        requireAuth: true,
      ),
    );

    debugPrint(
      "DELETE RECENT INGREDIENT STATUS: ${response.statusCode}",
    );

    debugPrint(
      "DELETE RECENT INGREDIENT BODY: ${response.body}",
    );

    if (response.statusCode != 200 &&
        response.statusCode != 204) {
      throw Exception(
        "Failed to delete recent ingredient",
      );
    }
  }
  /// ================= FILTERED SEARCH =================

  Future<List<dynamic>> searchWithFilters({
    String? query,
    String? skill,
    String? diet,
    String? meal,
    String? time,
  }) async {
    final queryParams = <String, String>{};

    if (query != null && query.trim().isNotEmpty) {
      queryParams["q"] = query.trim();
    }

    if (skill != null && skill.trim().isNotEmpty) {
      queryParams["skill"] = skill.trim();
    }

    if (diet != null && diet.trim().isNotEmpty) {
      queryParams["diet"] = diet.trim();
    }

    if (meal != null && meal.trim().isNotEmpty) {
      queryParams["meal"] = meal.trim();
    }

    if (time != null && time.trim().isNotEmpty) {
      queryParams["time"] = time.trim();
    }

    final url = Uri.parse(
      "$baseUrl/api/search",
    ).replace(queryParameters: queryParams);

    debugPrint("FILTER URL: $url");

    final response = await http.get(
      url,
      headers: await authHeaders(requireAuth: false),
    );

    debugPrint("SEARCH STATUS: ${response.statusCode}");
    debugPrint("SEARCH BODY: ${response.body}");

    if (response.body.isEmpty) {
      return [];
    }

    final data = parseResponse(response);

    if (response.statusCode == 200) {
      final recipes = data["data"]?["items"];

      if (recipes is List) {
        return List<dynamic>.from(recipes);
      }

      return [];
    }

    throw Exception(
      data["message"] ?? "Failed to search recipes",
    );
  }

  /// ================= FILTER RECIPES BY DIET & ALLERGEN =================

  Future<List<dynamic>> filterRecipes({

    String? diet,

    String? allergen,

  }) async {

    final url = Uri.parse(
      "$baseUrl/api/recipes/diet-allergen-filter",
    ).replace(

      queryParameters: {

        if (diet != null && diet.isNotEmpty)
          "diet": diet,

        if (allergen != null && allergen.isNotEmpty)
          "allergen": allergen,

      },

    );

    final response = await http.get(

      url,

      headers: await authHeaders(),

    );

    debugPrint(
      "FILTER STATUS: ${response.statusCode}",
    );

    debugPrint(
      "FILTER BODY: ${response.body}",
    );

    final data = parseResponse(response);

    if (response.statusCode != 200) {

      throw Exception(

        data["message"] ??
            "Failed to load recipes",

      );

    }

    return data["data"] ?? [];

  }
  /// ================= CHATBOT =================
  Future<String> sendMessage(
      String message,
      ) async {

    final token =
    await StorageService.getToken();

    /// TOKEN CHECK
    if (token == null ||
        token.isEmpty) {

      throw Exception(
        "User not authenticated",
      );
    }

    final response = await http.post(

      Uri.parse(
        "$baseUrl/api/chatbot/chat",
      ),

      headers: {

        "Content-Type":
        "application/json",

        "Authorization":
        "Bearer $token",
      },

      body: jsonEncode({

        "message":
        message.trim(),
      }),

    ).timeout(

      const Duration(
        seconds: 30,
      ),
    );

    debugPrint(
      "CHAT STATUS: ${response.statusCode}",
    );

    debugPrint(
      "CHAT BODY: ${response.body}",
    );

    /// EMPTY BODY
    if (response.body.isEmpty) {

      throw Exception(
        "Empty server response",
      );
    }

    Map<String, dynamic> data = {};

    /// SAFE JSON PARSE
    try {

      data = jsonDecode(
        response.body,
      );

    } catch (e) {

      debugPrint(
        "CHAT JSON ERROR: $e",
      );

      throw Exception(
        "Invalid server response",
      );
    }

    /// SUCCESS
    if (response.statusCode == 200 ||
        response.statusCode == 201) {

      final botReply =
      data["data"]?["reply"];

      if (botReply != null &&
          botReply
              .toString()
              .trim()
              .isNotEmpty) {

        return botReply.toString();
      }

      return "No response from AI";
    }

    /// ERRORS
    throw Exception(

      data["message"] ??
          data["error"] ??
          "Something went wrong",
    );
  }
}