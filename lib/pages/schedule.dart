import 'dart:convert';
import 'package:adhyayan/pages/host_meeting_page.dart';
import 'package:flutter/material.dart';
import 'package:calendar_slider/calendar_slider.dart';
import 'package:intl/intl.dart';
import 'package:zego_uikit_prebuilt_live_streaming/zego_uikit_prebuilt_live_streaming.dart';

class LivePage extends StatelessWidget {
  final String liveID;
  final bool isHost;

  const LivePage({super.key, required this.liveID, this.isHost = false});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ZegoUIKitPrebuiltLiveStreaming(
        appID: 1976727116, // Fill in your appID from ZEGOCLOUD
        appSign:
            "ec8c1d4fb0465a38134da822c9a4cf5af131dabb5556835e00ec8078c873139d", // Fill in your appSign from ZEGOCLOUD
        userID: 'user_id',
        userName: 'user_name',
        liveID: liveID,
        config: isHost
            ? ZegoUIKitPrebuiltLiveStreamingConfig.host()
            : ZegoUIKitPrebuiltLiveStreamingConfig.audience(),
      ),
    );
  }
}

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  _SchedulePageState createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  late DateTime _selectedDate;
  final Map<DateTime, List<Session>> _sessions = {};

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _initializeSessions();
  }

  void _initializeSessions() {
    const jsonString = '''
    {
      "ClassDay": "Friday",
      "Class_ID": "KV_8",
      "Timetable": [
          {
              "ClassTime": "10:00 AM - 11:00 AM",
              "Subject": "Science"
          },
          {
              "ClassTime": "11:00 AM - 12:00 PM",
              "Subject": "Maths"
          },
          {
              "ClassTime": "12:00 PM - 1:00 PM",
              "Subject": "History"
          },
          {
              "ClassTime": "1:00 PM - 2:00 PM",
              "Subject": "Hindi"
          },
          {
              "ClassTime": "9:00 AM - 10:00 AM",
              "Subject": "English"
          }
      ]
    }
    ''';

    final parsedJson = jsonDecode(jsonString);
    final timetable = parsedJson['Timetable'] as List<dynamic>;

    for (var entry in timetable) {
      final sessionForDay = Session(
        classTime: entry['ClassTime'],
        subject: entry['Subject'],
      );

      final date = _selectedDate; // Adjust this logic for actual dates
      if (_sessions.containsKey(date)) {
        _sessions[date]!.add(sessionForDay);
      } else {
        _sessions[date] = [sessionForDay];
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        elevation: 0,
        title: const Text(
          'Schedule',
          style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Stack(
            children: [
              Image.asset(
                'assets/green_board.jpg',
                fit: BoxFit.cover,
                width: double.infinity,
                height: 200,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: double.infinity,
                    height: 200,
                    color: Colors.grey[300],
                    child: const Center(child: Text('Failed to load image')),
                  );
                },
              ),
              CalendarSlider(
                initialDate: _selectedDate,
                firstDate: DateTime.now().subtract(const Duration(days: 7)),
                lastDate: DateTime.now().add(const Duration(days: 7)),
                selectedDateColor: Colors.white,
                selectedTileBackgroundColor: Colors.green,
                monthYearButtonBackgroundColor: Colors.black26,
                calendarEventColor: Colors.green,
                onDateSelected: (date) {
                  setState(() {
                    _selectedDate = date;
                  });
                },
              ),
            ],
          ),
          Expanded(
            child: _buildSessionList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionList() {
    final sessionsForDay = _sessions[_selectedDate] ?? [];
    if (sessionsForDay.isEmpty) {
      return Center(
        child: Text(
          'No sessions for ${DateFormat('MMMM d, yyyy').format(_selectedDate)}',
          style: TextStyle(fontSize: 18, color: Colors.green[800]),
        ),
      );
    }
    return ListView.builder(
      itemCount: sessionsForDay.length,
      itemBuilder: (context, index) {
        final session = sessionsForDay[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: Colors.white,
          child: ListTile(
            title: Text(session.subject,
                style: TextStyle(
                    color: Colors.green[700], fontWeight: FontWeight.bold)),
            subtitle: Text(session.classTime),
            onTap: () {
              _showSessionDetails(session);
            },
          ),
        );
      },
    );
  }

  void _showSessionDetails(Session session) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title:
              Text(session.subject, style: TextStyle(color: Colors.green[800])),
          content: Text(session.classTime),
          actions: <Widget>[
            TextButton(
              child: Text('Join Meeting',
                  style: TextStyle(color: Colors.green[800])),
              onPressed: () {
                Navigator.of(context).pop();

                // Navigate to LivePage for joining the meeting
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          LivePage(liveID: session.subject, isHost: false)),
                );
              },
            ),
            TextButton(
              child: Text('Host Meeting',
                  style: TextStyle(color: Colors.green[800])),
              onPressed: () {
                Navigator.of(context).pop();
                // Navigate to HostMeetingPage
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          HostMeetingPage(liveID: session.subject)),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class Session {
  final String classTime;
  final String subject;

  Session({
    required this.classTime,
    required this.subject,
  });
}
