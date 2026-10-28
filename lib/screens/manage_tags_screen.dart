import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/tags_service.dart';

class ManageTagsScreen extends StatefulWidget {
  const ManageTagsScreen({super.key});

  @override
  State<ManageTagsScreen> createState() =>
      _ManageTagsScreenState();
}

class _ManageTagsScreenState
    extends State<ManageTagsScreen> {

  final tagService = TagService();

  Future<void> createTag() async {

    final controller =
    TextEditingController();

    final result =
    await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Create Tag',
          ),
          content: TextField(
            controller: controller,
            decoration:
            const InputDecoration(
              labelText: 'Tag Name',
            ),
          ),
          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Cancel',
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  controller.text.trim(),
                );
              },
              child: const Text(
                'Create',
              ),
            ),

          ],
        );
      },
    );

    if (result == null ||
        result.isEmpty) {
      return;
    }

    await tagService.createTag(
      result,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Manage Tags',
        ),
      ),
      floatingActionButton:
      FloatingActionButton(
        onPressed: createTag,
        child: const Icon(
          Icons.add,
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: tagService.getTags(),
        builder: (context, snapshot) {

          if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error.toString(),
              ),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text(
                'No tags found.',
              ),
            );
          }

          final docs =
              snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {

              final tag =
              docs[index].data()
              as Map<String, dynamic>;

              return ListTile(
                title: Text(
                  tag['name'],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    IconButton(
                      icon: const Icon(
                        Icons.edit,
                      ),
                      onPressed: () async {

                        final controller =
                        TextEditingController(
                          text: tag['name'],
                        );

                        final result =
                        await showDialog<String>(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: const Text(
                                'Edit Tag',
                              ),
                              content: TextField(
                                controller: controller,
                              ),
                              actions: [

                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(
                                      context,
                                    );
                                  },
                                  child: const Text(
                                    'Cancel',
                                  ),
                                ),

                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(
                                      context,
                                      controller.text.trim(),
                                    );
                                  },
                                  child: const Text(
                                    'Save',
                                  ),
                                ),

                              ],
                            );
                          },
                        );

                        if (result == null ||
                            result.isEmpty) {
                          return;
                        }

                        await tagService.updateTag(
                          docs[index].id,
                          result,
                        );
                      },
                    ),

                    IconButton(
                      icon: const Icon(
                        Icons.delete,
                      ),
                      onPressed: () async {

                        final usageCount =
                        await tagService.countCouponsUsingTag(
                          tag['name'],
                        );

                        if (!mounted) return;

                        if (usageCount > 0) {

                          await showDialog(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                title: const Text(
                                  'Tag In Use',
                                ),
                                content: Text(
                                  'This tag is currently used by '
                                      '$usageCount coupon(s) and '
                                      'cannot be deleted.',
                                ),
                                actions: [

                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: const Text(
                                      'OK',
                                    ),
                                  ),

                                ],
                              );
                            },
                          );

                          return;
                        }

                        final confirmed =
                        await showDialog<bool>(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: const Text(
                                'Delete Tag?',
                              ),
                              content: Text(
                                'Delete "${tag['name']}"?',
                              ),
                              actions: [

                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(
                                      context,
                                      false,
                                    );
                                  },
                                  child: const Text(
                                    'Cancel',
                                  ),
                                ),

                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(
                                      context,
                                      true,
                                    );
                                  },
                                  child: const Text(
                                    'Delete',
                                  ),
                                ),

                              ],
                            );
                          },
                        );

                        if (confirmed != true) {
                          return;
                        }

                        await tagService.deleteTag(
                          docs[index].id,
                        );
                      },
                    ),

                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}