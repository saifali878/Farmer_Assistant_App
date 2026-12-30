import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherLocation {
  final String name;
  final double latitude;
  final double longitude;

  const WeatherLocation(this.name, this.latitude, this.longitude);
}

class WeatherService {
  static const Map<String, WeatherLocation> punjabCities = {
    'Multan': WeatherLocation('Multan', 30.1575, 71.5249),
    'Lahore': WeatherLocation('Lahore', 31.5204, 74.3587),
    'Faisalabad': WeatherLocation('Faisalabad', 31.4504, 73.1350),
    'Rawalpindi': WeatherLocation('Rawalpindi', 33.5651, 73.0169),
    'Gujranwala': WeatherLocation('Gujranwala', 32.1877, 74.1945),
    'Sialkot': WeatherLocation('Sialkot', 32.4945, 74.5229),
    'Bahawalpur': WeatherLocation('Bahawalpur', 29.3956, 71.6836),
    'Sargodha': WeatherLocation('Sargodha', 32.0836, 72.6711),
    'Sheikhupura': WeatherLocation('Sheikhupura', 31.7131, 73.9783),
    'Rahim Yar Khan': WeatherLocation('Rahim Yar Khan', 28.4212, 70.2989),
    'Jhang': WeatherLocation('Jhang', 31.2698, 72.3169),
    'Dera Ghazi Khan': WeatherLocation('Dera Ghazi Khan', 30.0561, 70.6348),
    'Gujrat': WeatherLocation('Gujrat', 32.5742, 74.0754),
    'Sahiwal': WeatherLocation('Sahiwal', 30.6682, 73.1114),
    'Okara': WeatherLocation('Okara', 30.8138, 73.4534),
    'Kasur': WeatherLocation('Kasur', 31.1187, 74.4503),
    'Khanewal': WeatherLocation('Khanewal', 30.3017, 71.9321),
    'Vehari': WeatherLocation('Vehari', 30.0452, 72.3489),
    'Muzaffargarh': WeatherLocation('Muzaffargarh', 30.0726, 71.1938),
    'Layyah': WeatherLocation('Layyah', 30.9613, 70.9390),
    'Mianwali': WeatherLocation('Mianwali', 32.5839, 71.5370),
    'Attock': WeatherLocation('Attock', 33.7667, 72.3598),
    'Chakwal': WeatherLocation('Chakwal', 32.9328, 72.8539),
    'Hafizabad': WeatherLocation('Hafizabad', 32.0709, 73.6880),
    'Pakpattan': WeatherLocation('Pakpattan', 30.3410, 73.3866),
    'Toba Tek Singh': WeatherLocation('Toba Tek Singh', 30.9713, 72.4827),
    'Narowal': WeatherLocation('Narowal', 32.1020, 74.8730),
    'Khushab': WeatherLocation('Khushab', 32.2967, 72.3525),
    'Bhakkar': WeatherLocation('Bhakkar', 31.6269, 71.0647),
    'Lodhran': WeatherLocation('Lodhran', 29.5339, 71.6324),
    'Rajanpur': WeatherLocation('Rajanpur', 29.1041, 70.3297),
    'Chiniot': WeatherLocation('Chiniot', 31.7200, 72.9780),
    'Mandi Bahauddin': WeatherLocation('Mandi Bahauddin', 32.5861, 73.4910),
  };

  Future<Map<String, dynamic>> getWeather(String city) async {
    final location = punjabCities[city];
    if (location == null) {
      throw Exception('Please select a valid Punjab city.');
    }

    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': location.latitude.toString(),
      'longitude': location.longitude.toString(),
      'current':
          'temperature_2m,relative_humidity_2m,apparent_temperature,precipitation,weather_code,wind_speed_10m',
      'daily':
          'weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max,wind_speed_10m_max',
      'forecast_days': '7',
      'timezone': 'auto',
      'temperature_unit': 'celsius',
      'wind_speed_unit': 'kmh',
    });

    final response = await http.get(uri).timeout(
          const Duration(seconds: 20),
        );

    if (response.statusCode != 200) {
      throw Exception('Weather service is temporarily unavailable.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (data['current'] == null || data['daily'] == null) {
      throw Exception('Weather data is incomplete. Please try again.');
    }

    return data;
  }

  static String weatherDescription(int code) {
    if (code == 0) return 'Clear sky';
    if (code == 1) return 'Mainly clear';
    if (code == 2) return 'Partly cloudy';
    if (code == 3) return 'Overcast';
    if (code == 45 || code == 48) return 'Foggy';
    if ([51, 53, 55].contains(code)) return 'Drizzle';
    if ([56, 57].contains(code)) return 'Freezing drizzle';
    if ([61, 63, 65].contains(code)) return 'Rain';
    if ([66, 67].contains(code)) return 'Freezing rain';
    if ([71, 73, 75, 77].contains(code)) return 'Snow';
    if ([80, 81, 82].contains(code)) return 'Rain showers';
    if ([85, 86].contains(code)) return 'Snow showers';
    if (code == 95) return 'Thunderstorm';
    if ([96, 99].contains(code)) return 'Thunderstorm with hail';
    return 'Variable conditions';
  }

  static String weatherEmoji(int code) {
    if (code == 0) return '☀️';
    if (code == 1 || code == 2) return '🌤️';
    if (code == 3) return '☁️';
    if ([45, 48].contains(code)) return '🌫️';
    if ([51, 53, 55, 56, 57].contains(code)) return '🌦️';
    if ([61, 63, 65, 66, 67, 80, 81, 82].contains(code)) return '🌧️';
    if ([71, 73, 75, 77, 85, 86].contains(code)) return '❄️';
    if ([95, 96, 99].contains(code)) return '⛈️';
    return '🌤️';
  }
}
