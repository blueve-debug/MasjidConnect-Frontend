import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/masjid_model.dart';
import '../providers/masjid_provider.dart';
import '../services/share.dart';
import '../widgets.dart';
import 'donate.dart';

const _kBrandGreen = Color(0xFF0E6B3A);
const _kBrandDark = Color(0xFF084B28);
const _kSoftMint = Color(0xFFE7F3EC);
const _kBorderMint = Color(0xFFDFE9E3);

class MadrasasPage extends StatefulWidget {
  final String initialQuery;
  const MadrasasPage({super.key, this.initialQuery = ''});

  @override
  State<MadrasasPage> createState() => _MadrasasPageState();
}

class _MadrasasPageState extends State<MadrasasPage> {
  late String _q = widget.initialQuery;
  int _filter = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MasjidProvider>().fetchMadrasas(
        q: _q.isEmpty ? null : _q,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<MasjidProvider>();
    var list = prov.madrasas.where((md) {
      final hay = '${md.name} ${md.area} ${md.city} ${md.about}'.toLowerCase();
      return hay.contains(_q.trim().toLowerCase());
    }).toList();

    if (_filter == 1) {
      list = list
          .where((md) => md.about.toLowerCase().contains('hifz'))
          .toList();
    } else if (_filter == 2) {
      list = list
          .where((md) => md.about.toLowerCase().contains('girl'))
          .toList();
    } else if (_filter == 3) {
      list = List.of(list)..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F4),
      appBar: const GreenHeader(
        title: 'Madrasas & Islamic Schools',
        subtitle: 'Search, visit & support verified madrasas',
        back: true,
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              children: [
                TextFormField(
                  initialValue: _q,
                  onChanged: (v) => setState(() => _q = v),
                  decoration: InputDecoration(
                    hintText: 'Search madrasa, area or course (e.g. Hifz)',
                    prefixIcon: const Icon(Icons.search, color: _kBrandGreen),
                    filled: true,
                    fillColor: const Color(0xFFF3F6F4),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: _kBorderMint),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: _kBorderMint),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final entry in const [
                        (0, 'All'),
                        (1, 'Hifz & Nazra'),
                        (2, 'Girls Madrasah'),
                        (3, 'Nearby'),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(entry.$2),
                            selected: _filter == entry.$1,
                            selectedColor: _kBrandGreen,
                            backgroundColor: const Color(0xFFF1F5F3),
                            showCheckmark: false,
                            labelStyle: TextStyle(
                              color: _filter == entry.$1
                                  ? Colors.white
                                  : const Color(0xFF28312C),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                            onSelected: (_) =>
                                setState(() => _filter = entry.$1),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('No madrasa found'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                    itemCount: list.length,
                    itemBuilder: (_, i) => _MadrasaCard(md: list[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _MadrasaCard extends StatelessWidget {
  final MasjidModel md;
  const _MadrasaCard({required this.md});

  @override
  Widget build(BuildContext context) {
    final parentMasjid = md;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _kBorderMint),
        boxShadow: [
          BoxShadow(
            color: _kBrandDark.withValues(alpha: 0.045),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  md.imageUrl ?? '',
                  width: 58,
                  height: 58,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 58,
                    height: 58,
                    color: _kSoftMint,
                    child: const Icon(Icons.school, color: _kBrandGreen),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            md.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        if (md.verified)
                          const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: Icon(
                              Icons.verified,
                              color: _kBrandGreen,
                              size: 16,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${md.location} • ${md.distanceKm.toStringAsFixed(1)} km',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF5D6A63),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => showShareSheet(
                  context,
                  title: md.name,
                  message:
                      '*${md.name}*\n${md.fullAddress}\n${md.about}',
                  path: '/masjid/${md.id}',
                ),
                icon: const Icon(Icons.share, color: _kBrandGreen, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F9F7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _kBorderMint),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  md.about.isNotEmpty ? md.about : 'Islamic Education & Madrasa',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF213128),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  md.fullAddress,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF5D6A63),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _kBrandGreen,
                    side: const BorderSide(color: _kBrandGreen),
                  ),
                  onPressed: () => openMapDirections(
                    context,
                    lat: md.lat,
                    lng: md.lng,
                    label: md.name,
                    address: md.address,
                  ),
                  icon: const Icon(Icons.directions, size: 17),
                  label: const Text('Directions'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kBrandGreen,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DonatePage(masjid: parentMasjid),
                    ),
                  ),
                  icon: const Icon(Icons.volunteer_activism, size: 17),
                  label: const Text('Support'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
