import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:wheather_app/services/weather_services.dart';
import 'package:wheather_app/widget/weather_data_tile.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: WeatherPage());
  }
}

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final TextEditingController _controller = TextEditingController();
  String _bgImg = 'assets/images/clear.jpg';
  String _iconImg = 'assets/icons/clear.png';
  String _cityName = '';
  String _temperature = '';
  String _tempMax = '';
  String _tempMin = '';
  String _sunRise = '';
  String _sunSet = '';
  String _main = '';
  String _pressure = '';
  String _humidity = '';
  String _visibility = '';
  String _windSpeed = '';

  getData(String cityName) async {
    final weatherServices = WeatherServices();
    var weatherData;
    if (cityName == '') {
      weatherData = await weatherServices.fetchWeather();
    } else {
      weatherData = await weatherServices.getWeather(cityName);
    }
    debugPrint(weatherData.toString());
    setState(() {
      _cityName = weatherData['name'];
      _temperature = weatherData['main']['temp'].toStringAsFixed(1);
      _tempMax = weatherData['main']['temp_max'].toStringAsFixed(1);
      _tempMin = weatherData['main']['temp_min'].toStringAsFixed(1);
      _sunRise = DateFormat('hh:mm a').format(
        DateTime.fromMillisecondsSinceEpoch(
          weatherData['sys']['sunrise'] * 1000,
        ),
      );
      _sunSet = DateFormat('hh:mm a').format(
        DateTime.fromMillisecondsSinceEpoch(
          weatherData['sys']['sunset'] * 1000,
        ),
      );
      _pressure = weatherData['main']['pressure'].toString();
      _humidity = weatherData['main']['humidity'].toString();
      _visibility = weatherData['visibility'].toString();
      _windSpeed = weatherData['wind']['speed'].toString();
      _main = weatherData['weather'][0]['main'];
      if (_main == 'Clear') {
        _bgImg = 'assets/images/clear.jpg';
        _iconImg = 'assets/icons/clear.png';
      } else if (_main == 'Clouds') {
        _bgImg = 'assets/images/clouds.jpg';
        _iconImg = 'assets/icons/clouds.png';
      } else if (_main == 'Rain') {
        _bgImg = 'assets/images/rain.jpg';
        _iconImg = 'assets/icons/rain.png';
      } else if (_main == 'Fog') {
        _bgImg = 'assets/images/fog.jpg';
        _iconImg = 'assets/icons/fog.png';
      } else if (_main == 'Thunderstorm') {
        _bgImg = 'assets/images/thunderstorm.jpg';
        _iconImg = 'assets/icons/thunderstorm.png';
      } else {
        _bgImg = 'assets/images/haze.jpg';
        _iconImg = 'assets/icons/haze.png';
      }
    });
  }

  Future<bool> __checkLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
      getData('');
    }
    getData('');
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Image.asset(
            'assets/images/haze.jpg',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          Padding(
            padding: EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 40),
                  TextField(
                    controller: _controller,
                    onChanged: (value) {
                      getData(value);
                    },
                    decoration: InputDecoration(
                      suffixIcon: Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.black26,
                      hintText: 'Search for a city',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(16.0)),
                      ),
                    ),
                  ),
                  SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.location_on),
                      Text(
                        _cityName,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(width: 70),
                    ],
                  ),
                  SizedBox(width: 80),
                  Text(
                    '$_temperature°C',
                    style: TextStyle(
                      fontSize: 70,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        _main,
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Image.asset(_iconImg, height: 80),
                    ],
                  ),
                  SizedBox(height: 25),
                  Row(
                    children: [
                      Icon(Icons.arrow_upward),
                      Text(
                        '$_tempMax°C',
                        style: TextStyle(
                          fontSize: 22,
                          fontStyle: FontStyle.italic,
                          // fontWeight: FontWeight.w500,
                          // color: Colors.white,
                        ),
                      ),

                      Icon(Icons.arrow_downward),
                      Text(
                        '$_tempMin°C',
                        style: TextStyle(
                          fontSize: 22,
                          fontStyle: FontStyle.italic,
                          // fontWeight: FontWeight.w500,
                          // color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  Card(
                    elevation: 4,
                    color: Colors.transparent,
                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          WeatherDataTile(
                            index1: 'sunrise',
                            index2: 'sunset',
                            value1: _sunRise,
                            value2: _sunSet,
                          ),
                          SizedBox(height: 15),
                          WeatherDataTile(
                            index1: 'Humidity',
                            index2: 'Visibility',
                            value1: _humidity,
                            value2: _visibility,
                          ),
                          SizedBox(height: 15),
                          WeatherDataTile(
                            index1: 'pressure',
                            index2: 'wind speed',
                            value1: _pressure,
                            value2: _windSpeed,
                          ),
                        ],
                      ),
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
}
