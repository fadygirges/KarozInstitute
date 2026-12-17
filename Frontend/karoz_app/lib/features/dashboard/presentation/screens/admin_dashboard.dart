// ============================================================
// features/dashboard/presentation/screens/dashboards.dart
// SuperAdmin Dashboard + Admin Dashboard + Pending Management
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../../core/utils/api_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/providers/providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../students/presentation/screens/students_screen.dart';

// ════════════════════════════════════════════════════════════
// SUPER ADMIN DASHBOARD - يرى كل شيء
// ════════════════════════════════════════════════════════════
class SuperAdminDashboardScreen extends StatefulWidget {
  const SuperAdminDashboardScreen({super.key});
  @override
  State<SuperAdminDashboardScreen> createState() =>
      _SuperAdminDashboardScreenState();
}

class _SuperAdminDashboardScreenState
    extends State<SuperAdminDashboardScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final l    = lang.locale.languageCode;
    final auth = context.read<AuthProvider>();

    final pages = [
      const _DashboardStatsPage(isSuperAdmin: true),
      const _PendingManagementPage(),
      const _AdminsManagementPage(),
      const _AllStudentsPage(allowedLevelIds: null),
    ];

    return Scaffold(
      appBar: _buildAppBar(
        l == 'ar' ? 'لوحة التحكم الرئيسية' : 'Super Admin Dashboard',
        lang, auth, context,
      ),
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
              icon: const Icon(Icons.dashboard_outlined),
              activeIcon: const Icon(Icons.dashboard),
              label: l == 'ar' ? 'الرئيسية' : 'Home'),
          BottomNavigationBarItem(
              icon: const Icon(Icons.pending_actions_outlined),
              activeIcon: const Icon(Icons.pending_actions),
              label: l == 'ar' ? 'الطلبات' : 'Requests'),
          BottomNavigationBarItem(
              icon: const Icon(Icons.admin_panel_settings_outlined),
              activeIcon: const Icon(Icons.admin_panel_settings),
              label: l == 'ar' ? 'الخدام' : 'servants'),
          BottomNavigationBarItem(
              icon: const Icon(Icons.people_outlined),
              activeIcon: const Icon(Icons.people),
              label: l == 'ar' ? 'المخدومين' : 'Served'),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
// ADMIN DASHBOARD - يرى مراحله فقط
// ════════════════════════════════════════════════════════════
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final lang   = context.watch<LanguageProvider>();
    final l      = lang.locale.languageCode;
    final auth   = context.read<AuthProvider>();
    final levels = auth.adminLevelIds;

    final pages = [
      const _DashboardStatsPage(isSuperAdmin: false),
      _AllStudentsPage(allowedLevelIds: levels),
      _QuizzesAdminPage(allowedLevelIds: levels),
      _ResultsAdminPage(allowedLevelIds: levels),
    ];

    return Scaffold(
      appBar: _buildAppBar(
        l == 'ar' ? 'لوحة الأدمن' : 'Admin Dashboard',
        lang, auth, context,
      ),
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
              icon: const Icon(Icons.dashboard_outlined),
              activeIcon: const Icon(Icons.dashboard),
              label: l == 'ar' ? 'الرئيسية' : 'Home'),
          BottomNavigationBarItem(
              icon: const Icon(Icons.people_outlined),
              activeIcon: const Icon(Icons.people),
              label: l == 'ar' ? 'المخدومين' : 'served'),
          BottomNavigationBarItem(
              icon: const Icon(Icons.quiz_outlined),
              activeIcon: const Icon(Icons.quiz),
              label: l == 'ar' ? 'الكويزات' : 'Quizzes'),
          BottomNavigationBarItem(
              icon: const Icon(Icons.bar_chart_outlined),
              activeIcon: const Icon(Icons.bar_chart),
              label: l == 'ar' ? 'النتائج' : 'Results'),
        ],
      ),
    );
  }
}

// ─── AppBar مشترك ─────────────────────────────────────────
AppBar _buildAppBar(String title, LanguageProvider lang,
    AuthProvider auth, BuildContext context) {
  return AppBar(
    title: Text(title),
    flexibleSpace: Container(
        decoration: const BoxDecoration(gradient: AppGradients.primaryGradient)),
    actions: [
      IconButton(
        icon: const Icon(Icons.language, color: AppColors.gold),
        onPressed: () => lang.toggleLanguage(),
      ),
      IconButton(
        icon: const Icon(Icons.logout, color: AppColors.gold),
        onPressed: () async {
          await auth.logout();
          if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
        },
      ),
    ],
  );
}

// ════════════════════════════════════════════════════════════
// PENDING MANAGEMENT - قبول/رفض المستخدمين المنتظرين
// ════════════════════════════════════════════════════════════
class _PendingManagementPage extends StatefulWidget {
  const _PendingManagementPage();
  @override
  State<_PendingManagementPage> createState() => _PendingManagementPageState();
}

class _PendingManagementPageState extends State<_PendingManagementPage> {
  final _api = ApiService();
  List<PendingUserModel> _pending = [];
  List<LevelModel>       _levels  = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final pr = await _api.get(ApiConstants.pendingUsers);
      final lr = await _api.get(ApiConstants.levels);
      setState(() {
        _pending = (pr.data as List)
            .map((e) => PendingUserModel.fromJson(e)).toList();
        _levels  = (lr.data as List)
            .map((e) => LevelModel.fromJson(e)).toList();
        _loading = false;
      });
    } catch (_) { setState(() => _loading = false); }
  }

  // ─── حوار قبول المستخدم ──────────────────────────────────
  void _showApproveDialog(PendingUserModel user) {
    final lang = context.read<LanguageProvider>();
    final l    = lang.locale.languageCode;

    String      approveAs       = 'Student';
    int?        selectedLevelId;
    int?        selectedTermId;
    List<int>   selectedAdminLevels = [];
    List<TermModel> availableTerms  = [];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: Row(children: [
            const Icon(Icons.how_to_reg, color: AppColors.gold),
            const SizedBox(width: 8),
            Expanded(child: Text(
              l == 'ar' ? 'قبول ${user.fullName}' : 'Approve ${user.fullName}',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15),
            )),
          ]),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              // بيانات المستخدم
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppColors.offWhite,
                    borderRadius: BorderRadius.circular(10)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _InfoRow(Icons.person, l == 'ar' ? 'الاسم' : 'Name', user.fullName),
                  _InfoRow(Icons.phone, l == 'ar' ? 'الهاتف' : 'Phone', user.phone),
                  if (user.studentCode != null)
                    _InfoRow(Icons.badge, l == 'ar' ? 'الكود' : 'Code', user.studentCode!),
                ]),
              ),
              const SizedBox(height: 14),

              // نوع القبول
              Text(l == 'ar' ? 'قبول كـ:' : 'Approve as:',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: _ApproveTypeBtn(
                  label: l == 'ar' ? 'طالب' : 'Student',
                  icon: Icons.school,
                  selected: approveAs == 'Student',
                  onTap: () => setSt(() => approveAs = 'Student'),
                )),
                const SizedBox(width: 8),
                Expanded(child: _ApproveTypeBtn(
                  label: l == 'ar' ? 'أدمن مرحلة' : 'Level Admin',
                  icon: Icons.admin_panel_settings,
                  selected: approveAs == 'Admin',
                  onTap: () => setSt(() => approveAs = 'Admin'),
                )),
              ]),
              const SizedBox(height: 14),

              // إذا طالب: اختار مرحلة وترم
              if (approveAs == 'Student') ...[
                DropdownButtonFormField<int>(
                  value: selectedLevelId,
                  decoration: InputDecoration(
                      labelText: l == 'ar' ? 'المرحلة الدراسية' : 'Study Level',
                      isDense: true),
                  items: _levels.map((lv) => DropdownMenuItem(
                      value: lv.id, child: Text(lv.name, overflow: TextOverflow.ellipsis)))
                      .toList(),
                  onChanged: (v) => setSt(() {
                    selectedLevelId = v;
                    selectedTermId  = null;
                    availableTerms  = _levels
                        .firstWhere((lv) => lv.id == v,
                        orElse: () => LevelModel(id: 0, name: '', orderNumber: 0, terms: []))
                        .terms;
                  }),
                ),
                if (selectedLevelId != null) ...[
                  const SizedBox(height: 10),
                  DropdownButtonFormField<int>(
                    value: selectedTermId,
                    decoration: InputDecoration(
                        labelText: l == 'ar' ? 'الترم' : 'Term', isDense: true),
                    items: availableTerms.map((t) => DropdownMenuItem(
                        value: t.id,
                        child: Text(t.termName(l)))).toList(),
                    onChanged: (v) => setSt(() => selectedTermId = v),
                  ),
                ],
              ],

              // إذا أدمن: اختار مراحل متعددة
              if (approveAs == 'Admin') ...[
                Text(l == 'ar' ? 'المراحل التي يشرف عليها:' : 'Supervised Levels:',
                    style: const TextStyle(fontSize: 13, color: AppColors.grey)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6, runSpacing: 6,
                  children: _levels.map((lv) {
                    final selected = selectedAdminLevels.contains(lv.id);
                    return FilterChip(
                      label: Text(lv.name, style: TextStyle(
                          fontSize: 12,
                          color: selected ? AppColors.white : AppColors.darkBlue)),
                      selected: selected,
                      selectedColor: AppColors.darkBlue,
                      backgroundColor: AppColors.offWhite,
                      onSelected: (v) => setSt(() {
                        if (v) {
                          selectedAdminLevels.add(lv.id);
                        } else {
                          selectedAdminLevels.remove(lv.id);
                        }
                      }),
                    );
                  }).toList(),
                ),
              ],
            ]),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l == 'ar' ? 'إلغاء' : 'Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await _rejectUser(user.userId, user.fullName);
              },
              child: Text(l == 'ar' ? 'رفض' : 'Reject',
                  style: const TextStyle(color: AppColors.error)),
            ),
            ElevatedButton(
              onPressed: () async {
                // تحقق من اكتمال البيانات
                if (approveAs == 'Student' &&
                    (selectedLevelId == null || selectedTermId == null)) {
                  ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                    content: Text(l == 'ar' ? 'اختر المرحلة والترم' : 'Select level and term'),
                    backgroundColor: AppColors.error,
                  ));
                  return;
                }
                if (approveAs == 'Admin' && selectedAdminLevels.isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                    content: Text(l == 'ar' ? 'اختر مرحلة واحدة على الأقل' : 'Select at least one level'),
                    backgroundColor: AppColors.error,
                  ));
                  return;
                }
                Navigator.pop(ctx);
                await _approveUser(
                  userId:          user.userId,
                  approveAs:       approveAs,
                  levelId:         selectedLevelId,
                  termId:          selectedTermId,
                  adminLevelIds:   selectedAdminLevels,
                );
              },
              child: Text(l == 'ar' ? 'قبول' : 'Approve'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _approveUser({
    required int userId,
    required String approveAs,
    int? levelId,
    int? termId,
    List<int> adminLevelIds = const [],
  }) async {
    try {
      await _api.post(ApiConstants.approvePending, data: {
        'userId':       userId,
        'approveAs':    approveAs,
        'levelId':      levelId,
        'termId':       termId,
        'adminLevelIds': adminLevelIds,
      });
      final l = context.read<LanguageProvider>().locale.languageCode;
      showKarozSnackbar(context,
          l == 'ar' ? 'تم القبول بنجاح ✓' : 'Approved successfully ✓');
      _load();
    } catch (e) {
      showKarozSnackbar(context, e.toString(), isError: true);
    }
  }

  Future<void> _rejectUser(int userId, String name) async {
    final confirmed = await showDeleteDialog(context, name);
    if (confirmed != true) return;
    try {
      await _api.delete('${ApiConstants.pendingUsers}/$userId');
      final l = context.read<LanguageProvider>().locale.languageCode;
      showKarozSnackbar(context,
          l == 'ar' ? 'تم الرفض والحذف' : 'Rejected and deleted',
          isError: true);
      _load();
    } catch (e) {
      showKarozSnackbar(context, e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final l    = lang.locale.languageCode;

    if (_loading) return const LoadingWidget();

    if (_pending.isEmpty) {
      return Center(child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle_outline, size: 64, color: AppColors.success),
          const SizedBox(height: 14),
          Text(l == 'ar' ? 'لا يوجد طلبات منتظرة' : 'No pending requests',
              style: const TextStyle(color: AppColors.grey, fontSize: 15)),
        ],
      ));
    }

    return RefreshIndicator(
      color: AppColors.gold,
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _pending.length,
        itemBuilder: (_, i) {
          final u = _pending[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                CircleAvatar(
                  backgroundColor: AppColors.warning.withOpacity(0.15),
                  radius: 24,
                  child: Text(u.fullName.isNotEmpty ? u.fullName[0] : '؟',
                      style: const TextStyle(color: AppColors.warning,
                          fontWeight: FontWeight.bold, fontSize: 18)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(u.fullName, style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(u.phone, style: const TextStyle(
                        color: AppColors.grey, fontSize: 12)),
                    if (u.studentCode != null)
                      Text('${l == 'ar' ? 'الكود' : 'Code'}: ${u.studentCode}',
                          style: const TextStyle(color: AppColors.grey, fontSize: 11)),
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        l == 'ar' ? 'في الانتظار' : 'Pending',
                        style: const TextStyle(fontSize: 10, color: AppColors.warning),
                      ),
                    ),
                  ],
                )),
                ElevatedButton(
                  onPressed: () => _showApproveDialog(u),
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
                  child: Text(l == 'ar' ? 'مراجعة' : 'Review',
                      style: const TextStyle(fontSize: 12)),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
// ADMINS MANAGEMENT - للسوبر أدمن فقط
// ════════════════════════════════════════════════════════════
class _AdminsManagementPage extends StatefulWidget {
  const _AdminsManagementPage();
  @override
  State<_AdminsManagementPage> createState() => _AdminsManagementPageState();
}

class _AdminsManagementPageState extends State<_AdminsManagementPage> {
  final _api  = ApiService();
  List<AdminModel>  _admins = [];
  List<LevelModel>  _levels = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final ar = await _api.get(ApiConstants.admins);
      final lr = await _api.get(ApiConstants.levels);
      setState(() {
        _admins  = (ar.data as List).map((e) => AdminModel.fromJson(e)).toList();
        _levels  = (lr.data as List).map((e) => LevelModel.fromJson(e)).toList();
        _loading = false;
      });
    } catch (_) { setState(() => _loading = false); }
  }

  void _editAdminLevels(AdminModel admin) {
    final lang = context.read<LanguageProvider>();
    final l    = lang.locale.languageCode;
    List<int> selected = List.from(admin.levelIds);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: Text(l == 'ar'
              ? 'تعديل مراحل ${admin.fullName}'
              : 'Edit ${admin.fullName}\'s levels'),
          content: Wrap(
            spacing: 6, runSpacing: 6,
            children: _levels.map((lv) {
              final sel = selected.contains(lv.id);
              return FilterChip(
                label: Text(lv.name,
                    style: TextStyle(fontSize: 12,
                        color: sel ? AppColors.white : AppColors.darkBlue)),
                selected: sel,
                selectedColor: AppColors.darkBlue,
                backgroundColor: AppColors.offWhite,
                onSelected: (v) => setSt(() {
                  if (v) {
                    selected.add(lv.id);
                  } else {
                    selected.remove(lv.id);
                  }
                }),
              );
            }).toList(),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx),
                child: Text(l == 'ar' ? 'إلغاء' : 'Cancel')),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await _api.put(
                      '${ApiConstants.admins}/${admin.userId}/levels',
                      data: selected);
                  showKarozSnackbar(context,
                      l == 'ar' ? 'تم التحديث' : 'Updated');
                  _load();
                } catch (e) {
                  showKarozSnackbar(context, e.toString(), isError: true);
                }
              },
              child: Text(l == 'ar' ? 'حفظ' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final l    = lang.locale.languageCode;

    if (_loading) return const LoadingWidget();
    if (_admins.isEmpty) {
      return Center(child: Text(l == 'ar' ? 'لا يوجد أدمنية' : 'No admins found',
          style: const TextStyle(color: AppColors.grey)));
    }

    return RefreshIndicator(
      color: AppColors.gold,
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _admins.length,
        itemBuilder: (_, i) {
          final a = _admins[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                CircleAvatar(
                  backgroundColor: AppColors.darkBlue.withOpacity(0.1),
                  radius: 22,
                  child: Text(a.fullName.isNotEmpty ? a.fullName[0] : 'A',
                      style: const TextStyle(color: AppColors.darkBlue,
                          fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.fullName, style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(a.phone, style: const TextStyle(
                        color: AppColors.grey, fontSize: 12)),
                    const SizedBox(height: 4),
                    Wrap(spacing: 4, runSpacing: 2,
                      children: a.levelNames.map((ln) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                        ),
                        child: Text(ln, style: const TextStyle(
                            fontSize: 10, color: AppColors.darkBlue)),
                      )).toList(),
                    ),
                  ],
                )),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: AppColors.gold),
                  onPressed: () => _editAdminLevels(a),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
// STATS PAGE
// ════════════════════════════════════════════════════════════
class _DashboardStatsPage extends StatefulWidget {
  final bool isSuperAdmin;
  const _DashboardStatsPage({required this.isSuperAdmin});
  @override
  State<_DashboardStatsPage> createState() => _DashboardStatsPageState();
}

class _DashboardStatsPageState extends State<_DashboardStatsPage> {
  final _api = ApiService();
  DashboardModel? _data;
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final r = await _api.get(ApiConstants.dashboard);
      setState(() { _data = DashboardModel.fromJson(r.data); _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final l    = lang.locale.languageCode;

    if (_loading) return const LoadingWidget();
    if (_data == null) {
      return KarozErrorWidget(
        message: l == 'ar' ? 'تعذر تحميل البيانات' : 'Failed to load',
        onRetry: _load);
    }

    return RefreshIndicator(
      color: AppColors.gold,
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // ترحيب
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppGradients.primaryGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(children: [
              Image.asset(
              'assets/image/karoz1.png',
              width: 45,
              height: 45,
              fit: BoxFit.contain,
            ),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppStrings.get(AppStrings.welcome, l),
                      style: const TextStyle(color: AppColors.white,
                          fontSize: 15, fontWeight: FontWeight.bold)),
                  Text(AppStrings.get(AppStrings.appSubtitle, l),
                      style: const TextStyle(color: AppColors.lightGold, fontSize: 12)),
                ],
              )),
            ]),
          ),
          const SizedBox(height: 16),

          // تنبيه Pending
          if (_data!.pendingUsers > 0)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.warning.withOpacity(0.4)),
              ),
              child: Row(children: [
                const Icon(Icons.notification_important, color: AppColors.warning),
                const SizedBox(width: 8),
                Expanded(child: Text(
                  l == 'ar'
                      ? '${_data!.pendingUsers} مستخدم ينتظر الموافقة'
                      : '${_data!.pendingUsers} user(s) awaiting approval',
                  style: const TextStyle(color: AppColors.warning,
                      fontWeight: FontWeight.w600, fontSize: 13),
                )),
              ]),
            ),

          Text(AppStrings.get(AppStrings.statistics, l),
              style: const TextStyle(fontSize: 16,
                  fontWeight: FontWeight.bold, color: AppColors.darkBlue)),
          const SizedBox(height: 10),

          GridView.count(
            crossAxisCount: 2, shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.5,
            children: [
              StatCard(title: AppStrings.get(AppStrings.totalStudents, l),
                  value: _data!.totalStudents.toString(),
                  icon: Icons.people, color: AppColors.darkBlue),
              StatCard(title: AppStrings.get(AppStrings.totalQuizzes, l),
                  value: _data!.totalQuizzes.toString(),
                  icon: Icons.quiz, color: AppColors.lightBlue),
              StatCard(title: AppStrings.get(AppStrings.totalGraduates, l),
                  value: _data!.totalGraduates.toString(),
                  icon: Icons.school, color: AppColors.gold),
              if (widget.isSuperAdmin)
                StatCard(title: l == 'ar' ? 'الأدمنية' : 'Admins',
                    value: _data!.totalAdmins.toString(),
                    icon: Icons.admin_panel_settings, color: AppColors.success),
              if (!widget.isSuperAdmin)
                StatCard(title: l == 'ar' ? 'في الانتظار' : 'Pending',
                    value: _data!.pendingUsers.toString(),
                    icon: Icons.pending_actions, color: AppColors.warning),
            ],
          ),

          const SizedBox(height: 16),
          Text(AppStrings.get(AppStrings.quickActions, l),
              style: const TextStyle(fontSize: 16,
                  fontWeight: FontWeight.bold, color: AppColors.darkBlue)),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _QuickBtn(
              icon: Icons.person_add,
              label: AppStrings.get(AppStrings.addStudent, l),
              onTap: () => Navigator.pushNamed(context, '/add-student'),
            )),
            const SizedBox(width: 10),
            Expanded(child: _QuickBtn(
              icon: Icons.add_task,
              label: AppStrings.get(AppStrings.createQuiz, l),
              onTap: () => Navigator.pushNamed(context, '/create-quiz'),
            )),
          ]),
        ]),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
// ════════════════════════════════════════════════════════════
// صفحة الطلاب الحقيقية - تعرض الطلاب الفعليين من الـ API
// الباك إند يفلتر تلقائياً: SuperAdmin يرى الكل، Admin يرى مرحلته فقط
// ════════════════════════════════════════════════════════════
class _AllStudentsPage extends StatefulWidget {
  final List<int>? allowedLevelIds;
  const _AllStudentsPage({this.allowedLevelIds});

  @override
  State<_AllStudentsPage> createState() => _AllStudentsPageState();
}

class _AllStudentsPageState extends State<_AllStudentsPage> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentsProvider>().loadStudents();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showAddOrEdit({StudentModel? student}) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StudentFormSheet(
        student: student,
        onSaved: () {
          Navigator.pop(context);
          context.read<StudentsProvider>().loadStudents();
        },
      ),
    );
  }

  Future<void> _delete(StudentModel s) async {
    final l = context.read<LanguageProvider>().locale.languageCode;
    final confirmed = await showDeleteDialog(context, s.fullName);
    if (confirmed != true) return;
    final ok = await context.read<StudentsProvider>().deleteStudent(s.id);
    if (!mounted) return;
    showKarozSnackbar(
      context,
      ok
          ? AppStrings.get(AppStrings.studentDeleted, l)
          : (context.read<StudentsProvider>().error ?? AppStrings.get(AppStrings.error, l)),
      isError: !ok,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<LanguageProvider>().locale.languageCode;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddOrEdit(),
        icon: const Icon(Icons.person_add),
        label: Text(AppStrings.get(AppStrings.addStudent, l)),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: AppStrings.get(AppStrings.searchStudentsHint, l),
              prefixIcon: const Icon(Icons.search, color: AppColors.gold),
              filled: true,
              fillColor: AppColors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
            onChanged: (v) {
              if (v.isEmpty) {
                context.read<StudentsProvider>().loadStudents();
              } else if (v.length >= 2) {
                context.read<StudentsProvider>().search(v);
              }
            },
          ),
        ),
        Expanded(
          child: Consumer<StudentsProvider>(
            builder: (_, provider, __) {
              if (provider.isLoading) return const LoadingWidget();
              if (provider.error != null) {
                return KarozErrorWidget(
                    message: provider.error!, onRetry: () => provider.loadStudents());
              }
              if (provider.students.isEmpty) {
                return Center(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.people_outline, size: 60, color: AppColors.lightGrey),
                    const SizedBox(height: 14),
                    Text(AppStrings.get(AppStrings.noStudentsFound, l),
                        style: const TextStyle(color: AppColors.grey)),
                  ]),
                );
              }
              return RefreshIndicator(
                color: AppColors.gold,
                onRefresh: () => provider.loadStudents(),
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80, top: 6),
                  itemCount: provider.students.length,
                  itemBuilder: (_, i) {
                    final s = provider.students[i];
                    return StudentCard(
                      student: s,
                      lang: l,
                      onEdit: () => _showAddOrEdit(student: s),
                      onDelete: () => _delete(s),
                      onTap: () => Navigator.pushNamed(context, '/year-result',
                          arguments: {'studentId': s.id, 'levelId': s.levelId}),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}

// ════════════════════════════════════════════════════════════
// صفحة الكويزات داخل لوحة الأدمن - نسخة مدمجة بدون AppBar إضافي
// ════════════════════════════════════════════════════════════
class _QuizzesAdminPage extends StatefulWidget {
  final List<int> allowedLevelIds;
  const _QuizzesAdminPage({required this.allowedLevelIds});

  @override
  State<_QuizzesAdminPage> createState() => _QuizzesAdminPageState();
}

class _QuizzesAdminPageState extends State<_QuizzesAdminPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuizProvider>().loadQuizzes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<LanguageProvider>().locale.languageCode;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/create-quiz')
            .then((_) => context.read<QuizProvider>().loadQuizzes()),
        icon: const Icon(Icons.add),
        label: Text(AppStrings.get(AppStrings.createQuiz, l)),
      ),
      body: RefreshIndicator(
        color: AppColors.gold,
        onRefresh: () => context.read<QuizProvider>().loadQuizzes(),
        child: Consumer<QuizProvider>(
          builder: (_, provider, __) {
            if (provider.isLoading) return const LoadingWidget();
            if (provider.error != null) {
              return KarozErrorWidget(
                  message: provider.error!, onRetry: () => provider.loadQuizzes());
            }
            if (provider.quizzes.isEmpty) {
              return Center(
                child: Text(AppStrings.get(AppStrings.noQuizzesYet, l),
                    style: const TextStyle(color: AppColors.grey)),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
              itemCount: provider.quizzes.length,
              itemBuilder: (_, i) {
                final q = provider.quizzes[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/quiz-submissions',
                      arguments: {'quizId': q.id, 'quizTitle': q.title},
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppColors.darkBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.quiz, color: AppColors.darkBlue),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(q.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text('${q.subjectName} • ${q.levelName}',
                                  style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                              const SizedBox(height: 4),
                              Row(children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: (q.isClosed
                                            ? AppColors.error
                                            : q.isNotStarted
                                                ? AppColors.grey
                                                : AppColors.success)
                                        .withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                  child: Text(
                                    q.isClosed
                                        ? (l == 'ar' ? 'مُقفل' : 'Closed')
                                        : q.isNotStarted
                                            ? (l == 'ar' ? 'لم يبدأ' : 'Not started')
                                            : (l == 'ar' ? 'نشط الآن' : 'Active now'),
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: q.isClosed
                                          ? AppColors.error
                                          : q.isNotStarted
                                              ? AppColors.grey
                                              : AppColors.success,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.lightBlue.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                  child: Text(
                                    '${q.submissionsCount} ${AppStrings.get(AppStrings.submissions, l)}',
                                    style: const TextStyle(fontSize: 10, color: AppColors.lightBlue),
                                  ),
                                ),
                                if (q.pendingGradingCount > 0) ...[
                                  const SizedBox(width: 5),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.warning.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                    child: Text(
                                      '${q.pendingGradingCount} ${AppStrings.get(AppStrings.needsGrading, l)}',
                                      style: const TextStyle(fontSize: 10, color: AppColors.warning),
                                    ),
                                  ),
                                ],
                              ]),
                            ],
                          ),
                        ),
                        Text('${q.totalMark}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, color: AppColors.gold, fontSize: 16)),
                      ]),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
// صفحة النتائج - يختار الأدمن طالباً ثم يرى تقريره ويحدد حالته
// النتائج تظهر للأدمن فقط، ولا تظهر للطالب أبداً
// ════════════════════════════════════════════════════════════
class _ResultsAdminPage extends StatefulWidget {
  final List<int> allowedLevelIds;
  const _ResultsAdminPage({required this.allowedLevelIds});

  @override
  State<_ResultsAdminPage> createState() => _ResultsAdminPageState();
}

class _ResultsAdminPageState extends State<_ResultsAdminPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentsProvider>().loadStudents();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<LanguageProvider>().locale.languageCode;

    return Scaffold(
      body: Consumer<StudentsProvider>(
        builder: (_, provider, __) {
          if (provider.isLoading) return const LoadingWidget();
          if (provider.error != null) {
            return KarozErrorWidget(message: provider.error!, onRetry: () => provider.loadStudents());
          }
          if (provider.students.isEmpty) {
            return Center(
              child: Text(AppStrings.get(AppStrings.noStudentsFound, l),
                  style: const TextStyle(color: AppColors.grey)),
            );
          }
          return RefreshIndicator(
            color: AppColors.gold,
            onRefresh: () => provider.loadStudents(),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: provider.students.length,
              itemBuilder: (_, i) {
                final s = provider.students[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.darkBlue.withOpacity(0.1),
                      child: Text(s.fullName.isNotEmpty ? s.fullName[0] : '؟',
                          style: const TextStyle(color: AppColors.darkBlue, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(s.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${s.levelName} • ${l == 'ar' ? 'ترم' : 'Term'} ${s.termNumber}',
                        style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                    trailing: const Icon(Icons.chevron_right, color: AppColors.grey),
                    onTap: () => Navigator.pushNamed(
                      context,
                      s.termNumber == 1 ? '/term1-result' : '/term2-result',
                      arguments: {'studentId': s.id, 'termId': s.termId},
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────
class _ApproveTypeBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _ApproveTypeBtn({required this.label, required this.icon,
    required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: selected ? AppColors.darkBlue : AppColors.offWhite,
        border: Border.all(
            color: selected ? AppColors.gold : AppColors.lightGrey, width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(children: [
        Icon(icon, color: selected ? AppColors.gold : AppColors.grey, size: 24),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(
            fontSize: 12,
            color: selected ? AppColors.gold : AppColors.grey,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
      ]),
    ),
  );
}

class _QuickBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: AppGradients.goldGradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: [
        Icon(icon, color: AppColors.darkBlue, size: 26),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(
            fontWeight: FontWeight.bold, color: AppColors.darkBlue, fontSize: 12),
            textAlign: TextAlign.center),
      ]),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(children: [
      Icon(icon, size: 14, color: AppColors.grey),
      const SizedBox(width: 6),
      Text('$label: ', style: const TextStyle(fontSize: 12, color: AppColors.grey)),
      Expanded(child: Text(value, style: const TextStyle(
          fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.darkBlue))),
    ]),
  );
}
