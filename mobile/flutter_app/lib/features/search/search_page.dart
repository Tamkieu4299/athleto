import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_state.dart';
import '../courts/court_detail_page.dart';

const _sportIcons = {
  'Tennis': Icons.sports_tennis,
  'Basketball': Icons.sports_basketball,
  'Soccer': Icons.sports_soccer,
  'Football': Icons.sports_football,
  'Badminton': Icons.sports_tennis,
  'Pickleball': Icons.sports_tennis,
};

const _sportGradients = {
  'Tennis': [Color(0xFF0052FF), Color(0xFF00C6FF)],
  'Basketball': [Color(0xFFFF6B00), Color(0xFFFF9800)],
  'Soccer': [Color(0xFF00A651), Color(0xFF7ED957)],
  'Football': [Color(0xFF8B4513), Color(0xFFD2691E)],
  'Badminton': [Color(0xFF9C27B0), Color(0xFFCE93D8)],
  'Pickleball': [Color(0xFF00897B), Color(0xFF80CBC4)],
};

class SearchPage extends ConsumerStatefulWidget {
  final List<Map<String, dynamic>> nearbyCourts;
  final List<Map<String, dynamic>> popularSessions;

  const SearchPage({
    super.key,
    this.nearbyCourts = const [],
    this.popularSessions = const [],
  });

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  String? _selectedSport;
  String? _selectedSurface;
  double? _maxPrice;
  bool _openNow = false;
  String _query = '';

  void _clearFilters() {
    setState(() {
      _selectedSport = null;
      _selectedSurface = null;
      _maxPrice = null;
      _openNow = false;
      _query = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final courts = ref.watch(courtsProvider).valueOrNull ?? const [];
    final filtered = courts.where((c) {
      if (_query.isNotEmpty) {
        final name = c['name']?.toString().toLowerCase() ?? '';
        final sport = c['sport_type']?.toString().toLowerCase() ?? '';
        final venue =
            (c['venue'] as Map?)?['name']?.toString().toLowerCase() ?? '';
        if (!name.contains(_query.toLowerCase()) &&
            !sport.contains(_query.toLowerCase()) &&
            !venue.contains(_query.toLowerCase())) {
          return false;
        }
      }
      if (_selectedSport != null && c['sport_type'] != _selectedSport)
        return false;
      if (_selectedSurface != null && c['surface_type'] != _selectedSurface)
        return false;
      if (_maxPrice != null) {
        final price = (c['price_per_hour'] as num?)?.toDouble();
        if (price != null && price > _maxPrice!) return false;
      }
      if (_openNow && c['status'] == 'maintenance') return false;
      return true;
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Explore',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: const Color(0xFF003EC7),
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Discover courts, venues, and sessions near you.',
                  style: TextStyle(color: Color(0xFF515F74), height: 1.4),
                ),
                const SizedBox(height: 16),
                _SearchBox(
                  onSearch: (q) => setState(() => _query = q),
                ),
                const SizedBox(height: 12),
                _FilterRow(
                  selectedSport: _selectedSport,
                  selectedSurface: _selectedSurface,
                  maxPrice: _maxPrice,
                  openNow: _openNow,
                  onSportChanged: (v) => setState(() => _selectedSport = v),
                  onSurfaceChanged: (v) => setState(() => _selectedSurface = v),
                  onMaxPriceChanged: (v) => setState(() => _maxPrice = v),
                  onOpenNowChanged: (v) => setState(() => _openNow = v),
                  onClear: _clearFilters,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Text('Courts',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3E8FF),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text('${filtered.length}',
                          style: const TextStyle(
                              color: Color(0xFF003EC7),
                              fontWeight: FontWeight.w700,
                              fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
        if (filtered.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(48),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.search_off, size: 64, color: Color(0xFFC3C5D9)),
                    SizedBox(height: 12),
                    Text('No courts found',
                        style: TextStyle(
                            color: Color(0xFF737688), fontSize: 16)),
                  ],
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => _CourtCard(court: filtered[index]),
                childCount: filtered.length,
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _CourtCard extends StatelessWidget {
  final Map<String, dynamic> court;
  const _CourtCard({required this.court});

  @override
  Widget build(BuildContext context) {
    final sport = court['sport_type']?.toString() ?? 'Tennis';
    final gradient = _sportGradients[sport] ?? _sportGradients['Tennis'];
    final images = (court['images'] as List?)?.whereType<Map>().toList() ?? [];
    final hasImages = images.isNotEmpty;
    final venueName = (court['venue'] as Map?)?['name']?.toString() ?? '';
    final address = (court['venue'] as Map?)?['address']?.toString() ?? '';
    final price = court['price_per_hour'];
    final isOpen = court['status'] == 'open';

    return GestureDetector(
      onTap: () {
        final courtId = court['id']?.toString();
        if (courtId != null) {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => CourtDetailPage(courtId: courtId)),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE0E3E5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: hasImages
                  ? CachedNetworkImage(
                      imageUrl: images[0]['url']?.toString() ?? '',
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: gradient!),
                        ),
                      ),
                      errorWidget: (_, __, ___) => _PlaceholderImage(
                        sport: sport,
                        gradient: gradient,
                      ),
                    )
                  : _PlaceholderImage(sport: sport, gradient: gradient),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      court['name']?.toString() ?? '',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    if (venueName.isNotEmpty)
                      Text(
                        venueName,
                        style: const TextStyle(
                          color: Color(0xFF003EC7),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (address.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 12, color: Color(0xFF737688)),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              address,
                              style: const TextStyle(
                                  color: Color(0xFF737688), fontSize: 11),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (price != null)
                          Text(
                            '\$${(price as num).toInt()}/hr',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: Color(0xFF003EC7),
                            ),
                          )
                        else
                          const SizedBox.shrink(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isOpen
                                ? const Color(0xFFEAF8F2)
                                : const Color(0xFFFEF3CD),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            isOpen ? 'Open' : 'Closed',
                            style: TextStyle(
                              color: isOpen
                                  ? const Color(0xFF005A3C)
                                  : const Color(0xFF856404),
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderImage extends StatelessWidget {
  final String sport;
  final List<Color>? gradient;
  const _PlaceholderImage({required this.sport, this.gradient});

  @override
  Widget build(BuildContext context) {
    final g = gradient ?? _sportGradients['Tennis']!;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: g,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          _sportIcons[sport] ?? Icons.sports_tennis,
          size: 48,
          color: Colors.white.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}

class _SearchBox extends StatefulWidget {
  final ValueChanged<String> onSearch;
  const _SearchBox({required this.onSearch});

  @override
  State<_SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<_SearchBox> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE0E3E5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Color(0xFF737688)),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Search courts, sports, venues...',
                border: InputBorder.none,
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _controller.clear();
                          widget.onSearch('');
                        },
                      )
                    : null,
              ),
              onChanged: (v) {
                widget.onSearch(v);
                setState(() {});
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  final String? selectedSport;
  final String? selectedSurface;
  final double? maxPrice;
  final bool openNow;
  final ValueChanged<String?> onSportChanged;
  final ValueChanged<String?> onSurfaceChanged;
  final ValueChanged<double?> onMaxPriceChanged;
  final ValueChanged<bool> onOpenNowChanged;
  final VoidCallback onClear;

  const _FilterRow({
    this.selectedSport,
    this.selectedSurface,
    this.maxPrice,
    this.openNow = false,
    required this.onSportChanged,
    required this.onSurfaceChanged,
    required this.onMaxPriceChanged,
    required this.onOpenNowChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChip(
                label: selectedSport ?? 'Sport',
                selected: selectedSport != null,
                onTap: () => _showSportPicker(context),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: selectedSurface ?? 'Surface',
                selected: selectedSurface != null,
                onTap: () => _showSurfacePicker(context),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: maxPrice != null ? 'Max \$${maxPrice!.toInt()}/hr' : 'Price',
                selected: maxPrice != null,
                onTap: () => _showPricePicker(context),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Open Now',
                    style: TextStyle(
                        color: Color(0xFF003EC7),
                        fontWeight: FontWeight.w600)),
                selected: openNow,
                onSelected: onOpenNowChanged,
                selectedColor: const Color(0xFF003EC7).withAlpha(38),
                checkmarkColor: const Color(0xFF003EC7),
              ),
              if (_hasSelectedFilters()) ...[
                const SizedBox(width: 8),
                ActionChip(
                  avatar: const Icon(Icons.close, size: 14),
                  label: const Text('Clear',
                      style: TextStyle(
                          color: Color(0xFFCC3333),
                          fontWeight: FontWeight.w600)),
                  onPressed: onClear,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  bool _hasSelectedFilters() =>
      selectedSport != null ||
      selectedSurface != null ||
      maxPrice != null ||
      openNow;

  void _showSportPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Select Sport',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
            ListTile(
              title: const Text('All sports'),
              onTap: () {
                onSportChanged(null);
                Navigator.pop(ctx);
              },
            ),
            ..._sportTypes.map((s) => ListTile(
                  leading: Icon(_sportIcons[s] ?? Icons.sports, size: 20),
                  title: Text(s),
                  trailing: selectedSport == s
                      ? const Icon(Icons.check, color: Color(0xFF003EC7))
                      : null,
                  onTap: () {
                    onSportChanged(s);
                    Navigator.pop(ctx);
                  },
                )),
          ],
        ),
      ),
    );
  }

  void _showSurfacePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Select Surface',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
            ListTile(
              title: const Text('All surfaces'),
              onTap: () {
                onSurfaceChanged(null);
                Navigator.pop(ctx);
              },
            ),
            ..._surfaceTypes.map((s) => ListTile(
                  title: Text(s),
                  trailing: selectedSurface == s
                      ? const Icon(Icons.check, color: Color(0xFF003EC7))
                      : null,
                  onTap: () {
                    onSurfaceChanged(s);
                    Navigator.pop(ctx);
                  },
                )),
          ],
        ),
      ),
    );
  }

  void _showPricePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Max Price per Hour',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
            ListTile(
              title: const Text('Any price'),
              onTap: () {
                onMaxPriceChanged(null);
                Navigator.pop(ctx);
              },
            ),
            ...[15, 25, 50, 100].map((p) => ListTile(
                  title: Text('\$${p}/hr'),
                  trailing: maxPrice == p.toDouble()
                      ? const Icon(Icons.check, color: Color(0xFF003EC7))
                      : null,
                  onTap: () {
                    onMaxPriceChanged(p.toDouble());
                    Navigator.pop(ctx);
                  },
                )),
          ],
        ),
      ),
    );
  }
}

const _sportTypes = [
  'Tennis',
  'Basketball',
  'Football',
  'Badminton',
  'Squash',
  'Pickleball'
];
const _surfaceTypes = ['Hard', 'Clay', 'Grass', 'Synthetic', 'Indoor', 'Turf'];

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip(
      {required this.label, this.selected = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color:
              selected ? const Color(0xFF003EC7).withValues(alpha: 0.15) : const Color(0xFFE3E8FF),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? const Color(0xFF003EC7) : const Color(0xFF515F74),
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
