import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class SeatingArrangement extends StatefulWidget {
  final List<String> selectedSeats;
  final void Function(String) onSeatTapped;
  final void Function() onResetSeats;
  final DateTime selectedDate;
  final TimeOfDay selectedTime;
  final int movieId;

  const SeatingArrangement({
    super.key,
    required this.selectedSeats,
    required this.onSeatTapped,
    required this.onResetSeats,
    required this.selectedDate,
    required this.selectedTime,
    required this.movieId,
  });

  @override
  State<SeatingArrangement> createState() => _SeatingArrangementState();
}

class _SeatingArrangementState extends State<SeatingArrangement> {
  late List<String> bookedSeats = [];
  String? userRank;

  @override
  void initState() {
    super.initState();
    fetchUserRank();
    fetchBookedSeats();
  }

  @override
  void didUpdateWidget(covariant SeatingArrangement oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedDate != oldWidget.selectedDate ||
        widget.selectedTime != oldWidget.selectedTime) {
      fetchBookedSeats();
    }
  }

  Future<void> fetchUserRank() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userRank = prefs.getString('RANK');
    });
  }

  Future<void> fetchBookedSeats() async {
    String formattedDate =
        "${widget.selectedDate.year}-${widget.selectedDate.month.toString().padLeft(2, '0')}-${widget.selectedDate.day.toString().padLeft(2, '0')}";

    String formattedTime =
        "${widget.selectedTime.hour.toString().padLeft(2, '0')}:${widget.selectedTime.minute.toString().padLeft(2, '0')}:00";

    try {
      final seats = await _fetchSeatsFromAPI(formattedDate, formattedTime);
      setState(() {
        bookedSeats = seats;
      });
    } catch (error) {}
  }

  Future<List<String>> _fetchSeatsFromAPI(
      String formattedDate, String formattedTime) async {
    // Use ApiService to fetch the seats

    try {
      final response = await ApiService().post(
        'bookedseat.php',
        {
          'mid': widget.movieId.toString(),
          'date': formattedDate,
          'time': formattedTime,
        },
      );

      // Check if the response is valid
      if (response != null) {
        final List<dynamic> data = response as List<dynamic>;
        return data.map((seat) => seat.toString()).toList();
      } else {
        throw Exception('Failed to load booked seats');
      }
    } catch (error) {
      throw Exception('Error fetching booked seats from API: $error');
    }
  }

  bool _isSeatAllowedForRank(String seatId) {
    if (userRank == 'Officer & equivalent') {
      return seatId.startsWith('BA') ||
          seatId.startsWith('BB') ||
          seatId.startsWith('BC') ||
          seatId.startsWith('BD') ||
          seatId.startsWith('BE');
    } else if (userRank == 'Senior sailors & equivalent') {
      return seatId.startsWith('GA') ||
          seatId.startsWith('GB') ||
          seatId.startsWith('GC') ||
          seatId.startsWith('GD') ||
          seatId.startsWith('GE') ||
          seatId.startsWith('GF') ||
          seatId.startsWith('GG') ||
          seatId.startsWith('GH');
    } else {
      return seatId.startsWith('GI') ||
          seatId.startsWith('GJ') ||
          seatId.startsWith('GK') ||
          seatId.startsWith('GL') ||
          seatId.startsWith('GM');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Balcony',
            style: TextStyle(fontWeight: FontWeight.w300, fontSize: 12),
          ),
          _buildBalconySeats(),
          const SizedBox(width: 10, height: 30),
          Row(
            children: [
              const Text(
                'Ground Floor',
                style: TextStyle(fontWeight: FontWeight.w300, fontSize: 12),
              ),
              const SizedBox(width: 470),
              const Text(
                '<<---------(Families)--------->>',
                style: TextStyle(fontWeight: FontWeight.w300, fontSize: 12),
              ),
            ],
          ),
          _buildGroundFloorSeats(),
        ],
      ),
    );
  }

  Widget _buildBalconySeats() {
    return Container(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          _buildBalconyRow(24,
              row: 1, rowIdPrefix: 'B', gapCol1: 6, gapCol2: 18),
          for (int row = 0; row < 4; row++)
            _buildBalconyRow(24,
                row: row + 2, rowIdPrefix: 'B', gapCol1: 6, gapCol2: 18),
        ],
      ),
    );
  }

  Widget _buildBalconyRow(int seatCount,
      {int? row, String? rowIdPrefix, int gapCol1 = 1, int gapCol2 = 0}) {
    List<Widget> children = [];
    children.add(const SizedBox(width: 1 * 20)); // Start gap
    String rowId = String.fromCharCode(64 + row!);

    for (int col = seatCount; col >= 1; col--) {
      if (col == 6 || col == 18) {
        children.add(const SizedBox(width: 2 * 20)); // Add space before seat 6
      }
      children.add(GestureDetector(
        onTap: () => widget.onSeatTapped('$rowIdPrefix$rowId$col'),
        child: _buildSeatWidget('$rowIdPrefix$rowId$col'),
      ));
    }
    children.add(SizedBox(width: gapCol2 * 2)); // End gap

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: children,
    );
  }

  Widget _buildGroundFloorSeats() {
    return Container(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          _buildGroundFloorRow(26, row: 1, rowIdPrefix: 'G'),
          for (int i = 0; i < 5; i++)
            _buildGroundFloorRow(24, row: i + 2, rowIdPrefix: 'G'),
          _buildGroundFloorRow(22,
              row: 7, rowIdPrefix: 'G', startSpace: 1, endSpace: 1),
          _buildGroundFloorRow(22,
              row: 8, rowIdPrefix: 'G', startSpace: 1, endSpace: 1),
          const SizedBox(width: 10, height: 5),
          Row(
            children: [
              const SizedBox(width: 400),
              const Text(
                '<<---------(Families)--------->>',
                style: TextStyle(fontWeight: FontWeight.w300, fontSize: 12),
              ),
            ],
          ),
          for (int i = 0; i < 5; i++)
            _buildGroundFloorRow(22, row: i + 9, rowIdPrefix: 'G'),
        ],
      ),
    );
  }

  Widget _buildGroundFloorRow(int seatCount,
      {int? row, String? rowIdPrefix, int startSpace = 1, int endSpace = 1}) {
    List<Widget> children = [];
    String rowId = String.fromCharCode(64 + row!);

    children.add(SizedBox(width: startSpace * 20)); // Start space

    for (int col = seatCount; col >= 1; col--) {
      if (seatCount == 26 && col == 13) {
        children.add(const SizedBox(
            width: 2 * 20)); // Add space after seat 12 in the first row
      } else if (seatCount == 24 && col == 12) {
        children.add(const SizedBox(width: 2 * 20));
      } else if (seatCount == 22 && col == 11) {
        children.add(const SizedBox(width: 2 * 20));
      }
      children.add(
        GestureDetector(
          onTap: () => widget.onSeatTapped('$rowIdPrefix$rowId$col'),
          child: _buildSeatWidget('$rowIdPrefix$rowId$col'),
        ),
      );
    }

    children.add(SizedBox(width: endSpace * 2)); // End space

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: children,
    );
  }

  Widget _buildSeatWidget(String seatId) {
    int seatNumber = int.parse(seatId.substring(2));
    bool isBooked = bookedSeats.contains(seatId);
    bool isAllowedSeat = _isSeatAllowedForRank(
        seatId); // Check if the seat is allowed for the user's rank

    return GestureDetector(
      onTap: () {
        if (!isBooked && isAllowedSeat) {
          widget.onSeatTapped(seatId);
        } else if (!isAllowedSeat) {
          print("This seat is not available for your rank");
        }
      },
      child: Container(
        width: 22,
        height: 22,
        margin: const EdgeInsets.all(3),
        decoration: _getSeatDecoration(
            seatId, isAllowedSeat), // Pass isAllowedSeat for decoration
        child: Center(
          child: Text(
            '$seatNumber',
            style: const TextStyle(fontSize: 8),
          ),
        ),
      ),
    );
  }

  BoxDecoration _getSeatDecoration(String seatId, bool isAllowedSeat) {
    bool isSelected = widget.selectedSeats.contains(seatId);
    bool isBooked = bookedSeats.contains(seatId);

    // Check if the seat is booked or unavailable for the user's rank
    if (isBooked || !isAllowedSeat) {
      return BoxDecoration(
        border: Border.all(
            color: Colors
                .grey), // Change border color for unavailable/booked seats
        color:
            Colors.grey, // Change background color for unavailable/booked seats
      );
    } else {
      return isSelected
          ? BoxDecoration(
              border: Border.all(color: Colors.green),
              color: Colors.green,
            )
          : BoxDecoration(
              border: Border.all(color: Colors.green),
              color: Colors.white,
            );
    }
  }
}
