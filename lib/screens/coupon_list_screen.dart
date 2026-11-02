import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/coupon_service.dart';
import '../services/couple_service.dart';
import '../services/tags_service.dart';

import 'edit_coupon_screen.dart';
import 'create_coupon_screen.dart';

import '../widgets/nics_input.dart';
import '../widgets/nics_chip.dart';
import '../widgets/nics_filter_chip.dart';

class CouponListScreen extends StatefulWidget {
  const CouponListScreen({
    super.key,
    this.showMyCoupons = true,
    this.showAppBar = true,
  });

  final bool showMyCoupons;
  final bool showAppBar;

  @override
  State<CouponListScreen> createState() =>
      _CouponListScreenState();
}

class _CouponListScreenState
    extends State<CouponListScreen> {

  final couponService = CouponService();
  final coupleService = CoupleService();
  final tagService = TagService();
  final currentUser = FirebaseAuth.instance.currentUser;

  String myName = '';
  String partnerName = '';
  String myUid = '';
  String partnerUid = '';
  bool showingMyCoupons = true;
// My Coupons Tabs
  bool myRequestedExpanded = true;
  bool myAvailableExpanded = false;
  bool myExpiredExpanded = false;
  bool myUsedExpanded = false;

// Partner Coupons Tabs
  bool partnerAvailableExpanded = true;
  bool partnerRequestedExpanded = false;
  bool partnerExpiredExpanded = false;
  bool partnerUsedExpanded = false;

  String searchQuery = '';
  String pendingSearchQuery = '';

  List<String> selectedFilterTags = [];

  String titleFilter = '';

  String descriptionFilter = '';

  int? expiryWithinDays;

  bool untaggedOnly = false;

  String sortBy = 'newest';

  final searchController =
  TextEditingController();

  @override
  void initState() {
    super.initState();

    showingMyCoupons =
        widget.showMyCoupons;

    loadNames();
  }

  Future<void> loadNames() async {
    try {
      final info =
      await coupleService.getCoupleUsers();

      setState(() {
        myName = info['myName'];
        partnerName = info['partnerName'];

        myUid = info['myUid'];
        partnerUid = info['partnerUid'];
      });
    } catch (_) {}
  }

  bool matchesSearch(Map<String, dynamic> coupon,) {
    if (searchQuery.isEmpty) {
      return true;
    }

    final title =
    (coupon['title'] ?? '')
        .toString()
        .toLowerCase();

    final description =
    (coupon['description'] ?? '')
        .toString()
        .toLowerCase();

    final tags =
    (coupon['tags'] ?? [])
        .join(' ')
        .toLowerCase();

    return title.contains(searchQuery) ||
        description.contains(searchQuery) ||
        tags.contains(searchQuery);
  }

  bool matchesFilters(Map<String, dynamic> coupon,) {
    final title =
    (coupon['title'] ?? '')
        .toString()
        .toLowerCase();

    final description =
    (coupon['description'] ?? '')
        .toString()
        .toLowerCase();

    final tags =
    List<String>.from(
      coupon['tags'] ?? [],
    );

    if (titleFilter.isNotEmpty &&
        !title.contains(
          titleFilter.toLowerCase(),
        )) {
      return false;
    }

    if (descriptionFilter.isNotEmpty &&
        !description.contains(
          descriptionFilter.toLowerCase(),
        )) {
      return false;
    }

    if (selectedFilterTags.isNotEmpty) {
      bool found = false;

      for (final tag in selectedFilterTags) {
        if (tags.contains(tag)) {
          found = true;
          break;
        }
      }

      if (!found) {
        return false;
      }
    }

    if (untaggedOnly &&
        tags.isNotEmpty) {
      return false;
    }

    if (expiryWithinDays != null) {
      final expiry =
      coupon['expiryDate'];

      if (expiry == null) {
        return false;
      }

      final expiryDate =
      expiry.toDate();

      final limit =
      DateTime.now().add(
        Duration(
          days: expiryWithinDays!,
        ),
      );

      if (expiryDate.isAfter(limit)) {
        return false;
      }
    }

    return true;
  }

  void sortCoupons(List<QueryDocumentSnapshot> coupons,) {
    coupons.sort((a, b) {
      final couponA =
      a.data() as Map<String, dynamic>;

      final couponB =
      b.data() as Map<String, dynamic>;

      switch (sortBy) {
        case 'oldest':
          final aTime =
          couponA['createdAt'];

          final bTime =
          couponB['createdAt'];

          if (aTime == null ||
              bTime == null) {
            return 0;
          }

          return aTime
              .compareTo(bTime);

        case 'az':
          return (couponA['title'] ?? '')
              .toString()
              .compareTo(
            (couponB['title'] ?? '')
                .toString(),
          );

        case 'za':
          return (couponB['title'] ?? '')
              .toString()
              .compareTo(
            (couponA['title'] ?? '')
                .toString(),
          );

        case 'expirySoonest':
          final aExpiry =
          couponA['expiryDate'];

          final bExpiry =
          couponB['expiryDate'];

          if (aExpiry == null &&
              bExpiry == null) {
            return 0;
          }

          if (aExpiry == null) {
            return 1;
          }

          if (bExpiry == null) {
            return -1;
          }

          return aExpiry
              .compareTo(
            bExpiry,
          );

        case 'expiryLatest':
          final aExpiry =
          couponA['expiryDate'];

          final bExpiry =
          couponB['expiryDate'];

          if (aExpiry == null &&
              bExpiry == null) {
            return 0;
          }

          if (aExpiry == null) {
            return 1;
          }

          if (bExpiry == null) {
            return -1;
          }

          return bExpiry
              .compareTo(
            aExpiry,
          );

        default:
          return 0;
      }
    });
  }

  Future<void> openFilterDialog() async {
    final expiryController =
    TextEditingController(
      text: expiryWithinDays?.toString() ??
          '',
    );

    final titleController =
    TextEditingController(
      text: titleFilter,
    );

    final descriptionController =
    TextEditingController(
      text: descriptionFilter,
    );

    await showDialog(
      context: context,
      builder: (context) {
        List<String> tempTags =
        List.from(selectedFilterTags);

        return StatefulBuilder(
          builder: (context,
              dialogSetState,) {
            return AlertDialog(
              title: const Text(
                'Filters',
              ),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize:
                  MainAxisSize.min,
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [

                    const Text(
                      'Title Contains',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    TextField(
                      controller: titleController,
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Description Contains',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    TextField(
                      controller: descriptionController,
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Tags',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    StreamBuilder<QuerySnapshot>(
                      stream: tagService.getTags(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const SizedBox();
                        }

                        final docs = snapshot.data!.docs;

                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: docs.map((doc) {
                            final tag =
                            doc['name'].toString();

                            return NicsFilterChip(
                              label: tag,
                              selected:
                              tempTags.contains(tag),
                              onSelected: (selected) {
                                dialogSetState(() {
                                  if (selected) {
                                    tempTags.add(tag);
                                  } else {
                                    tempTags.remove(tag);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        );
                      },
                    ),

                    const SizedBox(height: 16),

                    CheckboxListTile(
                      title: const Text(
                        'Untagged Coupons Only',
                      ),
                      value: untaggedOnly,
                      onChanged: (value) {
                        dialogSetState(() {
                          untaggedOnly =
                              value ?? false;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Expires Within X Days',
                      style: TextStyle(
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    TextField(
                      controller:
                      expiryController,
                      keyboardType:
                      TextInputType.number,
                      decoration:
                      const InputDecoration(
                        hintText:
                        'Example: 5',
                      ),
                    ),

                  ],
                ),
              ),

              actions: [

                TextButton(
                  onPressed: () {
                    setState(() {
                      selectedFilterTags = [];

                      titleFilter = '';

                      descriptionFilter = '';

                      expiryWithinDays = null;

                      untaggedOnly = false;

                      searchQuery = '';

                      pendingSearchQuery = '';

                      searchController.clear();
                    });

                    Navigator.pop(
                      context,
                    );
                  },
                  child: const Text(
                    'Clear All',
                  ),
                ),

                TextButton(
                  onPressed: () {
                    setState(() {
                      selectedFilterTags =
                          List.from(tempTags);

                      titleFilter =
                          titleController.text.trim();

                      descriptionFilter =
                          descriptionController.text.trim();

                      expiryWithinDays =
                          int.tryParse(
                            expiryController.text,
                          );
                    });

                    Navigator.pop(
                      context,
                    );
                  },
                  child: const Text(
                    'Apply',
                  ),
                ),

              ],
            );
          },
        );
      },
    );
  }

  Future<void> openSortDialog() async {
    String tempSort = sortBy;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context,
              dialogSetState,) {
            return AlertDialog(
              title: const Text(
                'Sort Coupons',
              ),

              content: Column(
                mainAxisSize:
                MainAxisSize.min,
                children: [

                  RadioListTile<String>(
                    title: const Text(
                      'Newest First',
                    ),
                    value: 'newest',
                    groupValue: tempSort,
                    onChanged: (value) {
                      dialogSetState(() {
                        tempSort = value!;
                      });
                    },
                  ),

                  RadioListTile<String>(
                    title: const Text(
                      'Oldest First',
                    ),
                    value: 'oldest',
                    groupValue: tempSort,
                    onChanged: (value) {
                      dialogSetState(() {
                        tempSort = value!;
                      });
                    },
                  ),

                  RadioListTile<String>(
                    title: const Text(
                      'A → Z',
                    ),
                    value: 'az',
                    groupValue: tempSort,
                    onChanged: (value) {
                      dialogSetState(() {
                        tempSort = value!;
                      });
                    },
                  ),

                  RadioListTile<String>(
                    title: const Text(
                      'Z → A',
                    ),
                    value: 'za',
                    groupValue: tempSort,
                    onChanged: (value) {
                      dialogSetState(() {
                        tempSort = value!;
                      });
                    },
                  ),

                  RadioListTile<String>(
                    title: const Text(
                      'Expiry Soonest',
                    ),
                    value: 'expirySoonest',
                    groupValue: tempSort,
                    onChanged: (value) {
                      dialogSetState(() {
                        tempSort = value!;
                      });
                    },
                  ),

                  RadioListTile<String>(
                    title: const Text(
                      'Expiry Latest',
                    ),
                    value: 'expiryLatest',
                    groupValue: tempSort,
                    onChanged: (value) {
                      dialogSetState(() {
                        tempSort = value!;
                      });
                    },
                  ),

                ],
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
                    setState(() {
                      sortBy = tempSort;
                    });

                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Apply',
                  ),
                ),

              ],
            );
          },
        );
      },
    );
  }

  Widget buildOwnerTabs() {

    return Padding(

      padding:
      const EdgeInsets.all(12),

      child:
      Container(

        decoration: BoxDecoration(

          color:
          Theme.of(context)
              .cardColor,

          borderRadius:
          BorderRadius.circular(
            20,
          ),

        ),

        child: Row(

          children: [

            Expanded(

              child:
              ElevatedButton(

                style:
                ElevatedButton.styleFrom(

                  elevation: 0,

                  backgroundColor:
                  showingMyCoupons

                      ? Theme.of(context)
                      .colorScheme
                      .primary

                      : Colors.white,

                  foregroundColor:

                  showingMyCoupons

                      ? Colors.white

                      : Colors.black,

                  shape:
                  RoundedRectangleBorder(

                    borderRadius:
                    BorderRadius.circular(
                      20,
                    ),

                  ),

                ),

                onPressed: () {

                  setState(() {

                    showingMyCoupons =
                    true;

                  });

                },

                child: Text(

                  myName.isEmpty
                      ? 'Me'
                      : myName,

                ),

              ),

            ),

            Expanded(

              child:
              ElevatedButton(

                style:
                ElevatedButton.styleFrom(

                  elevation: 0,

                  backgroundColor:
                  !showingMyCoupons

                      ? Theme.of(context)
                      .colorScheme
                      .primary

                      : Colors.white,

                  foregroundColor:

                  !showingMyCoupons

                      ? Colors.white

                      : Colors.black,

                  shape:
                  RoundedRectangleBorder(

                    borderRadius:
                    BorderRadius.circular(
                      20,
                    ),

                  ),

                ),

                onPressed: () {

                  setState(() {

                    showingMyCoupons =
                    false;

                  });

                },

                child: Text(

                  partnerName.isEmpty
                      ? 'Partner'
                      : partnerName,

                ),

              ),

            ),

          ],

        ),

      ),

    );

  }

  Widget buildSectionHeader(String title,) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        24,
        16,
        8,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget buildCouponCard(QueryDocumentSnapshot doc,) {
    final coupon =
    doc.data() as Map<String, dynamic>;

    final couponId = doc.id;

    final expiryDate =
    coupon['expiryDate'];

    final isExpired =
        expiryDate != null &&
            coupon['status'] == 'available' &&
            expiryDate.toDate().isBefore(
              DateTime.now(),
            );

    final isOwner =
        coupon['createdBy'] == myUid;

    Color cardColor =
        Colors.white;

    switch (
    coupon['status']
    ) {

      case 'requested':
        cardColor =
            Colors.orange.shade50;
        break;

      case 'used':
        cardColor =
            Colors.green.shade50;
        break;

    }

    return Card(

      color:
          cardColor,

      elevation: 4,

      shape:
      RoundedRectangleBorder(

        borderRadius:
        BorderRadius.circular(
          20,
        ),

      ),

      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      child: ListTile(
        title: Row(
          children: [

            if (isExpired)
              const Padding(
                padding: EdgeInsets.only(
                  right: 6,
                ),
                child: Text('⌛'),
              ),

            Expanded(
              child: Text(
                coupon['title'] ?? '',
              ),
            ),

          ],
        ),

        subtitle: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [

            Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [

                Text(
                  coupon['description'] ?? '',
                ),

                if ((coupon['tags'] ?? []).isNotEmpty)

                  Padding(
                    padding: const EdgeInsets.only(
                      top: 6,
                    ),
                    child: Wrap(
                      spacing: 6,
                      children: (coupon['tags'] as List)
                          .map(
                            (tag) =>
                            NicsChip(
                              label: tag.toString(),
                            ),
                      )
                          .toList(),
                    ),
                  ),

                if (coupon['expiryDate'] != null)
                  Text(
                    'Expires: ${coupon['expiryDate']
                        .toDate()
                        .day}/'
                        '${coupon['expiryDate']
                        .toDate()
                        .month}/'
                        '${coupon['expiryDate']
                        .toDate()
                        .year}',
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                    ),
                  ),

                if (coupon['status'] == 'used' &&
                    coupon['usedAt'] != null)
                  Text(
                    'Used on: '
                        '${coupon['usedAt']
                        .toDate()
                        .day}/'
                        '${coupon['usedAt']
                        .toDate()
                        .month}/'
                        '${coupon['usedAt']
                        .toDate()
                        .year}',
                    style: const TextStyle(
                      color: Colors.green,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),

            if (isOwner)
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [

                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              EditCouponScreen(
                                couponId: couponId,
                                title: coupon['title'],
                                description: coupon['description'],
                                expiryDate:
                                coupon['expiryDate']?.toDate(),
                                tags: coupon['tags'] ?? [],
                              ),
                        ),
                      );
                    },
                    child: const Text(
                      'Edit',
                    ),
                  ),

                  TextButton(
                    onPressed: () async {
                      await couponService
                          .deleteCoupon(
                        couponId,
                      );
                    },
                    child: const Text(
                      'Delete',
                    ),
                  ),

                  TextButton(
                    onPressed: () {

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CreateCouponScreen(
                                initialTitle:
                                coupon['title'],
                                initialDescription:
                                coupon['description'],
                                initialTags:
                                List<String>.from(
                                  coupon['tags'] ?? [],
                                ),
                              ),
                        ),
                      );

                    },
                    child: const Text(
                      'Duplicate',
                    ),
                  ),

                ],
              ),

          ],
        ),

        trailing: buildCouponAction(
          couponId,
          coupon,
        ),
      ),
    );
  }

  Widget buildCouponGroup(String title,
      List<QueryDocumentSnapshot> coupons,
      bool expanded,
      VoidCallback onToggle,) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [

        ListTile(
          leading: Icon(

            expanded
                ? Icons.expand_less
                : Icons.expand_more,

            color:Theme.of(context)
              .colorScheme
              .primary,
          ),

          title: Text(
            '$title (${coupons.length})',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          onTap: onToggle,
        ),

        if (expanded) ...[

          if (coupons.isEmpty)
            Padding(
              padding: const EdgeInsets.only(
                left: 16,
                bottom: 12,
              ),
              child: Text(
                'No coupons yet ❤️',
                style: TextStyle(
                  color: Colors.grey[600],
                ),
              ),
            ),

          ...coupons.map(
                (doc) => buildCouponCard(doc),
          ),

        ],

      ],
    );
  }

  Widget buildCouponAction(String couponId,
      Map<String, dynamic> coupon,) {
    final status =
        coupon['status'] ?? 'available';

    final createdBy =
    coupon['createdBy'];

    final requestedBy =
    coupon['requestedBy'];

    final myUid =
        currentUser?.uid;

    if (status == 'available') {
      if (createdBy == myUid) {
        return Text(

          'Owned By You',

          style: TextStyle(

            color:
            Theme.of(context)
                .colorScheme
                .primary,

            fontWeight:
            FontWeight.bold,

          ),

        );
      }

      return ElevatedButton(
        onPressed: () async {
          await couponService.requestCoupon(
            couponId,
          );
        },
        child: const Text(
          'Request',
        ),
      );
    }

    if (status == 'requested') {
      if (createdBy == myUid) {
        return Wrap(
          spacing: 8,
          children: [
            ElevatedButton(
              onPressed: () async {
                await couponService.approveCoupon(
                  couponId,
                );
              },
              child: const Text(
                'Approve',
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                await couponService.denyCoupon(
                  couponId,
                );
              },
              child: const Text(
                'Deny',
              ),
            ),
          ],
        );
      }

      if (requestedBy == myUid) {
        return const Text(
          'Pending Approval',
          style: TextStyle(
            color: Colors.orange,
            fontWeight: FontWeight.bold,
          ),
        );
      }

      return const Text(
        'Requested',
      );
    }

    return const Icon(
      Icons.check_circle,
      color: Colors.green,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
      widget.showAppBar
          ? AppBar(

        leading: IconButton(

          icon: const Icon(
            Icons.arrow_back,
          ),

          onPressed: () {

            Navigator.pushNamedAndRemoveUntil(
              context,
              '/home',
                  (route) => false,
            );

          },

        ),

        title: Text(

          partnerName.isEmpty
              ? '❤️ Coupons'
              : '$myName ❤️ $partnerName',

        ),

      )

          : null,

      body: StreamBuilder<QuerySnapshot>(
        stream: couponService.getCoupons(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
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
                'Link a partner to view shared coupons ❤️',
              ),
            );
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'No coupons yet ❤️',
              ),
            );
          }

          final myAvailable = docs.where((doc) {
            final coupon =
            doc.data() as Map<String, dynamic>;

            final expiryDate =
            coupon['expiryDate'];

            final isExpired =
                expiryDate != null &&
                    expiryDate.toDate().isBefore(
                      DateTime.now(),
                    );

            return coupon['createdBy'] == myUid &&
                coupon['status'] == 'available' &&
                !isExpired &&
                matchesSearch(coupon) &&
                matchesFilters(coupon);
          }).toList();

          final myExpired = docs.where((doc) {
            final coupon =
            doc.data() as Map<String, dynamic>;

            final expiryDate =
            coupon['expiryDate'];

            final isExpired =
                expiryDate != null &&
                    expiryDate.toDate().isBefore(
                      DateTime.now(),
                    );

            return coupon['createdBy'] == myUid &&
                coupon['status'] == 'available' &&
                isExpired &&
                matchesSearch(coupon) &&
                matchesFilters(coupon);
          }).toList();

          final myRequested = docs.where((doc) {
            final coupon =
            doc.data() as Map<String, dynamic>;

            return coupon['createdBy'] == myUid &&
                coupon['status'] == 'requested' &&
                matchesSearch(coupon) &&
                matchesFilters(coupon);
          }).toList();

          final myUsed = docs.where((doc) {
            final coupon =
            doc.data() as Map<String, dynamic>;

            return coupon['createdBy'] == myUid &&
                coupon['status'] == 'used' &&
                matchesSearch(coupon) &&
                matchesFilters(coupon);
          }).toList();

          final partnerAvailable = docs.where((doc) {
            final coupon =
            doc.data() as Map<String, dynamic>;

            final expiryDate =
            coupon['expiryDate'];

            final isExpired =
                expiryDate != null &&
                    expiryDate.toDate().isBefore(
                      DateTime.now(),
                    );

            return coupon['createdBy'] == partnerUid &&
                coupon['status'] == 'available' &&
                !isExpired &&
                matchesSearch(coupon) &&
                matchesFilters(coupon);
          }).toList();

          final partnerExpired = docs.where((doc) {
            final coupon =
            doc.data() as Map<String, dynamic>;

            final expiryDate =
            coupon['expiryDate'];

            final isExpired =
                expiryDate != null &&
                    expiryDate.toDate().isBefore(
                      DateTime.now(),
                    );

            return coupon['createdBy'] == partnerUid &&
                coupon['status'] == 'available' &&
                isExpired &&
                matchesSearch(coupon) &&
                matchesFilters(coupon);
          }).toList();

          final partnerRequested = docs.where((doc) {
            final coupon =
            doc.data() as Map<String, dynamic>;

            return coupon['createdBy'] == partnerUid &&
                coupon['status'] == 'requested' &&
                matchesSearch(coupon) &&
                matchesFilters(coupon);
          }).toList();

          final partnerUsed = docs.where((doc) {
            final coupon =
            doc.data() as Map<String, dynamic>;

            return coupon['createdBy'] == partnerUid &&
                coupon['status'] == 'used' &&
                matchesSearch(coupon) &&
                matchesFilters(coupon);
          }).toList();

          sortCoupons(myAvailable);
          sortCoupons(myRequested);
          sortCoupons(myUsed);
          sortCoupons(myExpired);

          sortCoupons(partnerAvailable);
          sortCoupons(partnerRequested);
          sortCoupons(partnerUsed);
          sortCoupons(partnerExpired);

          return ListView(
            children: [

              buildOwnerTabs(),

              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [

                    Expanded(
                      child: TextField(
                        controller: searchController,
                        decoration: nicsInput(
                          'Search coupons...',
                        ).copyWith(

                          prefixIcon: IconButton(

                            icon: Icon(
                              Icons.search,
                              color:
                              Theme.of(context)
                                  .colorScheme
                                  .primary,
                            ),

                            onPressed: () {

                              setState(() {

                                searchQuery =
                                    pendingSearchQuery;

                              });

                            },

                          ),

                        ),
                        onChanged: (value) {
                          pendingSearchQuery =
                              value.toLowerCase();
                        },
                        onSubmitted: (value) {
                          setState(() {
                            searchQuery =
                                value.toLowerCase();
                          });
                        },
                      ),
                    ),

                    const SizedBox(width: 8),

                    IconButton(
                      icon: Icon(
                        Icons.filter_list,
                        color:
                        Theme.of(context)
                            .colorScheme
                            .primary,
                      ),
                      onPressed: openFilterDialog,
                    ),

                    IconButton(
                      icon: Icon(
                        Icons.sort,
                        color:
                        Theme.of(context)
                            .colorScheme
                            .primary,
                      ),
                      onPressed: openSortDialog,
                    ),

                  ],
                ),
              ),

              if (showingMyCoupons) ...[

                buildSectionHeader(
                  "$myName's Coupons",
                ),

                buildCouponGroup(
                  'Requested',
                  myRequested,
                  myRequestedExpanded,
                      () {
                    setState(() {
                      myRequestedExpanded =
                      !myRequestedExpanded;
                    });
                  },
                ),

                buildCouponGroup(
                  'Available',
                  myAvailable,
                  myAvailableExpanded,
                      () {
                    setState(() {
                      myAvailableExpanded =
                      !myAvailableExpanded;
                    });
                  },
                ),

                buildCouponGroup(
                  'Expired',
                  myExpired,
                  myExpiredExpanded,
                      () {
                    setState(() {
                      myExpiredExpanded =
                      !myExpiredExpanded;
                    });
                  },
                ),

                buildCouponGroup(
                  'Used',
                  myUsed,
                  myUsedExpanded,
                      () {
                    setState(() {
                      myUsedExpanded =
                      !myUsedExpanded;
                    });
                  },
                ),

              ] else
                ...[

                  buildSectionHeader(
                    "$partnerName's Coupons",
                  ),

                  buildCouponGroup(
                    'Available',
                    partnerAvailable,
                    partnerAvailableExpanded,
                        () {
                      setState(() {
                        partnerAvailableExpanded =
                        !partnerAvailableExpanded;
                      });
                    },
                  ),

                  buildCouponGroup(
                    'Requested',
                    partnerRequested,
                    partnerRequestedExpanded,
                        () {
                      setState(() {
                        partnerRequestedExpanded =
                        !partnerRequestedExpanded;
                      });
                    },
                  ),

                  buildCouponGroup(
                    'Expired',
                    partnerExpired,
                    partnerExpiredExpanded,
                        () {
                      setState(() {
                        partnerExpiredExpanded =
                        !partnerExpiredExpanded;
                      });
                    },
                  ),

                  buildCouponGroup(
                    'Used',
                    partnerUsed,
                    partnerUsedExpanded,
                        () {
                      setState(() {
                        partnerUsedExpanded =
                        !partnerUsedExpanded;
                      });
                    },
                  ),

                ],

            ],
          );
        },
      ),
    );
  }
}