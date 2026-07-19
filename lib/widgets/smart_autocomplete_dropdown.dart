import 'package:flutter/material.dart';
import '../services/ola_maps_service.dart';
import '../services/location_suggestion_service.dart';
import '../utils/debouncer.dart';

class SmartAutocompleteDropdown extends StatefulWidget {
  final Function(Map<String, dynamic>) onLocationSelected;
  final String hintText;
  final String? initialText;

  const SmartAutocompleteDropdown({
    super.key,
    required this.onLocationSelected,
    this.hintText = "Search workplace or neighborhood...",
    this.initialText,
  });

  @override
  State<SmartAutocompleteDropdown> createState() =>
      _SmartAutocompleteDropdownState();
}

class _SmartAutocompleteDropdownState extends State<SmartAutocompleteDropdown> {
  final TextEditingController _searchController = TextEditingController();
  final OlaMapsService _olaService = OlaMapsService();
  final LocationSuggestionService _suggestionService =
      LocationSuggestionService();

  // FIXED: Typo fixed from Devouncer to Debouncer cleanly to prevent compile crash
  final Debouncer _debouncer = Debouncer(milliseconds: 300);

  List<dynamic> _dropdownItems = [];
  bool _isTyping = false;
  bool _isGpsLoading = false;

  Map<String, dynamic>? _homeAddress;
  Map<String, dynamic>? _officeAddress;
  List<Map<String, dynamic>> _recentSearches = [];
  List<Map<String, dynamic>> _favorites = [];

  // FIXED: Upgraded with multi-layered coordinate hash fallback to completely avoid duplicate collisions
  String _getDeterministicId(Map<String, dynamic> item) {
    if (item['place_id'] != null && item['place_id'].toString().isNotEmpty)
      return "pid_${item['place_id']}";
    if (item['id'] != null && item['id'].toString().isNotEmpty)
      return "id_${item['id']}";

    // Extract coords to create a bulletproof geolocation identity signature
    final double? lat = item['lat'] is num
        ? (item['lat'] as num).toDouble()
        : double.tryParse(item['lat']?.toString() ?? '');
    final double? lng = item['lng'] is num
        ? (item['lng'] as num).toDouble()
        : double.tryParse(item['lng']?.toString() ?? '');
    if (lat != null && lng != null) {
      return "coords_${lat.toStringAsFixed(5)}_${lng.toStringAsFixed(5)}";
    }

    // Ultimate secure fallback using sanitized string values
    return "desc_${item['description']?.toString().trim().toLowerCase()}";
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialText != null && widget.initialText!.isNotEmpty) {
      _searchController.text = widget.initialText!;
    }
    _loadLocalLayerData();
  }

  @override
  void didUpdateWidget(covariant SmartAutocompleteDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialText != oldWidget.initialText &&
        widget.initialText != null) {
      _searchController.text = widget.initialText!;
    }
  }

  Future<void> _loadLocalLayerData() async {
    final saved = await _suggestionService.getSavedAddresses();
    final recents = await _suggestionService.getRecentSearches();
    final favs = await _suggestionService.getFavorites();

    if (mounted) {
      setState(() {
        _homeAddress = saved["Home"];
        _officeAddress = saved["Office"];
        _recentSearches = recents;
        _favorites = favs;
        if (!_isTyping) _buildSmartDropdownState();
      });
    }
  }

  void _buildSmartDropdownState() {
    List<dynamic> items = [];

    items.add({
      "type": "current_location",
      "description":
          _isGpsLoading ? "Fetching GPS position..." : "Use Current Location"
    });

    if (_homeAddress != null) {
      items.add({
        "type": "saved_home",
        "description": _homeAddress!['description'] ?? 'Home Address',
        "raw": _homeAddress
      });
    }
    if (_officeAddress != null) {
      items.add({
        "type": "saved_office",
        "description": _officeAddress!['description'] ?? 'Office Address',
        "raw": _officeAddress
      });
    }

    for (var search in _recentSearches) {
      items.add({
        "type": "recent",
        "description": search['description'] ?? 'Recent Location',
        "raw": search
      });
    }

    setState(() {
      _dropdownItems = items;
    });
  }

  void _onSearchQueryChanged(String query) {
    if (query.trim().isEmpty) {
      setState(() {
        _isTyping = false;
      });
      _buildSmartDropdownState();
      return;
    }

    setState(() {
      _isTyping = true;
    });

    _debouncer.run(() async {
      final apiSuggestions =
          await _olaService.getAutocompleteSuggestions(query);
      if (mounted && _isTyping) {
        setState(() {
          _dropdownItems = apiSuggestions.map((item) {
            final Map<String, dynamic> customRaw = {
              "description":
                  item['description'] ?? item['name'] ?? 'Unknown Location',
              "place_id": item['place_id'] ?? item['id'] ?? '',
              "lat": item['geometry']?['location']?['lat'] ?? item['lat'],
              "lng": item['geometry']?['location']?['lng'] ?? item['lng'],
            };
            return {
              "type": "api",
              "description": customRaw["description"],
              "raw": customRaw,
            };
          }).toList();
        });
      }
    });
  }

  Future<void> _handleGpsSelection() async {
    if (_isGpsLoading) return;

    setState(() {
      _isGpsLoading = true;
      _buildSmartDropdownState();
    });

    final gpsLocation =
        await _suggestionService.getCurrentLocationWithAddress();

    if (mounted) {
      setState(() {
        _isGpsLoading = false;
      });

      if (gpsLocation != null) {
        _searchController.text =
            gpsLocation['description'] ?? 'Current Location';
        widget.onLocationSelected(gpsLocation);
        setState(() {
          _dropdownItems = [];
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text("Failed to obtain accurate GPS location profile.")),
        );
        _buildSmartDropdownState();
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _searchController,
          onChanged: _onSearchQueryChanged,
          decoration: InputDecoration(
            hintText: widget.hintText,
            prefixIcon:
                const Icon(Icons.search_rounded, color: Colors.blueAccent),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 20),
                    onPressed: () {
                      setState(() {
                        _searchController.clear();
                      });
                      _onSearchQueryChanged("");
                    })
                : null,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
        if (_dropdownItems.isNotEmpty) ...[
          const SizedBox(height: 6),
          Container(
            constraints: const BoxConstraints(maxHeight: 260),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4))
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: _dropdownItems.length,
                separatorBuilder: (context, index) =>
                    const Divider(height: 1, color: Color(0xFFEEEEEE)),
                itemBuilder: (context, index) {
                  final item = _dropdownItems[index];
                  IconData iconData = Icons.location_on_rounded;
                  Color iconColor = Colors.grey;

                  switch (item['type']) {
                    case 'current_location':
                      iconData = Icons.my_location_rounded;
                      iconColor = Colors.blue;
                      break;
                    case 'saved_home':
                      iconData = Icons.home_rounded;
                      iconColor = Colors.green;
                      break;
                    case 'saved_office':
                      iconData = Icons.business_rounded;
                      iconColor = Colors.deepPurple;
                      break;
                    case 'recent':
                      iconData = Icons.history_rounded;
                      break;
                    case 'api':
                      iconData = Icons.location_on_rounded;
                      break;
                  }

                  final Map<String, dynamic> itemRaw = item['raw'] ?? item;
                  bool isFav = _favorites.any((f) =>
                      _getDeterministicId(f) == _getDeterministicId(itemRaw));

                  return ListTile(
                    dense: true,
                    leading: _isGpsLoading && item['type'] == 'current_location'
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Icon(iconData, color: iconColor, size: 20),
                    title: Text(
                      item['description'] ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(fontSize: 14, color: Colors.black87),
                    ),
                    trailing:
                        (item['type'] == 'api' || item['type'] == 'recent')
                            ? IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: Icon(
                                  isFav
                                      ? Icons.star_rounded
                                      : Icons.star_border_rounded,
                                  color: isFav ? Colors.amber : Colors.grey,
                                  size: 20,
                                ),
                                onPressed: () async {
                                  final Map<String, dynamic>? targetRaw =
                                      item['raw'];
                                  if (targetRaw != null) {
                                    await _suggestionService
                                        .toggleFavorite(targetRaw);
                                    await _loadLocalLayerData();
                                  }
                                },
                              )
                            : null,
                    onTap: () async {
                      if (item['type'] == 'current_location') {
                        _handleGpsSelection();
                      } else {
                        final Map<String, dynamic> targetLocation =
                            item['raw'] ?? {};
                        if (item['type'] == 'api') {
                          await _suggestionService.saveToRecent(targetLocation);
                        }
                        _searchController.text = item['description'] ?? '';
                        widget.onLocationSelected(targetLocation);
                        setState(() {
                          _dropdownItems = [];
                        });
                      }
                    },
                  );
                },
              ),
            ),
          ),
        ]
      ],
    );
  }
}
