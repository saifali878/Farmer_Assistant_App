import 'package:flutter/material.dart';
import '../../services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  static const Color green = Color(0xFF1F6B45);
  static const Color background = Color(0xFFF3F7F2);

  final WeatherService _service = WeatherService();
  String _city = 'Multan';
  late Future<Map<String, dynamic>> _weatherFuture;

  @override
  void initState() {
    super.initState();
    _weatherFuture = _service.getWeather(_city);
  }

  void _changeCity(String? city) {
    if (city == null || city == _city) return;
    setState(() {
      _city = city;
      _weatherFuture = _service.getWeather(_city);
    });
  }

  Future<void> _refresh() async {
    setState(() => _weatherFuture = _service.getWeather(_city));
    try {
      await _weatherFuture;
    } catch (_) {}
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF20352A),
              )),
          const SizedBox(height: 4),
          Text(subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              )),
        ],
      ),
    );
  }

  Widget _weatherStat(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE7EDE7)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: green, size: 23),
          const SizedBox(height: 13),
          Text(value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              )),
          const SizedBox(height: 3),
          Text(label,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.black54,
              )),
        ],
      ),
    );
  }

  String _farmingAdvice(
      Map<String, dynamic> current, Map<String, dynamic> daily) {
    final humidity = (current['relative_humidity_2m'] as num?)?.toDouble() ?? 0;
    final temperature = (current['temperature_2m'] as num?)?.toDouble() ?? 0;
    final rainChance = (daily['precipitation_probability_max'] as List?)
            ?.cast<num>()
            .fold<num>(0, (a, b) => a > b ? a : b)
            .toDouble() ??
        0;
    final wind = (current['wind_speed_10m'] as num?)?.toDouble() ?? 0;

    if (rainChance >= 60) {
      return 'Rain is possible in the forecast. Check local conditions before irrigation or applying sprays.';
    }
    if (temperature >= 38) {
      return 'High temperatures are forecast. Check soil moisture and avoid unnecessary water loss.';
    }
    if (humidity >= 80) {
      return 'Humidity is high. Monitor crops for signs of fungal disease and inspect leaves regularly.';
    }
    if (wind >= 30) {
      return 'Wind speed may affect spraying. Check conditions before using agricultural sprays.';
    }
    return 'Conditions may be suitable for routine field inspection. Check your crop and soil before making farming decisions.';
  }

  Widget _forecastCard(Map<String, dynamic> daily, int index) {
    final dates = daily['time'] as List;
    final codes = daily['weather_code'] as List;
    final max = daily['temperature_2m_max'] as List;
    final min = daily['temperature_2m_min'] as List;
    final rain = daily['precipitation_sum'] as List;
    final probability = daily['precipitation_probability_max'] as List;

    final date = DateTime.tryParse(dates[index].toString());
    final dayName = index == 0
        ? 'Today'
        : date == null
            ? 'Day ${index + 1}'
            : const [
                'Mon',
                'Tue',
                'Wed',
                'Thu',
                'Fri',
                'Sat',
                'Sun'
              ][date.weekday - 1];
    final code = (codes[index] as num).toInt();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE8EEE8)),
      ),
      child: Row(
        children: [
          SizedBox(
              width: 48,
              child: Text(dayName,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13))),
          Text(WeatherService.weatherEmoji(code),
              style: const TextStyle(fontSize: 25)),
          const SizedBox(width: 12),
          Expanded(
              child: Text(
            WeatherService.weatherDescription(code),
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          )),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${(max[index] as num).round()}° / ${(min[index] as num).round()}°',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '${(probability[index] as num).round()}% rain • ${(rain[index] as num).toStringAsFixed(1)} mm',
                style: const TextStyle(fontSize: 10, color: Colors.black54),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _weatherContent(Map<String, dynamic> data) {
    final current = data['current'] as Map<String, dynamic>;
    final daily = data['daily'] as Map<String, dynamic>;
    final temperature = (current['temperature_2m'] as num).round();
    final feels = (current['apparent_temperature'] as num).round();
    final humidity = (current['relative_humidity_2m'] as num).round();
    final wind = (current['wind_speed_10m'] as num).round();
    final rain = (current['precipitation'] as num).toStringAsFixed(1);
    final code = (current['weather_code'] as num).toInt();
    final times = daily['time'] as List;
    final currentTime = current['time']?.toString() ?? '';

    return RefreshIndicator(
      color: green,
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(17, 8, 17, 28),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: 265,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/weather_farm_landscape.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFF245C40),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.28),
                          const Color(0xFF103D2A).withValues(alpha: 0.88),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.location_on,
                                color: Colors.white, size: 18),
                            const SizedBox(width: 5),
                            Expanded(
                                child: Text(_city,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ))),
                            const Icon(Icons.agriculture,
                                color: Colors.white70),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('$temperature°',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 48,
                                        fontWeight: FontWeight.w300,
                                      )),
                                  Text(WeatherService.weatherDescription(code),
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 16)),
                                  const SizedBox(height: 5),
                                  Text('Feels like $feels°C',
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 12)),
                                ],
                              ),
                            ),
                            Text(WeatherService.weatherEmoji(code),
                                style: const TextStyle(fontSize: 55)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text('Updated: ${currentTime.replaceFirst('T', ' ')}',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _sectionTitle('Weather details', 'Current conditions in $_city'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.85,
            children: [
              _weatherStat(Icons.water_drop_outlined, 'Humidity', '$humidity%'),
              _weatherStat(Icons.air, 'Wind speed', '$wind km/h'),
              _weatherStat(Icons.thermostat, 'Feels like', '$feels°C'),
              _weatherStat(Icons.grain, 'Precipitation', '$rain mm'),
            ],
          ),
          _sectionTitle('7-day forecast', 'Daily weather outlook'),
          ...List.generate(
              times.length, (index) => _forecastCard(daily, index)),
          _sectionTitle(
              'Farming weather advice', 'General guidance based on forecast'),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F2EA),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.agriculture, color: green, size: 27),
                const SizedBox(width: 12),
                Expanded(
                    child: Text(_farmingAdvice(current, daily),
                        style: const TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: Color(0xFF254B35)))),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Weather data: Open-Meteo. Forecasts are estimates and may change. Check local field conditions before making farming decisions.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: Colors.black54, height: 1.5),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        title: const Text('Weather',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: 'Refresh weather',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh, color: green),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 5, 17, 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: const Color(0xFFE5EBE5)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _city,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down, color: green),
                  items: WeatherService.punjabCities.keys.map((city) {
                    return DropdownMenuItem(value: city, child: Text(city));
                  }).toList(),
                  onChanged: _changeCity,
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<Map<String, dynamic>>(
              future: _weatherFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: green),
                      SizedBox(height: 14),
                      Text('Loading live weather...'),
                    ],
                  ));
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(25),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.cloud_off_outlined,
                              size: 55, color: Colors.grey),
                          const SizedBox(height: 14),
                          const Text('Weather could not be loaded',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          const Text(
                              'Please check your internet connection and try again.',
                              textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _refresh,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try Again'),
                            style:
                                FilledButton.styleFrom(backgroundColor: green),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(
                      child: Text('No weather data available.'));
                }
                return _weatherContent(snapshot.data!);
              },
            ),
          ),
        ],
      ),
    );
  }
}
