import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/formatters/formatters.dart';
import '../../../../injection.dart';
import '../../../departments/presentation/bloc/department_bloc.dart';
import '../../../departments/presentation/bloc/department_event.dart';
import '../../../departments/presentation/bloc/department_state.dart';
import '../../domain/entity/employee.dart';
import '../../domain/entity/employee_draft.dart';
import '../bloc/employee_form_bloc.dart';
import '../bloc/employee_form_event.dart';
import '../bloc/employee_form_state.dart';
import '../widget/employee_avatar.dart';

/// Pushes the create/edit form with its own [EmployeeFormBloc].
Future<Employee?> openEmployeeForm(BuildContext context, {Employee? employee}) {
  final dependencies = context.read<AppDependencies>();
  return Navigator.of(context).push<Employee>(
    MaterialPageRoute(
      builder: (_) => BlocProvider(
        create: (_) => dependencies.createEmployeeFormBloc(employee: employee),
        child: EmployeeFormView(employee: employee),
      ),
    ),
  );
}

class EmployeeFormView extends StatefulWidget {
  const EmployeeFormView({super.key, this.employee});

  final Employee? employee;

  @override
  State<EmployeeFormView> createState() => _EmployeeFormViewState();
}

class _EmployeeFormViewState extends State<EmployeeFormView> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _code;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _designation;
  late final TextEditingController _salary;
  late final TextEditingController _joiningDateText;

  int? _departmentId;
  String _status = 'active';
  DateTime? _joiningDate;

  Uint8List? _pickedBytes;
  String? _pickedName;
  bool _pickingImage = false;
  bool _missingDepartment = false;

  bool get _isEditing => widget.employee != null;

  @override
  void initState() {
    super.initState();
    final employee = widget.employee;

    _firstName = TextEditingController(text: employee?.firstName ?? '');
    _lastName = TextEditingController(text: employee?.lastName ?? '');
    _code = TextEditingController(text: employee?.employeeCode ?? '');
    _email = TextEditingController(text: employee?.email ?? '');
    _phone = TextEditingController(text: employee?.phone ?? '');
    _designation = TextEditingController(text: employee?.designation ?? '');
    _salary = TextEditingController(
      text: employee == null ? '' : employee.salary.toStringAsFixed(0),
    );
    _joiningDate = employee?.joiningDate;
    _joiningDateText = TextEditingController(
      text: employee == null ? '' : formatIsoDate(employee.joiningDate),
    );
    _departmentId = employee?.departmentId;
    _status = employee?.status ?? 'active';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final departments = context.read<DepartmentBloc>();
      if (!departments.state.loaded && !departments.state.loading) {
        departments.add(const DepartmentsRequested());
      }
    });
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _code.dispose();
    _email.dispose();
    _phone.dispose();
    _designation.dispose();
    _salary.dispose();
    _joiningDateText.dispose();
    super.dispose();
  }

  String? _serverError(String key) =>
      context.read<EmployeeFormBloc>().state.fieldErrors[key];

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _joiningDate ?? now,
      firstDate: DateTime(1985),
      lastDate: now,
      helpText: 'Select joining date',
    );

    if (picked == null) return;
    setState(() {
      _joiningDate = picked;
      _joiningDateText.text = formatIsoDate(picked);
    });
  }

  Future<void> _pickPhoto(ImageSource source) async {
    setState(() => _pickingImage = true);

    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 900,
        imageQuality: 85,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      if (bytes.lengthInBytes > 2 * 1024 * 1024) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please choose an image under 2 MB.')),
        );
        return;
      }

      setState(() {
        _pickedBytes = bytes;
        _pickedName = file.name;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not read that image. Please try another one.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }

  void _save() {
    FocusScope.of(context).unfocus();
    setState(() => _missingDepartment = false);

    if (!_formKey.currentState!.validate()) return;

    if (_departmentId == null) {
      setState(() => _missingDepartment = true);
      return;
    }

    final draft = EmployeeDraft(
      employeeCode: _code.text.trim().toUpperCase(),
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      email: _email.text.trim().toLowerCase(),
      phone: _phone.text.trim(),
      departmentId: _departmentId!,
      designation: _designation.text.trim(),
      joiningDate: formatIsoDate(_joiningDate!),
      status: _status,
      salary: double.tryParse(_salary.text.trim()) ?? 0,
    );

    context.read<EmployeeFormBloc>().add(
      EmployeeFormSubmitted(
        draft: draft,
        photoBytes: _pickedBytes,
        photoName: _pickedName,
      ),
    );
  }

  void _onSaved(Employee saved, String? photoWarning) {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(saved);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          photoWarning ??
              (_isEditing ? 'Employee updated.' : 'Employee added.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<EmployeeFormBloc, EmployeeFormState>(
      listenWhen: (previous, current) =>
          previous.saved != current.saved ||
          previous.failure != current.failure,
      listener: (context, state) {
        if (state.saved != null) {
          _onSaved(state.saved!, state.photoWarning);
        } else if (state.fieldErrors.isNotEmpty) {
          _formKey.currentState?.validate();
        }
      },
      child: BlocBuilder<EmployeeFormBloc, EmployeeFormState>(
        builder: (context, formState) {
          final failure = formState.failure;
          final fieldErrors = formState.fieldErrors;
          final hasErrors = failure != null || _missingDepartment;

          return Scaffold(
            appBar: AppBar(
              title: Text(_isEditing ? 'Edit employee' : 'Add employee'),
            ),
            body: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  if (hasErrors) ...[
                    _errorBanner(
                      context,
                      failure: failure,
                      fieldErrors: fieldErrors,
                    ),
                    const SizedBox(height: 16),
                  ],
                  _photoSection(context),
                  _section(
                    context,
                    title: 'Personal details',
                    children: [
                      TextFormField(
                        controller: _firstName,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'First name',
                        ),
                        validator: (value) {
                          final required = _required(value, 'First name');
                          if (required != null) return required;
                          return _serverError('first_name');
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _lastName,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Last name',
                        ),
                        validator: (value) {
                          final required = _required(value, 'Last name');
                          if (required != null) return required;
                          return _serverError('last_name');
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Work email',
                          prefixIcon: Icon(Icons.mail_outline),
                        ),
                        validator: (value) {
                          final required = _required(value, 'Email');
                          if (required != null) return required;
                          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(value!.trim())) {
                            return 'Enter a valid email address.';
                          }
                          return _serverError('email');
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone (optional)',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (value) {
                          final phone = value?.trim() ?? '';
                          if (phone.isEmpty) return _serverError('phone');
                          if (!RegExp(r'^[0-9+\-() ]{7,20}$').hasMatch(phone)) {
                            return 'Enter a valid phone number.';
                          }
                          return _serverError('phone');
                        },
                      ),
                    ],
                  ),
                  _section(
                    context,
                    title: 'Employment',
                    children: [
                      TextFormField(
                        controller: _code,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          labelText: 'Employee code',
                          hintText: 'EMP025',
                        ),
                        validator: (value) {
                          final required = _required(value, 'Employee code');
                          if (required != null) return required;
                          if (!RegExp(r'^[A-Za-z0-9_-]{3,20}$')
                              .hasMatch(value!.trim())) {
                            return 'Use 3-20 letters, numbers, - or _.';
                          }
                          return _serverError('employee_code');
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _designation,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Designation',
                          hintText: 'Software Engineer',
                        ),
                        validator: (value) {
                          final required = _required(value, 'Designation');
                          if (required != null) return required;
                          return _serverError('designation');
                        },
                      ),
                      const SizedBox(height: 12),
                      _departmentField(context, fieldErrors),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _joiningDateText,
                        readOnly: true,
                        onTap: _pickDate,
                        decoration: const InputDecoration(
                          labelText: 'Joining date',
                          hintText: 'YYYY-MM-DD',
                          suffixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        validator: (value) {
                          if (_joiningDate == null) {
                            return 'Select a joining date.';
                          }
                          return _serverError('joining_date');
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _salary,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Annual salary',
                          prefixText: '₹ ',
                        ),
                        validator: (value) {
                          final required = _required(value, 'Salary');
                          if (required != null) return required;
                          final salary = double.tryParse(value!.trim());
                          if (salary == null) {
                            return 'Salary must be a number.';
                          }
                          if (salary < 0) {
                            return 'Salary cannot be negative.';
                          }
                          return _serverError('salary');
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Status',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final option in const [
                            ('active', 'Active'),
                            ('on_leave', 'On leave'),
                            ('inactive', 'Inactive'),
                          ])
                            ChoiceChip(
                              label: Text(option.$2),
                              selected: _status == option.$1,
                              showCheckmark: false,
                              onSelected: (_) =>
                                  setState(() => _status = option.$1),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: formState.submitting ? null : _save,
                      icon: formState.submitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        formState.submitting
                            ? 'Saving...'
                            : _isEditing
                            ? 'Save changes'
                            : 'Create employee',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _errorBanner(
    BuildContext context, {
    required Failure? failure,
    required Map<String, String> fieldErrors,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final message = failure == null
        ? 'Please fix the highlighted fields.'
        : fieldErrors.isEmpty
        ? failure.message
        : 'Please fix the highlighted fields.';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: 20, color: scheme.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: scheme.onErrorContainer,
                  ),
                ),
                for (final entry in fieldErrors.entries)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${_labelFor(entry.key)}: ${entry.value}',
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ),
                if (_missingDepartment)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Department: Select a department.',
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _photoSection(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return _section(
      context,
      title: 'Profile photo',
      subtitle: 'Optional. JPG, PNG or WebP up to 2 MB.',
      children: [
        Center(
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: scheme.outlineVariant, width: 1.5),
            ),
            padding: const EdgeInsets.all(3),
            child: _pickedBytes != null
                ? CircleAvatar(
                    radius: 44,
                    backgroundImage: MemoryImage(_pickedBytes!),
                  )
                : widget.employee != null
                ? EmployeeAvatar(employee: widget.employee!, radius: 44)
                : CircleAvatar(
                    radius: 44,
                    backgroundColor: scheme.primary.withValues(alpha: 0.08),
                    child: Icon(
                      Icons.person_outline,
                      size: 38,
                      color: scheme.primary,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: _pickingImage
                  ? null
                  : () => _pickPhoto(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined, size: 18),
              label: const Text('Gallery'),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: _pickingImage
                  ? null
                  : () => _pickPhoto(ImageSource.camera),
              icon: const Icon(Icons.photo_camera_outlined, size: 18),
              label: const Text('Camera'),
            ),
            if (_pickedBytes != null) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => setState(() {
                  _pickedBytes = null;
                  _pickedName = null;
                }),
                child: const Text('Undo'),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _departmentField(
    BuildContext context,
    Map<String, String> fieldErrors,
  ) {
    return BlocBuilder<DepartmentBloc, DepartmentState>(
      builder: (context, departments) {
        final hasSelection = departments.byId(_departmentId) != null;

        return InputDecorator(
          decoration: InputDecoration(
            labelText: 'Department',
            errorText: _missingDepartment
                ? 'Select a department.'
                : fieldErrors['department_id'],
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              isExpanded: true,
              value: hasSelection ? _departmentId : null,
              hint: Text(
                departments.loading
                    ? 'Loading departments...'
                    : 'Select department',
              ),
              items: [
                for (final department in departments.departments)
                  DropdownMenuItem(
                    value: department.id,
                    child: Text(department.name),
                  ),
              ],
              onChanged: (value) => setState(() {
                _departmentId = value;
                _missingDepartment = false;
              }),
            ),
          ),
        );
      },
    );
  }

  Widget _section(
    BuildContext context, {
    required String title,
    String? subtitle,
    required List<Widget> children,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required.';
    }
    return null;
  }

  String _labelFor(String key) => switch (key) {
    'employee_code' => 'Employee code',
    'first_name' => 'First name',
    'last_name' => 'Last name',
    'email' => 'Email',
    'phone' => 'Phone',
    'department_id' => 'Department',
    'designation' => 'Designation',
    'joining_date' => 'Joining date',
    'status' => 'Status',
    'salary' => 'Salary',
    _ => key,
  };
}
