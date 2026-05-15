// Group roll numbers: 22K-4265, 22K-4539, 21K-3966, 20K-1069
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/bloc/auth_bloc.dart';
import '../bloc/topics_bloc.dart';

class CreateTopicPage extends StatefulWidget {
  const CreateTopicPage({super.key});

  @override
  State<CreateTopicPage> createState() => _CreateTopicPageState();
}

class _CreateTopicPageState extends State<CreateTopicPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  DateTime? _lastSeenCreatedAt;

  @override
  void initState() {
    super.initState();
    _lastSeenCreatedAt = context.read<TopicsBloc>().state.lastCreatedAt;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final author = context.read<AuthBloc>().state.user;
    context.read<TopicsBloc>().add(
          TopicCreateRequested(
            title: _titleCtrl.text,
            body: _bodyCtrl.text,
            author: author,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TopicsBloc, TopicsState>(
      listenWhen: (a, b) => a.lastCreatedAt != b.lastCreatedAt,
      listener: (context, state) {
        if (state.lastCreatedAt != null &&
            state.lastCreatedAt != _lastSeenCreatedAt) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Start a new topic')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _titleCtrl,
                    textInputAction: TextInputAction.next,
                    maxLength: 120,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      hintText: 'What do you want to discuss?',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Title is required';
                      }
                      if (v.trim().length < 3) return 'Title is too short';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _bodyCtrl,
                    minLines: 6,
                    maxLines: 12,
                    maxLength: 4000,
                    decoration: const InputDecoration(
                      labelText: 'Body',
                      alignLabelWithHint: true,
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Body is required';
                      }
                      if (v.trim().length < 5) return 'Tell us a bit more';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  BlocBuilder<TopicsBloc, TopicsState>(
                    buildWhen: (a, b) => a.posting != b.posting,
                    builder: (context, state) {
                      return FilledButton.icon(
                        onPressed: state.posting ? null : _submit,
                        icon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: state.posting
                              ? const SizedBox(
                                  key: ValueKey('spin'),
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.send, key: ValueKey('icon')),
                        ),
                        label: Text(state.posting ? 'Posting…' : 'Post topic'),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
