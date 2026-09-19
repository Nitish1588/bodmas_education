
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../notification/model/notification_model.dart';
import '../notification/notification_service.dart';
import '../widgets/rotating_waves.dart';

class QuickNotificationSection extends StatefulWidget {
final VoidCallback? onViewAll;

const QuickNotificationSection({super.key, this.onViewAll});

@override
State<QuickNotificationSection> createState() =>
_QuickNotificationSectionState();
}

class _QuickNotificationSectionState extends State<QuickNotificationSection> {
final ScrollController _scrollController = ScrollController();

List<NotificationModel> notifications = [];

Timer? autoScrollTimer;

bool isUserScrolling = false;
bool isLoading = true;
bool hasError = false;
String errorMessage = "";

@override
void initState() {
super.initState();

fetchNotifications();

_scrollController.addListener(() {
if (_scrollController.position.isScrollingNotifier.value) {
pauseAutoScroll();
}
});
}

// ============================================================
// CHECK WHETHER NOTIFICATION WAS PUBLISHED TODAY
// ============================================================

bool isTodayNotification(DateTime? createdAt) {
if (createdAt == null) {
return false;
}

final date = createdAt.toLocal();
final now = DateTime.now();

return date.year == now.year &&
date.month == now.month &&
date.day == now.day;
}

// ============================================================
// GET FILE NAME
// ============================================================

String getFileName(String fileName) {
final cleanFile = fileName.split('?').first.split('#').first.trim();

final lastSlashIndex = cleanFile.lastIndexOf('/');

if (lastSlashIndex >= 0) {
return cleanFile.substring(lastSlashIndex + 1);
}

return cleanFile;
}

// ============================================================
// FILE DOWNLOAD + OPEN
// ============================================================

Future<void> downloadAndOpenFile(String fileName) async {
try {
final cleanFileName = getFileName(fileName);

if (cleanFileName.isEmpty) {
debugPrint("Notification file name is empty");
return;
}

final dir = await getTemporaryDirectory();

final filePath = "${dir.path}/$cleanFileName";

final fileUrl =
"https://bodmaseducation.com/storage/notices/$cleanFileName";

debugPrint("Notification File URL: $fileUrl");
debugPrint("Notification File Path: $filePath");

await Dio().download(
fileUrl,
filePath,
);

final result = await OpenFile.open(filePath);

debugPrint(
"Notification File Open Result: "
"${result.type} - ${result.message}",
);
} catch (e) {
debugPrint("Notification file error: $e");
}
}

// ============================================================
// OPEN EXTERNAL URL
// ============================================================

Future<void> openExternalUrl(String url) async {
try {
final cleanUrl = url.trim();

if (cleanUrl.isEmpty) {
debugPrint("Notification external URL is empty");
return;
}

final Uri? uri = Uri.tryParse(cleanUrl);

if (uri == null) {
debugPrint("Invalid notification external URL: $cleanUrl");
return;
}

if (!uri.hasScheme) {
debugPrint("Notification URL has no scheme: $cleanUrl");
return;
}

debugPrint("Notification External URL: $cleanUrl");

final bool launched = await launchUrl(
uri,
mode: LaunchMode.externalApplication,
);

if (!launched) {
debugPrint("Could not open notification external URL");
}
} catch (e) {
debugPrint("Notification external URL error: $e");
}
}

// ============================================================
// OPEN NOTIFICATION
// ============================================================

Future<void> openNotification(NotificationModel item) async {
// ----------------------------------------------------------
// FIRST PRIORITY: FILE
// ----------------------------------------------------------

if (item.file != null && item.file!.trim().isNotEmpty) {
await downloadAndOpenFile(item.file!);
return;
}

// ----------------------------------------------------------
// SECOND PRIORITY: EXTERNAL URL
// ----------------------------------------------------------

if (item.sourceUrl != null && item.sourceUrl!.trim().isNotEmpty) {
await openExternalUrl(item.sourceUrl!);
return;
}

// ----------------------------------------------------------
// NOTHING AVAILABLE
// ----------------------------------------------------------

debugPrint("Notification has no file or external URL");
}

// ============================================================
// GET VIEW ICON
// ============================================================

IconData getFileIcon(NotificationModel item) {
if (item.file != null && item.file!.trim().isNotEmpty) {
final extension = item.fileExtension;

switch (extension) {
case 'pdf':
return Icons.picture_as_pdf_rounded;

case 'jpg':
case 'jpeg':
case 'png':
case 'webp':
case 'gif':
return Icons.image_rounded;

case 'doc':
case 'docx':
return Icons.description_rounded;

case 'xls':
case 'xlsx':
return Icons.table_chart_rounded;

case 'ppt':
case 'pptx':
return Icons.slideshow_rounded;

case 'txt':
return Icons.text_snippet_rounded;

case 'zip':
case 'rar':
case '7z':
return Icons.folder_zip_rounded;

default:
return Icons.insert_drive_file_rounded;
}
}

if (item.sourceUrl != null && item.sourceUrl!.trim().isNotEmpty) {
return Icons.open_in_new_rounded;
}

return Icons.insert_drive_file_rounded;
}

// ============================================================
// FETCH NOTIFICATIONS
// ============================================================

Future<void> fetchNotifications() async {
try {
if (mounted) {
setState(() {
isLoading = true;
hasError = false;
errorMessage = "";
});
}

// NEW API RESPONSE
final result = await NotificationService.fetchNotifications(page: 1);

if (!mounted) return;

setState(() {
notifications = result.notifications;
isLoading = false;
hasError = false;
});

if (notifications.isNotEmpty) {
startAutoScroll();
}
} catch (e) {
debugPrint("Notification Error: $e");

if (mounted) {
setState(() {
isLoading = false;
hasError = true;
errorMessage = "No internet connection or server error";
});
}
}
}

// ============================================================
// AUTO SCROLL
// ============================================================

void startAutoScroll() {
autoScrollTimer?.cancel();

autoScrollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
if (!_scrollController.hasClients) {
return;
}

if (isUserScrolling) {
return;
}

final double current = _scrollController.offset;

final double max = _scrollController.position.maxScrollExtent;

double next = current + 70;

if (max <= 0) {
return;
}

if (next >= max) {
next = 0;
}

_scrollController.animateTo(
next,
duration: const Duration(milliseconds: 700),
curve: Curves.easeInOut,
);
});
}

// ============================================================
// USER SCROLL HANDLE
// ============================================================

void pauseAutoScroll() {
isUserScrolling = true;

Future.delayed(const Duration(seconds: 3), () {
if (mounted) {
isUserScrolling = false;
}
});
}

@override
void dispose() {
autoScrollTimer?.cancel();
_scrollController.dispose();

super.dispose();
}

// ============================================================
// TODAY TIMELINE DOT
// ============================================================

Widget buildTimelineDot(bool isToday) {
if (isToday) {
return Container(
width: 22,
height: 22,
decoration: BoxDecoration(
shape: BoxShape.circle,
color: const Color(0xFF2D8C7C).withValues(alpha: .12),
boxShadow: [
BoxShadow(
color: const Color(0xFF2D8C7C).withValues(alpha: .35),
blurRadius: 10,
spreadRadius: 2,
),
],
),
child: Center(
child: Container(
width: 12,
height: 12,
decoration: const BoxDecoration(
shape: BoxShape.circle,
gradient: LinearGradient(
begin: Alignment.topLeft,
end: Alignment.bottomRight,
colors: [
Color(0xFF63C5B5),
Color(0xFF2D8C7C),
],
),
),
),
),
);
}

return Container(
width: 12,
height: 12,
decoration: const BoxDecoration(
shape: BoxShape.circle,
color: Color(0xFF2D8C7C),
),
);
}

// ============================================================
// NEW BADGE
// ============================================================

Widget buildNewBadge() {
return Container(
margin: const EdgeInsets.only(top: 5),
padding: const EdgeInsets.symmetric(
horizontal: 5,
vertical: 2,
),
decoration: BoxDecoration(
color: const Color(0xFF2D8C7C),
borderRadius: BorderRadius.circular(8),
boxShadow: [
BoxShadow(
color: const Color(0xFF2D8C7C).withValues(alpha: .25),
blurRadius: 5,
),
],
),
child: const Text(
"NEW",
style: TextStyle(
color: Colors.white,
fontSize: 6,
fontWeight: FontWeight.w700,
letterSpacing: .4,
),
),
);
}

// ============================================================
// NOTIFICATION CARD
// ============================================================

Widget buildNotificationCard(
NotificationModel item,
bool isToday,
) {
final bool hasFile =
item.file != null && item.file!.trim().isNotEmpty;

final bool hasSourceUrl =
item.sourceUrl != null &&
item.sourceUrl!.trim().isNotEmpty;

final bool canOpen = hasFile || hasSourceUrl;

return Container(
padding: const EdgeInsets.symmetric(
horizontal: 15,
vertical: 13,
),
decoration: BoxDecoration(
borderRadius: BorderRadius.circular(15),

// TODAY = slightly stronger highlight
gradient: isToday
? const LinearGradient(
begin: Alignment.topLeft,
end: Alignment.bottomRight,
colors: [
Color(0xFFF0FBF8),
Color(0xFFE1F5F0),
Color(0xFFD8F3EC),
],
)
    : const LinearGradient(
begin: Alignment.topLeft,
end: Alignment.bottomRight,
colors: [
Colors.white,
Color(0xFFF7FCFB),
Color(0xFFEAF8F5),
],
),

border: Border.all(
color: isToday
? const Color(0xFF9DDACD)
    : const Color(0xFFD7EEE8),
width: isToday ? 1.2 : 1,
),

boxShadow: [
BoxShadow(
color: const Color(0xFF2D8C7C).withValues(
alpha: isToday ? .14 : .08,
),
blurRadius: isToday ? 14 : 10,
offset: const Offset(0, 4),
),
],
),
child: Row(
children: [
Expanded(
child: Text(
item.title,
maxLines: 2,
overflow: TextOverflow.ellipsis,
style: const TextStyle(
fontSize: 14,
fontWeight: FontWeight.w700,
height: 1.4,
color: Color(0xFF1E293B),
),
),
),

const SizedBox(width: 10),

if (canOpen)
InkWell(
onTap: () {
openNotification(item);
},
borderRadius: BorderRadius.circular(25),
child: Container(
padding: const EdgeInsets.symmetric(
horizontal: 12,
vertical: 6,
),
decoration: BoxDecoration(
gradient: const LinearGradient(
colors: [
Color(0xFF63C5B5),
Color(0xFF2D8C7C),
],
),
borderRadius: BorderRadius.circular(25),
),
child: Row(
mainAxisSize: MainAxisSize.min,
children: [
Icon(
getFileIcon(item),
color: Colors.white,
size: 15,
),
const SizedBox(width: 5),
const Text(
"View",
style: TextStyle(
color: Colors.white,
fontSize: 11,
fontWeight: FontWeight.w700,
),
),
],
),
),
),
],
),
);
}

// ============================================================
// BUILD
// ============================================================

@override
Widget build(BuildContext context) {
if (isLoading) {
return const SizedBox(
height: 160,
child: Center(
child: RotatingWaves(
size: 150,
color: Color(0xFF2D8C7C),
centered: true,
),
),
);
}

if (hasError) {
return SizedBox(
height: 160,
child: Center(
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
const Icon(
Icons.wifi_off_rounded,
size: 42,
color: Colors.grey,
),

const SizedBox(height: 10),

const Text(
"You're offline",
style: TextStyle(
fontWeight: FontWeight.bold,
fontSize: 16,
),
),

const SizedBox(height: 5),

Text(
errorMessage,
textAlign: TextAlign.center,
style: const TextStyle(
fontSize: 12,
color: Colors.grey,
),
),

const SizedBox(height: 15),

ElevatedButton(
style: ElevatedButton.styleFrom(
backgroundColor: const Color(0xFF2D8C7C),
foregroundColor: Colors.white,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(25),
),
),
onPressed: fetchNotifications,
child: const Text("Retry"),
),
],
),
),
);
}

if (notifications.isEmpty) {
return const SizedBox();
}

return Padding(
padding: const EdgeInsets.symmetric(horizontal: 15),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
// ======================================================
// HEADER
// ======================================================
Row(
children: [
Container(
padding: const EdgeInsets.all(11),
decoration: BoxDecoration(
shape: BoxShape.circle,
gradient: const LinearGradient(
begin: Alignment.topLeft,
end: Alignment.bottomRight,
colors: [
Color(0xFF63C5B5),
Color(0xFF2D8C7C),
],
),
boxShadow: [
BoxShadow(
color: const Color(0xFF2D8C7C)
    .withValues(alpha: .25),
blurRadius: 12,
offset: const Offset(0, 5),
),
],
),
child: const Icon(
Icons.notifications_active_rounded,
color: Colors.white,
size: 20,
),
),

const SizedBox(width: 15),

const Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
"Notifications",
style: TextStyle(
fontSize: 18,
fontWeight: FontWeight.w800,
color: Color(0xFF1E293B),
),
),
SizedBox(height: 2),
Text(
"Latest announcements & updates",
style: TextStyle(
fontSize: 12,
color: Color(0xFF64748B),
),
),
],
),
),

InkWell(
borderRadius: BorderRadius.circular(30),
onTap: widget.onViewAll,
child: Container(
padding: const EdgeInsets.symmetric(
horizontal: 14,
vertical: 8,
),
decoration: BoxDecoration(
gradient: const LinearGradient(
colors: [
Color(0xFFEAF8F5),
Color(0xFFD8F3EC),
],
),
borderRadius: BorderRadius.circular(30),
border: Border.all(
color: const Color(0xFFBFE8DF),
),
),
child: const Row(
mainAxisSize: MainAxisSize.min,
children: [
Text(
"View All",
style: TextStyle(
color: Color(0xFF2D8C7C),
fontWeight: FontWeight.w700,
),
),
SizedBox(width: 3),
Icon(
Icons.arrow_forward_ios_rounded,
size: 13,
color: Color(0xFF2D8C7C),
),
],
),
),
),
],
),

const SizedBox(height: 15),

// ======================================================
// NOTIFICATION LIST
// ======================================================
SizedBox(
height: 165,
child: NotificationListener<UserScrollNotification>(
onNotification: (notification) {
if (notification.direction != ScrollDirection.idle) {
pauseAutoScroll();
}

return true;
},
child: ListView.builder(
controller: _scrollController,
physics: const BouncingScrollPhysics(),
itemCount: notifications.length,
itemBuilder: (context, index) {
final item = notifications[index];

final bool isToday =
isTodayNotification(item.createdAt);

return Padding(
padding: const EdgeInsets.only(bottom: 4),
child: Row(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
// ==================================================
// TIMELINE
// ==================================================
SizedBox(
width: 35,
child: Column(
children: [
buildTimelineDot(isToday),

if (isToday) buildNewBadge(),

const SizedBox(height: 3),

Container(
width: isToday ? 2 : 1.5,
height: isToday ? 50 : 58,
color: isToday
? const Color(0xFFB4E3DA)
    : const Color(0xFFD6ECE7),
),
],
),
),

const SizedBox(width: 4),

// ==================================================
// NOTIFICATION CARD
// ==================================================
Expanded(
child: buildNotificationCard(
item,
isToday,
),
),
],
),
);
},
),
),
),
],
),
);
}
}
