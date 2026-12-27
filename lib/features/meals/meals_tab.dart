import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/ui.dart';
import '../../data/catalog.dart';
import '../../services/app_data.dart';

class MealsTab extends StatefulWidget {
  const MealsTab({super.key});
  @override
  State<MealsTab> createState() => _MealsTabState();
}

class _MealsTabState extends State<MealsTab> {
  final _search = TextEditingController();
  int _slot = 0;
  bool _fav = false, _quick = false, _veg = false;
  static const _slots = ['All', 'Breakfast', 'Lunch', 'Dinner'];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Meal> _filtered(List<String> favs) {
    final q = _search.text.trim().toLowerCase();
    return meals.where((m) {
      if (_slot > 0 && m.slot != _slots[_slot].toLowerCase()) return false;
      if (_fav && !favs.contains(m.id)) return false;
      if (_quick && m.prepMin > 10) return false;
      if (_veg && !m.vegetarian) return false;
      if (q.isNotEmpty) {
        final hay = '${m.name} ${m.ingredients.map((e) => e.$1).join(' ')}'
            .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  void _filter() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchRow(
                title: 'Quick meals',
                subtitle: '10 minutes or less',
                value: _quick,
                onChanged: (v) {
                  setState(() => _quick = v);
                  setS(() {});
                },
              ),
              SwitchRow(
                title: 'Vegetarian only',
                value: _veg,
                onChanged: (v) {
                  setState(() => _veg = v);
                  setS(() {});
                },
              ),
              SwitchRow(
                title: 'Favorites only',
                value: _fav,
                onChanged: (v) {
                  setState(() => _fav = v);
                  setS(() {});
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final favs = data.favorites;
    final list = _filtered(favs);
    final featured = list.isEmpty ? null : list.first;
    final rest = list.length > 1 ? list.sublist(1) : <Meal>[];

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    child: Text(
                      'Simple, satisfying meals',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Favorites',
                    onPressed: () => setState(() => _fav = !_fav),
                    icon: Icon(
                      _fav ? Icons.favorite : Icons.favorite_border,
                      color: context.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Less deciding. More enjoying your lunch break.',
                style: hint(context, 13.5),
              ),
              const FieldLabel('Find your next meal'),
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Search meals or ingredients',
                  suffixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 14),
              AppSegmented(
                options: _slots,
                index: _slot,
                onChanged: (i) => setState(() => _slot = i),
              ),
              const SizedBox(height: 16),
              if (featured == null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                      'No meals match. Try clearing a filter.',
                      style: hint(context),
                    ),
                  ),
                )
              else
                AppCard(
                  padding: const EdgeInsets.all(12),
                  onTap: () => context.push('/meal/${featured.id}'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Visual(featured.icon, height: 170),
                      const SizedBox(height: 12),
                      Pill('${featured.slot.toUpperCase()} PICK'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  featured.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(featured.meta, style: hint(context, 12)),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => data.toggleFavorite(featured.id),
                            icon: Icon(
                              favs.contains(featured.id)
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: context.accent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              SectionTitle(
                'Easy everyday picks',
                action: 'Filter ≡',
                onAction: _filter,
              ),
              for (final m in rest) ...[
                AppCard(
                  onTap: () => context.push('/meal/${m.id}'),
                  child: Row(
                    children: [
                      ThumbIcon(m.icon, size: 64),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              '${m.prepMin} min · ${cap2(m.slot)}',
                              style: hint(context, 12),
                            ),
                            Text(
                              '${m.vegetarian ? 'Vegetarian · ' : ''}View recipe →',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => data.toggleFavorite(m.id),
                        icon: Icon(
                          favs.contains(m.id)
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: context.accent,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 4),
              Text(
                'Contains sesame in some recipes. Check ingredient labels for allergens. Calories are estimates, not a prescription.',
                style: hint(context, 11.5),
              ),
            ],
          ),
        ),
        if (featured != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: AppButton(
              'Add to my plan',
              icon: Icons.add,
              onPressed: () => context.push('/meal/${featured.id}/add'),
            ),
          ),
      ],
    );
  }
}

String cap2(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
