import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/cinema.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _currentCity = "Loading...";
  List<String> _cities = ["Jakarta", "Bandung", "Surabaya", "Bali", "Medan"];
  String _selectedCity = "Jakarta";
  List<Cinema> _cinemas = [];
  Map<String, bool> _cinemaExpanded = {};

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
    _loadCinemas();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _currentCity = "Location service disabled";
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _currentCity = "Location permission denied";
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _currentCity = "Location permission permanently denied";
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      String city = await _getCityName(position.latitude, position.longitude);
      setState(() {
        _currentCity = city;
        _selectedCity = city;
      });
    } catch (e) {
      setState(() {
        _currentCity = "Unable to get location";
      });
    }
  }

  Future<String> _getCityName(double lat, double lng) async {
    await Future.delayed(Duration(seconds: 1));

    if (lat > -6.8 && lat < -5.8 && lng > 106.4 && lng < 107.2) {
      return "Jakarta";
    } else if (lat > -7.2 && lat < -6.7 && lng > 107.3 && lng < 108.0) {
      return "Bandung";
    } else if (lat > -7.6 && lat < -7.0 && lng > 112.5 && lng < 113.0) {
      return "Surabaya";
    } else {
      return "Unknown City";
    }
  }

  void _loadCinemas() {
    List<Cinema> dummyCinemas = [
      Cinema(
        name: "CGV Grand Indonesia",
        address: "Jl. M.H. Thamrin No.1, Jakarta",
        movies: ["Avengers: Endgame", "Spider-Man: No Way Home", "The Batman"],
      ),
      Cinema(
        name: "XXI Plaza Senayan",
        address: "Jl. Asia Afrika No.8, Jakarta",
        movies: ["Dune: Part Two", "John Wick 4", "Fast X"],
      ),
      Cinema(
        name: "Cinema 21 Central Park",
        address: "Jl. Letjen S. Parman No.28, Jakarta",
        movies: ["Oppenheimer", "Barbie", "Mission Impossible 7"],
      ),
      Cinema(
        name: "IMAX Pondok Indah",
        address: "Jl. Metro Pondok Indah, Jakarta",
        movies: ["Interstellar", "Avatar 2", "Black Panther 2"],
      ),
    ];

    setState(() {
      _cinemas = dummyCinemas;

      for (var cinema in _cinemas) {
        _cinemaExpanded[cinema.name] = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Color(0xFF1A237E),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Color(0xFFFFD700), size: 28),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => LoginPage()),
            );
          },
        ),
        title: Text(
          'THEATER',
          style: TextStyle(
            color: Color(0xFFFFD700),
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Icon(Icons.location_on, color: Colors.red, size: 24),
                SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedCity,
                      isExpanded: true,
                      icon: Icon(Icons.arrow_drop_down, color: Colors.grey),
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      items: _cities.map((String city) {
                        return DropdownMenuItem<String>(
                          value: city,
                          child: Text(city),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedCity = newValue!;
                          _loadCinemas();
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(Icons.my_location, color: Colors.blue, size: 16),
                SizedBox(width: 4),
                Text(
                  'Current location: $_currentCity',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),

          Expanded(
            child: ListView.builder(
              itemCount: _cinemas.length,
              itemBuilder: (context, index) {
                final cinema = _cinemas[index];
                return _buildCinemaCard(cinema);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCinemaCard(Cinema cinema) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: Icon(Icons.movie, color: Color(0xFF1A237E)),
        title: Text(
          cinema.name,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          cinema.address,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        trailing: Icon(
          _cinemaExpanded[cinema.name]! ? Icons.expand_less : Icons.expand_more,
          color: Colors.grey,
        ),
        onExpansionChanged: (bool expanded) {
          setState(() {
            _cinemaExpanded[cinema.name] = expanded;
          });
        },
        children: [
          Container(
            padding: EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Now Playing:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700],
                  ),
                ),
                SizedBox(height: 8),
                ...cinema.movies
                    .map(
                      (movie) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Icon(
                              Icons.play_arrow,
                              color: Colors.green,
                              size: 16,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                movie,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[800],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
