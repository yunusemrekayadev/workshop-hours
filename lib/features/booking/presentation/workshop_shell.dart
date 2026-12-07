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
          title: Text(text.appTitle),
          actions: [
            IconButton(
              tooltip: text.refresh,
              icon: const Icon(Icons.refresh),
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
              icon: const Icon(Icons.logout),
              onPressed: state.sending || session.pending
                  ? null
                  : context.read<SessionCubit>().signOut,
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.loading || state.sending)
                LinearProgressIndicator(semanticsLabel: text.loading),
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
              if (demo)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                  child: Text(
                    text.demoSession,
                    style: Theme.of(context).textTheme.labelLarge,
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
              label: text.bookTab,
            ),
            NavigationDestination(
              icon: const Icon(Icons.event_available_outlined),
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
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.errorContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Semantics(
          liveRegion: true,
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(message, style: TextStyle(color: colors.onErrorContainer)),
              ?action,
            ],
          ),
        ),
      ),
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
    return Scaffold(
      appBar: AppBar(
        title: Text(text.appTitle),
        actions: [
          IconButton(
            tooltip: text.settings,
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 470),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  widget.demo ? text.demoIntro : text.signInIntro,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 22),
                Form(
                  key: _form,
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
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
                            ),
                            validator: (value) => value == null || value.isEmpty
                                ? text.passwordError
                                : null,
                          ),
                          const SizedBox(height: 14),
                        ],
                        if (session.pending) const LinearProgressIndicator(),
                        if (session.issue case final issue?)
                          _Status(message: bookingIssue(text, issue)),
                        FilledButton(
                          onPressed: session.pending ? null : _submit,
                          child: Text(
                            widget.demo ? text.openDemo : text.signIn,
                          ),
                        ),
                      ],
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
