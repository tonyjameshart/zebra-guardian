import 'package:flutter/material.dart';

import '../../core/database/log_repository.dart';
import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'appointment.dart';
import 'care_team.dart';

/// Human date+time for an appointment, in the app language:
/// "Friday, December 12 · 7:15 AM" / "viernes, 12 de diciembre ·
/// 7:15". Spanish uses 24-hour time.
String formatAppointmentWhen(
  AppStrings s,
  DateTime when, {
  required bool spanish,
}) {
  final weekday = s.weekdays[when.weekday - 1];
  final month = s.months[when.month - 1];
  final date = spanish
      ? '$weekday, ${when.day} de $month'
      : '$weekday, $month ${when.day}';
  final minute = when.minute.toString().padLeft(2, '0');
  if (spanish) return '$date · ${when.hour}:$minute';
  final hour12 = when.hour % 12 == 0 ? 12 : when.hour % 12;
  final suffix = when.hour < 12 ? 'AM' : 'PM';
  return '$date · $hour12:$minute $suffix';
}

/// Appointments section for the Care tab (owner request,
/// 2026-12-09): upcoming first, add/edit/delete by hand.
class AppointmentsSection extends StatelessWidget {
  const AppointmentsSection({super.key, required this.repository});

  final LogRepository repository;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.strings;
    final spanish = Localizations.localeOf(context).languageCode == 'es';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                s.appointmentsTitle,
                style: theme.textTheme.headlineSmall,
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: () => showAppointmentDialog(context, repository),
              icon: const Icon(Icons.add),
              label: Text(s.addAppointmentAction),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        StreamBuilder<List<Appointment>>(
          stream: repository.watchAppointments(),
          builder: (context, snapshot) {
            final all = snapshot.data ?? const <Appointment>[];
            final now = DateTime.now();
            final upcoming = [
              for (final a in all)
                if (a.isUpcoming(now)) a,
            ];
            if (upcoming.isEmpty) return Text(s.appointmentsEmpty);
            return Column(
              children: [
                for (final a in upcoming)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.event_outlined),
                      title: Text(
                        [
                          if (a.title.isNotEmpty) a.title,
                          if (a.providerName.isNotEmpty) a.providerName,
                        ].join(' · '),
                      ),
                      subtitle: Text(
                        [
                          formatAppointmentWhen(
                            s,
                            a.startsAt,
                            spanish: spanish,
                          ),
                          if (a.location.isNotEmpty) a.location,
                          if (a.notes.isNotEmpty) a.notes,
                        ].join('\n'),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            tooltip: s.editTooltip,
                            onPressed: () => showAppointmentDialog(
                              context,
                              repository,
                              existing: a,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            tooltip: s.deleteTooltip,
                            onPressed: () => repository.deleteAppointment(a.id),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Add/edit appointment dialog. Date and time pickers; provider
/// name is free text with care-team names offered as chips.
Future<void> showAppointmentDialog(
  BuildContext context,
  LogRepository repository, {
  Appointment? existing,
}) async {
  final s = context.strings;
  final spanish = Localizations.localeOf(context).languageCode == 'es';
  final title = TextEditingController(text: existing?.title ?? '');
  final provider = TextEditingController(text: existing?.providerName ?? '');
  final location = TextEditingController(text: existing?.location ?? '');
  final notes = TextEditingController(text: existing?.notes ?? '');
  var when =
      existing?.startsAt ??
      DateTime.now()
          .add(const Duration(days: 1))
          .copyWith(hour: 9, minute: 0, second: 0);
  final members = await repository.careTeamMembers();
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setState) => AlertDialog(
        title: Text(s.addAppointmentAction),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: title,
                decoration: InputDecoration(hintText: s.appointmentTitleHint),
              ),
              TextField(
                controller: provider,
                decoration: InputDecoration(
                  hintText: s.appointmentProviderHint,
                ),
              ),
              if (members.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      for (final m in members)
                        ActionChip(
                          label: Text(m.name),
                          onPressed: () =>
                              setState(() => provider.text = m.name),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              Text(s.appointmentWhenLabel),
              OutlinedButton.icon(
                icon: const Icon(Icons.event_outlined),
                label: Text(formatAppointmentWhen(s, when, spanish: spanish)),
                onPressed: () async {
                  final date = await showDatePicker(
                    context: dialogContext,
                    initialDate: when,
                    firstDate: DateTime.now().subtract(
                      const Duration(days: 365),
                    ),
                    lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
                  );
                  if (date == null || !dialogContext.mounted) return;
                  final time = await showTimePicker(
                    context: dialogContext,
                    initialTime: TimeOfDay.fromDateTime(when),
                  );
                  if (time == null) return;
                  setState(
                    () => when = DateTime(
                      date.year,
                      date.month,
                      date.day,
                      time.hour,
                      time.minute,
                    ),
                  );
                },
              ),
              TextField(
                controller: location,
                decoration: InputDecoration(
                  hintText: s.appointmentLocationHint,
                ),
              ),
              TextField(
                controller: notes,
                decoration: InputDecoration(hintText: s.appointmentNotesHint),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(s.cancelAction),
          ),
          FilledButton(
            onPressed: () async {
              if (existing == null) {
                await repository.addAppointment(
                  title: title.text.trim(),
                  providerName: provider.text.trim(),
                  startsAt: when,
                  location: location.text.trim(),
                  notes: notes.text.trim(),
                );
              } else {
                await repository.updateAppointment(
                  Appointment(
                    id: existing.id,
                    title: title.text.trim(),
                    providerName: provider.text.trim(),
                    startsAt: when,
                    location: location.text.trim(),
                    notes: notes.text.trim(),
                    createdAt: existing.createdAt,
                  ),
                );
              }
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: Text(s.saveAction),
          ),
        ],
      ),
    ),
  );
}

/// Add/edit care-provider dialog (manual entry beside the MyChart
/// import; owner request, 2026-12-09).
Future<void> showProviderDialog(
  BuildContext context,
  LogRepository repository, {
  CareTeamMember? existing,
}) async {
  final s = context.strings;
  final name = TextEditingController(text: existing?.name ?? '');
  final role = TextEditingController(text: existing?.role ?? '');
  final contact = TextEditingController(text: existing?.contact ?? '');
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(s.addProviderAction),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: name,
            autofocus: existing == null,
            decoration: InputDecoration(hintText: s.providerNameHint),
          ),
          TextField(
            controller: role,
            decoration: InputDecoration(hintText: s.providerRoleHint),
          ),
          TextField(
            controller: contact,
            decoration: InputDecoration(hintText: s.providerContactHint),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(s.cancelAction),
        ),
        FilledButton(
          onPressed: () async {
            if (name.text.trim().isEmpty) return;
            if (existing == null) {
              await repository.addCareTeamMember(
                name: name.text.trim(),
                role: role.text.trim(),
                contact: contact.text.trim(),
              );
            } else {
              await repository.updateCareTeamMember(
                CareTeamMember(
                  id: existing.id,
                  name: name.text.trim(),
                  role: role.text.trim(),
                  contact: contact.text.trim(),
                  createdAt: existing.createdAt,
                ),
              );
            }
            if (dialogContext.mounted) Navigator.pop(dialogContext);
          },
          child: Text(s.saveAction),
        ),
      ],
    ),
  );
}
