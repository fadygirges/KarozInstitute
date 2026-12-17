// ============================================================
// features/students/presentation/screens/students_screen.dart
// إدارة الطلاب - بدون إيميل وعمر
// الأدمن يرى مراحله فقط
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../../core/providers/providers.dart';
import '../../../../core/models/models.dart';
import '../../../../core/utils/api_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  final _searchCtrl = TextEditingController();
  List<LevelModel> _levels        = [];
  int? _selectedLevelId;
  int? _selectedTermId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final auth     = context.read<AuthProvider>();
    final provider = context.read<StudentsProvider>();

    // الباك إند يفلتر تلقائياً حسب الدور (JWT claims) - لا حاجة لتمرير فلتر هنا
    await provider.loadStudents(
      levelId: _selectedLevelId,
      termId:  _selectedTermId,
    );

    // جلب المراحل للفلتر (مقيّدة بمرحلة الأدمن إن لم يكن SuperAdmin)
    try {
      final api = ApiService();
      final r   = await api.get(ApiConstants.levels);
      final all = (r.data as List).map((l) => LevelModel.fromJson(l)).toList();

      setState(() {
        if (!auth.isSuperAdmin && auth.adminLevelIds.isNotEmpty) {
          _levels = all.where((l) => auth.adminLevelIds.contains(l.id)).toList();
        } else {
          _levels = all;
        }
      });
    } catch (_) {}
  }

  void _showAddStudentDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StudentFormSheet(
        levels: _levels,
        onSaved: () {
          Navigator.pop(context);
          _loadData();
        },
      ),
    );
  }

  void _showEditDialog(StudentModel student) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StudentFormSheet(
        levels:  _levels,
        student: student,
        onSaved: () {
          Navigator.pop(context);
          _loadData();
        },
      ),
    );
  }

  Future<void> _deleteStudent(StudentModel student) async {
    final confirmed = await showDeleteDialog(context, student.fullName);
    if (confirmed != true) return;
    final ok = await context.read<StudentsProvider>().deleteStudent(student.id);
    if (mounted) {
      final l = context.read<LanguageProvider>().locale.languageCode;
      showKarozSnackbar(
        context,
        ok
            ? (l == 'ar' ? 'تم حذف الطالب' : 'Student deleted')
            : (context.read<StudentsProvider>().error ?? 'فشل الحذف'),
        isError: !ok,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final l    = lang.locale.languageCode;

    return Scaffold(
      appBar: KarozAppBar(
        title: AppStrings.get(AppStrings.students, l),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: AppColors.gold),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddStudentDialog,
        icon: const Icon(Icons.person_add),
        label: Text(AppStrings.get(AppStrings.addStudent, l)),
      ),
      body: Column(children: [
        // شريط البحث
        Padding(
          padding: const EdgeInsets.all(14),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: l == 'ar' ? 'بحث بالاسم أو الهاتف أو الكود...'
                  : 'Search by name, phone, or code...',
              prefixIcon: const Icon(Icons.search, color: AppColors.gold),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchCtrl.clear();
                  context.read<StudentsProvider>().loadStudents();
                },
              )
                  : null,
              filled: true,
              fillColor: AppColors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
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

        // الفلتر النشط
        if (_selectedLevelId != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Chip(
              label: Text(
                _levels.firstWhere((lv) => lv.id == _selectedLevelId,
                    orElse: () =>
                        LevelModel(id: 0, name: '', orderNumber: 0, terms: []))
                    .name,
                style: const TextStyle(fontSize: 12),
              ),
              deleteIcon: const Icon(Icons.close, size: 16),
              onDeleted: () {
                setState(() { _selectedLevelId = null; _selectedTermId = null; });
                _loadData();
              },
              backgroundColor: AppColors.gold.withOpacity(0.15),
            ),
          ),

        // قائمة الطلاب
        Expanded(
          child: Consumer<StudentsProvider>(
            builder: (_, provider, __) {
              if (provider.isLoading) {
                return const LoadingWidget();
              }
              if (provider.error != null) {
                return KarozErrorWidget(
                    message: provider.error!, onRetry: _loadData);
              }
              if (provider.students.isEmpty) {
                return Center(child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.people_outline, size: 60,
                        color: AppColors.lightGrey),
                    const SizedBox(height: 14),
                    Text(l == 'ar' ? 'لا يوجد مخدوم' : 'No Served found',
                        style: const TextStyle(color: AppColors.grey)),
                  ],
                ));
              }

              return RefreshIndicator(
                color: AppColors.gold,
                onRefresh: _loadData,
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: provider.students.length,
                  itemBuilder: (_, i) {
                    final s = provider.students[i];
                    return StudentCard(
                      student: s,
                      lang: l,
                      onEdit:   () => _showEditDialog(s),
                      onDelete: () => _deleteStudent(s),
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

  void _showFilterDialog() {
    final l = context.read<LanguageProvider>().locale.languageCode;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l == 'ar' ? 'فلترة المخدوم' : 'Filter Served'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<int>(
            value: _selectedLevelId,
            decoration: InputDecoration(
                labelText: l == 'ar' ? 'المرحلة' : 'Level'),
            items: [
              DropdownMenuItem(
                  value: null,
                  child: Text(l == 'ar' ? 'كل المراحل' : 'All Levels')),
              ..._levels.map((lv) =>
                  DropdownMenuItem(value: lv.id, child: Text(lv.name))),
            ],
            onChanged: (v) => setState(() {
              _selectedLevelId = v;
              _selectedTermId  = null;
            }),
          ),
          if (_selectedLevelId != null) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: _selectedTermId,
              decoration: InputDecoration(
                  labelText: l == 'ar' ? 'الترم' : 'Term'),
              items: [
                DropdownMenuItem(
                    value: null,
                    child: Text(l == 'ar' ? 'كل الترمين' : 'All Terms')),
                ..._levels
                    .firstWhere((lv) => lv.id == _selectedLevelId,
                    orElse: () => LevelModel(
                        id: 0, name: '', orderNumber: 0, terms: []))
                    .terms
                    .map((t) => DropdownMenuItem(
                    value: t.id, child: Text(t.termName(l)))),
              ],
              onChanged: (v) => setState(() => _selectedTermId = v),
            ),
          ],
        ]),
        actions: [
          TextButton(
            onPressed: () {
              setState(() { _selectedLevelId = null; _selectedTermId = null; });
              _loadData();
              Navigator.pop(context);
            },
            child: Text(l == 'ar' ? 'مسح' : 'Clear'),
          ),
          ElevatedButton(
            onPressed: () { _loadData(); Navigator.pop(context); },
            child: Text(l == 'ar' ? 'تطبيق' : 'Apply'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }
}

// ────────────────────────────────────────────────────────────
// نموذج إضافة/تعديل الطالب - بدون إيميل وعمر
// ────────────────────────────────────────────────────────────
class StudentFormSheet extends StatefulWidget {
  final List<LevelModel>? levels;
  final StudentModel?    student;
  final VoidCallback     onSaved;

  const StudentFormSheet({
    super.key,
    this.levels,
    this.student,
    required this.onSaved,
  });

  @override
  State<StudentFormSheet> createState() => _StudentFormSheetState();
}

class _StudentFormSheetState extends State<StudentFormSheet> {
  final _formKey   = GlobalKey<FormState>();
  final _nameCtrl  = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _codeCtrl  = TextEditingController();
  int? _selectedLevelId;
  int? _selectedTermId;
  bool _isLoading  = false;
  bool _loadingLevels = false;
  List<TermModel> _availableTerms = [];
  late List<LevelModel> _levels;

  @override
  void initState() {
    super.initState();
    _levels = widget.levels ?? [];

    final s = widget.student;
    if (s != null) {
      _nameCtrl.text  = s.fullName;
      _phoneCtrl.text = s.phone;
      _codeCtrl.text  = s.studentCode ?? '';
      _selectedLevelId = s.levelId;
      _selectedTermId  = s.termId;
    }

    if (widget.levels == null) {
      _fetchLevels();
    } else {
      _refreshAvailableTerms();
    }
  }

  /// ✅ يجلب المراحل ذاتياً (مقيّدة بمرحلة الأدمن) عند عدم تمريرها من الأب
  Future<void> _fetchLevels() async {
    setState(() => _loadingLevels = true);
    try {
      final auth = context.read<AuthProvider>();
      final api = ApiService();
      final r = await api.get(ApiConstants.levels);
      var all = (r.data as List).map((l) => LevelModel.fromJson(l)).toList();

      if (!auth.isSuperAdmin && auth.adminLevelIds.isNotEmpty) {
        all = all.where((lv) => auth.adminLevelIds.contains(lv.id)).toList();
      }

      setState(() {
        _levels = all;
        if (_levels.length == 1 && _selectedLevelId == null) {
          _selectedLevelId = _levels.first.id;
        }
        _loadingLevels = false;
        _refreshAvailableTerms();
      });
    } catch (_) {
      setState(() => _loadingLevels = false);
    }
  }

  void _refreshAvailableTerms() {
    if (_selectedLevelId == null) return;
    _availableTerms = _levels
        .firstWhere((l) => l.id == _selectedLevelId,
            orElse: () => LevelModel(id: 0, name: '', orderNumber: 0, terms: []))
        .terms;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLevelId == null || _selectedTermId == null) {
      showKarozSnackbar(context,
          context.read<LanguageProvider>().isArabic
              ? 'اختر المرحلة والترم' : 'Select level and term',
          isError: true);
      return;
    }

    setState(() => _isLoading = true);
    final provider = context.read<StudentsProvider>();
    final l = context.read<LanguageProvider>().locale.languageCode;
    bool success;

    if (widget.student == null) {
      // إضافة طالب جديد - بدون إيميل وعمر
      success = await provider.createStudent(
        fullName:       _nameCtrl.text.trim(),
        phone:          _phoneCtrl.text.trim(),
        password:       _passCtrl.text,
        studentCode:    _codeCtrl.text.trim().isEmpty ? null : _codeCtrl.text.trim(),
        levelId:        _selectedLevelId!,
        termId:         _selectedTermId!,
        enrollmentDate: DateTime.now(),
      );
    } else {
      // تعديل بيانات طالب
      success = await provider.updateStudent(
        widget.student!.id,
        fullName: _nameCtrl.text.trim(),
        phone:    _phoneCtrl.text.trim(),
        levelId:  _selectedLevelId!,
        termId:   _selectedTermId!,
      );
    }

    setState(() => _isLoading = false);

    if (mounted) {
      showKarozSnackbar(
        context,
        success
            ? (l == 'ar' ? 'تم الحفظ بنجاح ✓' : 'Saved successfully ✓')
            : (provider.error ?? (l == 'ar' ? 'فشل الحفظ' : 'Save failed')),
        isError: !success,
      );
      if (success) widget.onSaved();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang   = context.watch<LanguageProvider>();
    final l      = lang.locale.languageCode;
    final isEdit = widget.student != null;

    return Container(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // Handle
            Center(child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.lightGrey,
                  borderRadius: BorderRadius.circular(2)),
            )),
            const SizedBox(height: 16),
            Text(
              isEdit
                  ? (l == 'ar' ? 'تعديل بيانات المخدوم' : 'Edit Served')
                  : (l == 'ar' ? 'إضافة مخدوم جديد' : 'Add New Served'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold,
                  color: AppColors.darkBlue),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),

            // الاسم
            TextFormField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: AppStrings.get(AppStrings.fullName, l),
                prefixIcon: const Icon(Icons.person_outline),
              ),
              validator: (v) => (v?.trim().isEmpty ?? true)
                  ? AppStrings.get(AppStrings.enterFullName, l) : null,
            ),
            const SizedBox(height: 12),

            // رقم الهاتف مع تحقق
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(11)],
              decoration: InputDecoration(
                labelText: AppStrings.get(AppStrings.phone, l),
                prefixIcon: const Icon(Icons.phone_outlined),
                hintText: '01xxxxxxxxx',
              ),
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return AppStrings.get(AppStrings.enterPhone, l);
                }
                return AuthProvider.validatePhone(v);
              },
            ),
            const SizedBox(height: 12),

            // الكود (اختياري)
            TextFormField(
              controller: _codeCtrl,
              decoration: InputDecoration(
                labelText: '${AppStrings.get(AppStrings.studentCode, l)} (${l == 'ar' ? 'اختياري' : 'Optional'})',
                prefixIcon: const Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 12),

            // كلمة المرور (للإضافة فقط)
            if (!isEdit) ...[
              TextFormField(
                controller: _passCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: AppStrings.get(AppStrings.password, l),
                  prefixIcon: const Icon(Icons.lock_outline),
                  helperText: l == 'ar'
                      ? '8 أحرف على الأقل، حروف وأرقام'
                      : 'Min 8 chars, letters and numbers',
                  helperStyle: const TextStyle(fontSize: 11),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return AppStrings.get(AppStrings.enterPassword, l);
                  }
                  return AuthProvider.validatePassword(v);
                },
              ),
              const SizedBox(height: 12),
            ],

            // المرحلة
            _loadingLevels
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                        child: CircularProgressIndicator(color: AppColors.gold, strokeWidth: 2)),
                  )
                : DropdownButtonFormField<int>(
                    value: _selectedLevelId,
                    decoration: InputDecoration(
                      labelText: l == 'ar' ? 'المرحلة الدراسية' : 'Study Level',
                      prefixIcon: const Icon(Icons.layers_outlined),
                    ),
                    items: _levels.map((lv) =>
                        DropdownMenuItem(value: lv.id, child: Text(lv.name))).toList(),
                    onChanged: (v) => setState(() {
                      _selectedLevelId = v;
                      _selectedTermId  = null;
                      _refreshAvailableTerms();
                    }),
                    validator: (v) => v == null
                        ? (l == 'ar' ? 'اختر المرحلة' : 'Select level') : null,
                  ),
            const SizedBox(height: 12),

            // الترم
            DropdownButtonFormField<int>(
              value: _selectedTermId,
              decoration: InputDecoration(
                labelText: l == 'ar' ? 'الترم' : 'Term',
                prefixIcon: const Icon(Icons.calendar_today_outlined),
              ),
              items: _availableTerms.map((t) =>
                  DropdownMenuItem(value: t.id, child: Text(t.termName(l)))).toList(),
              onChanged: (v) => setState(() => _selectedTermId = v),
              validator: (v) => v == null
                  ? (l == 'ar' ? 'اختر الترم' : 'Select term') : null,
            ),
            const SizedBox(height: 22),

            // زر الحفظ
            PrimaryButton(
              label: isEdit
                  ? (l == 'ar' ? 'حفظ التعديلات' : 'Save Changes')
                  : (l == 'ar' ? 'إضافة المخدوم' : 'Add Served'),
              isLoading: _isLoading,
              onPressed: _save,
              icon: isEdit ? Icons.save : Icons.person_add,
            ),
            const SizedBox(height: 8),
          ]),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose();
    _passCtrl.dispose(); _codeCtrl.dispose();
    super.dispose();
  }
}

// ─── StudentCard محدّث ────────────────────────────────────────
class StudentCard extends StatelessWidget {
  final StudentModel student;
  final String lang;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const StudentCard({
    super.key,
    required this.student,
    required this.lang,
    this.onEdit,
    this.onDelete,
    this.onTap,
  });

  Color get _statusColor {
    switch (student.status) {
      case 'Active':    return AppColors.success;
      case 'Pending':   return AppColors.warning;
      case 'Repeated':  return AppColors.warning;
      case 'Graduated': return AppColors.gold;
      case 'Failed':    return AppColors.error;
      default:          return AppColors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          CircleAvatar(
            backgroundColor: AppColors.darkBlue,
            radius: 24,
            child: Text(
              student.fullName.isNotEmpty ? student.fullName[0].toUpperCase() : '؟',
              style: const TextStyle(color: AppColors.gold,
                  fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(student.fullName, style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 14,
                  color: AppColors.darkBlue)),
              const SizedBox(height: 3),
              Text('${student.levelName} • ${lang == 'ar'
                  ? 'ترم ${student.termNumber}' : 'Term ${student.termNumber}'}',
                  style: const TextStyle(fontSize: 11, color: AppColors.grey)),
              const SizedBox(height: 3),
              Row(children: [
                const Icon(Icons.phone, size: 11, color: AppColors.grey),
                const SizedBox(width: 3),
                Text(student.phone,
                    style: const TextStyle(fontSize: 11, color: AppColors.grey)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    student.statusLabel(lang),
                    style: TextStyle(fontSize: 10, color: _statusColor),
                  ),
                ),
              ]),
            ],
          )),
          if (onEdit != null || onDelete != null)
            PopupMenuButton(
              icon: const Icon(Icons.more_vert, color: AppColors.grey),
              itemBuilder: (_) => [
                if (onEdit != null)
                  PopupMenuItem(value: 'edit',
                      child: Text(lang == 'ar' ? 'تعديل' : 'Edit')),
                if (onDelete != null)
                  PopupMenuItem(value: 'delete',
                      child: Text(lang == 'ar' ? 'حذف' : 'Delete',
                          style: const TextStyle(color: AppColors.error))),
              ],
              onSelected: (v) {
                if (v == 'edit') onEdit?.call();
                if (v == 'delete') onDelete?.call();
              },
            ),
        ]),
      ),
      ),
    );
  }
}
