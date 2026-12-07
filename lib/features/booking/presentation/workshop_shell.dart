import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/booking.dart';
import '../domain/booking_repository.dart';
import 'booking_cubit.dart';
import 'booking_labels.dart';
import 'session_cubit.dart';
import 'workshop_widgets.dart';

class WorkshopShell extends StatelessWidget {
  const WorkshopShell({
    required this.services,
    required this.showReservations,
    required this.child,
    super.key,
  });

  final GetIt services;
  final bool showReservations;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final session = context.select((SessionCubit cubit) => cubit.state);
    if (session.member == null) {
      return _SignIn(demo: services<BookingRepository>().isDemo);
    }
    return BlocProvider(
      key: ValueKey(session.member),
      create: (_) => BookingCubit(
        services<BookingRepository>(),
        services<WorkshopCalendar>(),
      )..start(),
      child: _Workspace(
        demo: services<BookingRepository>().isDemo,
        showReservations: showReservations,
        child: child,
      ),
    );
  }
}

class _Workspace extends StatelessWidget {
  const _Workspace({
    required this.demo,
    required this.showReservations,
    required this.child,
  });
  final bool demo;
  final bool showReservations;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final session = context.watch<SessionCubit>().state;
    final booking = context.watch<BookingCubit>();
    final state = booking.state;
    return BlocListener<BookingCubit, BookingState>(
      listenWhen: (previous, next) =>
          (next.notice != null && previous.notice != next.notice) ||
          (next.issue != null && previous.issue != next.issue),
      listener: (context, state) {
        final message = switch (state.notice) {
          BookingNotice.reserved => text.bookingSuccess,
          BookingNotice.cancelled => text.cancellationSuccess,
          null => bookingIssue(text, state.issue!),
        };
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 16,
          title: _BrandTitle(title: text.appTitle, demo: demo),
          actions: [
            IconButton(
              tooltip: text.refresh,
              icon: const Icon(Icons.refresh_rounded),
              onPressed: state.loading || state.sending
                  ? null
                  : state.catalogue.isEmpty
                  ? booking.start
                  : booking.refresh,
            ),
            IconButton(
              tooltip: text.settings,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.push('/settings'),
            ),
            IconButton(
              tooltip: text.signOut,
              icon: const Icon(Icons.logout_rounded),
              onPressed: state.sending || session.pending
                  ? null
                  : context.read<SessionCubit>().signOut,
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 3,
                child: state.loading || state.sending
                    ? LinearProgressIndicator(semanticsLabel: text.loading)
                    : null,
              ),
              if (session.issue case final issue?)
                _Status(message: bookingIssue(text, issue)),
              if (state.issue case final issue?)
                if (!state.ready && !state.loading)
                  _Status(
                    message: state.catalogue.isEmpty
                        ? bookingIssue(text, issue)
                        : text.stale,
                    action: TextButton(
                      onPressed: state.catalogue.isEmpty
                          ? booking.start
                          : booking.refresh,
                      child: Text(text.retry),
                    ),
                  ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: child,
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: showReservations ? 1 : 0,
          onDestinationSelected: (index) =>
              context.go(index == 0 ? '/' : '/bookings'),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.calendar_month_outlined),
              selectedIcon: const Icon(Icons.calendar_month_rounded),
              label: text.bookTab,
            ),
            NavigationDestination(
              icon: const Icon(Icons.event_available_outlined),
              selectedIcon: const Icon(Icons.event_available_rounded),
              label: text.bookingsTab,
            ),
          ],
        ),
      ),
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.message, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 728),
        child: Notice(message: message, action: action),
      ),
    ),
  );
}

class _BrandTitle extends StatelessWidget {
  const _BrandTitle({required this.title, required this.demo});

  final String title;
  final bool demo;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        const WorkshopLogo(size: 34),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, overflow: TextOverflow.ellipsis),
              if (demo)
                Text(
                  text.demoSession,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SignIn extends StatefulWidget {
  const _SignIn({required this.demo});
  final bool demo;

  @override
  State<_SignIn> createState() => _SignInState();
}

class _SignInState extends State<_SignIn> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    context.read<SessionCubit>().signIn(_email.text.trim(), _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final session = context.watch<SessionCubit>().state;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: text.settings,
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 470),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              children: [
                const Center(child: WorkshopLogo(size: 76)),
                const SizedBox(height: 18),
                Text(
                  text.appTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  text.tagline,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 26),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _form,
                      child: AutofillGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              widget.demo ? text.demoIntro : text.signInIntro,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 18),
                            if (!widget.demo) ...[
                              TextFormField(
                                key: const Key('member-email'),
                                controller: _email,
                                enabled: !session.pending,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.username],
                                maxLength: 254,
                                decoration: InputDecoration(
                                  labelText: text.email,
                                  prefixIcon: const Icon(
                                    Icons.alternate_email_rounded,
                                  ),
                                  counterText: '',
                                ),
                                validator: (value) =>
                                    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                        .hasMatch(value?.trim() ?? '')
                                    ? null
                                    : text.emailError,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                key: const Key('member-password'),
                                controller: _password,
                                enabled: !session.pending,
                                obscureText: true,
                                autocorrect: false,
                                enableSuggestions: false,
                                autofillHints: const [AutofillHints.password],
                                onFieldSubmitted: (_) => _submit(),
                                decoration: InputDecoration(
                                  labelText: text.password,
                                  prefixIcon: const Icon(
                                    Icons.lock_outline_rounded,
                                  ),
                                ),
                                validator: (value) =>
                                    value == null || value.isEmpty
                                    ? text.passwordError
                                    : null,
                              ),
                              const SizedBox(height: 16),
                            ],
                            if (session.pending) ...[
                              const LinearProgressIndicator(),
                              const SizedBox(height: 12),
                            ],
                            if (session.issue case final issue?) ...[
                              Notice(message: bookingIssue(text, issue)),
                              const SizedBox(height: 12),
                            ],
                            FilledButton.icon(
                              onPressed: session.pending ? null : _submit,
                              icon: Icon(
                                widget.demo
                                    ? Icons.play_arrow_rounded
                                    : Icons.login_rounded,
                              ),
                              label: Text(
                                widget.demo ? text.openDemo : text.signIn,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
