import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_notifier.dart';
import '../../data/models/skincare_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/skincare_provider.dart';
import 'routine_detail_screen.dart';

class SkincareScreen extends StatefulWidget {
  const SkincareScreen({super.key});

  @override
  State<SkincareScreen> createState() => _SkincareScreenState();
}

class _SkincareScreenState extends State<SkincareScreen> {
  final ScrollController _scrollController = ScrollController();

  // Generate form state
  String _selectedSkinType = 'oily';
  String _selectedBudget = 'medium';
  final _concernsController = TextEditingController();

  final skinTypes = [
    {'value': 'oily', 'label': 'Berminyak', 'emoji': '💧'},
    {'value': 'dry', 'label': 'Kering', 'emoji': '🌵'},
    {'value': 'combination', 'label': 'Kombinasi', 'emoji': '⚖️'},
    {'value': 'normal', 'label': 'Normal', 'emoji': '✨'},
    {'value': 'sensitive', 'label': 'Sensitif', 'emoji': '🌸'},
  ];

  final budgets = [
    {'value': 'low', 'label': 'Hemat', 'emoji': '💚', 'desc': '< 200rb'},
    {'value': 'medium', 'label': 'Menengah', 'emoji': '💛', 'desc': '200-500rb'},
    {'value': 'high', 'label': 'Premium', 'emoji': '💜', 'desc': '> 500rb'},
  ];

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    final provider = context.read<SkincareProvider>();
    provider.fetchRoutines(auth.token!);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 100) {
        provider.fetchRoutines(auth.token!);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _concernsController.dispose();
    super.dispose();
  }

  String formatDate(String date) {
    try {
      final parsed = DateTime.parse(date);
      return DateFormat('dd MMM yyyy').format(parsed);
    } catch (_) {
      return date;
    }
  }

  Future<void> _refresh() async {
    final auth = context.read<AuthProvider>();
    final provider = context.read<SkincareProvider>();
    provider.reset();
    await provider.fetchRoutines(auth.token!);
  }

  void _showGenerateDialog() {
    _selectedSkinType = 'oily';
    _selectedBudget = 'medium';
    _concernsController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _buildGenerateSheet(sheetContext),
    );
  }

  Widget _buildGenerateSheet(BuildContext sheetContext) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return StatefulBuilder(
      builder: (context, setSheetState) {
        return Consumer<SkincareProvider>(
          builder: (context, provider, _) {
            return Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Handle
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.secondary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Title
                    const Row(
                      children: [
                        Icon(Icons.spa_rounded, color: AppColors.primary, size: 24),
                        SizedBox(width: 10),
                        Text(
                          "Buat Rutinitas Personal",
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "AI akan membuat rutinitas perawatan wajah\nyang disesuaikan untukmu",
                      style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                    ),

                    const SizedBox(height: 24),

                    // Skin Type
                    const Text(
                      "Tipe Kulit",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: skinTypes.map((type) {
                        final isSelected = _selectedSkinType == type['value'];
                        return GestureDetector(
                          onTap: () => setSheetState(() =>
                          _selectedSkinType = type['value']!),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : (isDark
                                  ? AppColors.darkCard
                                  : AppColors.accent.withValues(alpha: 0.5)),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.secondary.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(type['emoji']!, style: const TextStyle(fontSize: 16)),
                                const SizedBox(width: 6),
                                Text(
                                  type['label']!,
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : null,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 20),

                    // Budget
                    const Text(
                      "Budget",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: budgets.map((b) {
                        final isSelected = _selectedBudget == b['value'];
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setSheetState(() =>
                            _selectedBudget = b['value']!),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : (isDark
                                    ? AppColors.darkCard
                                    : AppColors.accent.withValues(alpha: 0.5)),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.secondary.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(b['emoji']!,
                                      style: const TextStyle(fontSize: 18)),
                                  const SizedBox(height: 4),
                                  Text(
                                    b['label']!,
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : null,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    b['desc']!,
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white70
                                          : AppColors.textMuted,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 20),

                    // Concerns
                    const Text(
                      "Masalah Kulit",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _concernsController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: 'Contoh: jerawat, flek hitam, pori-pori besar',
                        hintStyle: const TextStyle(fontSize: 13),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Generate button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: provider.isGenerating
                            ? null
                            : () async {
                          if (_concernsController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Masukkan masalah kulit terlebih dahulu"),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            return;
                          }

                          final token = context.read<AuthProvider>().token!;
                          final routine = await provider.generateRoutine(
                            token,
                            skinType: _selectedSkinType,
                            skinConcerns: _concernsController.text.trim(),
                            budget: _selectedBudget,
                          );

                          if (!sheetContext.mounted) return;
                          Navigator.pop(sheetContext);

                          if (routine != null && context.mounted) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    RoutineDetailScreen(routine: routine),
                              ),
                            );
                          } else if (provider.errorMessage != null &&
                              context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(provider.errorMessage!),
                                backgroundColor: Colors.redAccent,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: provider.isGenerating
                            ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              'AI sedang menganalisis...',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        )
                            : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.auto_awesome_rounded, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'Buat Rutinitas',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDelete(SkincareRoutineModel routine) {
    final auth = context.read<AuthProvider>();
    final provider = context.read<SkincareProvider>();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Rutinitas'),
        content: Text('Hapus "${routine.routineTitle}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              provider.deleteRoutine(auth.token!, routine.id);
              Navigator.pop(context);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<SkincareProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const Icon(Icons.spa_rounded, color: AppColors.primary, size: 24),
            const SizedBox(width: 8),
            const Text(
              'SkincareAI',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Ubah tema',
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: AppColors.primary,
            ),
            onPressed: () => context.read<ThemeNotifier>().toggleTheme(),
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout_rounded, color: AppColors.primary),
            onPressed: () {
              auth.logout();
              context.read<SkincareProvider>().reset();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showGenerateDialog,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.auto_awesome_rounded),
        label: const Text(
          'Buat Rutinitas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _refresh,
            color: AppColors.primary,
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(bottom: 100, top: 8),
              itemCount: _listItemCount(provider),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    children: [
                      _buildHeader(auth.user?.username ?? 'User',
                          provider.routines.length),
                      const SizedBox(height: 8),
                    ],
                  );
                }

                if (provider.routines.isEmpty && !provider.isLoading) {
                  return _buildEmpty();
                }

                final i = index - 1;
                if (i < provider.routines.length) {
                  return _buildCard(provider.routines[i]);
                }

                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                );
              },
            ),
          ),
          if (provider.isGenerating)
            Container(
              color: Colors.black.withValues(alpha: 0.5),
              child: Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 40),
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        blurRadius: 24,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 52,
                        height: 52,
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                          strokeWidth: 3,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        '🌸 AI sedang menganalisis',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Membuat rutinitas perawatan\nyang personal untukmu...',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isDark ? Colors.white60 : AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  int _listItemCount(SkincareProvider provider) {
    if (provider.routines.isEmpty && !provider.isLoading) return 2;
    return 1 + provider.routines.length + (provider.isLoading ? 1 : 0);
  }

  Widget _buildHeader(String username, int count) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.gold],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.face_retouching_natural,
                color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, $username ✨',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$count rutinitas tersimpan • tarik untuk refresh',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 48),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.secondary.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.spa_outlined,
            size: 72,
            color: AppColors.primary.withValues(alpha: 0.35),
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum ada rutinitas',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tekan tombol "Buat Rutinitas" untuk\nmendapatkan program perawatan\npersonal dari AI',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(SkincareRoutineModel routine) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    String skinEmoji(String t) {
      const m = {'oily': '💧', 'dry': '🌵', 'combination': '⚖️', 'normal': '✨', 'sensitive': '🌸'};
      return m[t] ?? '✨';
    }

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RoutineDetailScreen(routine: routine),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.secondary.withValues(alpha: 0.35),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.gold],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  skinEmoji(routine.skinType),
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    routine.routineTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _miniChip(
                        routine.skinTypeLabel,
                        AppColors.primary,
                      ),
                      _miniChip(
                        routine.budgetLabel,
                        AppColors.gold,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatDate(routine.createdAt),
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            // Actions
            Column(
              children: [
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.primary.withValues(alpha: 0.6),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Colors.redAccent, size: 20),
                  onPressed: () => _confirmDelete(routine),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
