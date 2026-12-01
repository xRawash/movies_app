import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/sources/colors_manager.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/torrent_player/domain/entities/subtitle_entity.dart';
import 'package:movies_app/features/torrent_player/presentation/cubit/subtitle_cubit.dart';

class SubtitlePickerSheet extends StatefulWidget {
  const SubtitlePickerSheet({
    super.key,
    required this.movie,
    required this.onSubtitleSelected,
  });

  final MovieEntity movie;
  final Future<void> Function(String? path, SubtitleEntity? subtitle)
      onSubtitleSelected;

  @override
  State<SubtitlePickerSheet> createState() => _SubtitlePickerSheetState();
}

class _SubtitlePickerSheetState extends State<SubtitlePickerSheet> {
  String _language = 'EN';

  @override
  void initState() {
    super.initState();
    _search();
  }

  void _search() {
    context.read<SubtitleCubit>().searchSubtitles(
          title: widget.movie.title,
          year: widget.movie.year,
          imdbId: widget.movie.imdbCode,
          language: _language,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SubtitleCubit, SubtitleState>(
      listenWhen: (previous, current) =>
          previous.selectionId != current.selectionId,
      listener: (context, state) async {
        await widget.onSubtitleSelected(
          state.selectedSubtitlePath,
          state.selectedSubtitle,
        );
        if (context.mounted) {
          Navigator.pop(context);
        }
      },
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.65,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Subtitles',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _language,
                  style: Theme.of(context)
                      .textTheme
                      .displaySmall!
                      .copyWith(color: ColorsManager.grey),
                  decoration: const InputDecoration(
                    labelText: 'Language',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'EN', child: Text('English')),
                    DropdownMenuItem(value: 'AR', child: Text('Arabic')),
                    DropdownMenuItem(value: 'FR', child: Text('French')),
                    DropdownMenuItem(value: 'ES', child: Text('Spanish')),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _language = value);
                    _search();
                  },
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: BlocBuilder<SubtitleCubit, SubtitleState>(
                    builder: (context, state) {
                      if (state.isLoading) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      if (state.status == SubtitleStatus.error &&
                          state.errorMessage != null) {
                        return Center(
                          child: Text(
                            state.errorMessage!,
                            textAlign: TextAlign.center,
                          ),
                        );
                      }

                      if (state.subtitles.isEmpty) {
                        return const Center(
                          child: Text('No subtitles found.'),
                        );
                      }

                      return ListView.separated(
                        itemCount: state.subtitles.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final subtitle = state.subtitles[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              subtitle.displayLabel,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.displaySmall,
                            ),
                            subtitle: Text(
                              '${subtitle.language}'
                              '${subtitle.hearingImpaired ? ' • Hearing impaired' : ''}'
                              ' • ${subtitle.format.toUpperCase()}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall!
                                  .copyWith(color: ColorsManager.grey),
                            ),
                            trailing: state.isDownloadingSubtitle(subtitle)
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : IconButton(
                                    icon: const Icon(Icons.download),
                                    onPressed: state.hasActiveDownload
                                        ? null
                                        : () => context
                                            .read<SubtitleCubit>()
                                            .downloadSubtitle(subtitle),
                                  ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () =>
                        context.read<SubtitleCubit>().turnOffSubtitles(),
                    child: Text(
                      'Turn subtitles off',
                      style: Theme.of(context).textTheme.labelMedium,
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
