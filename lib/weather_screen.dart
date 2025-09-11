import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:weather_app/additional_info.dart';
import 'package:http/http.dart' as http;
import 'package:weather_app/secrets.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  Future<Map<String, dynamic>> getWeather() async {
    try {
      String city = "London";
      String api =
          "https://api.openweathermap.org/data/2.5/forecast?q=$city&appid=$apiKey";
      final res = await http.get(Uri.parse(api));
      final data = jsonDecode(res.body);

      if (data["cod"] != "200") {
        throw "An Unexpected Error";
      }
      return data;
    } catch (e) {
      throw e.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Weather App"),
        centerTitle: true,
        titleTextStyle:
            const TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
        actions: [IconButton(onPressed: () => setState(() {}), icon: const Icon(Icons.refresh))],
      ),
      body: FutureBuilder(
        future: getWeather(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final data = snapshot.data!;
          final current = data["list"][0];

          final currWeather = current["main"]["temp"];
          final currSky = current["weather"][0]["main"];
          final humidity = current["main"]["humidity"].toString();
          final pressure = current["main"]["pressure"].toString();
          final wind = current["wind"]["speed"].toString();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Current Weather Card
              Padding(
                padding: const EdgeInsets.all(10),
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  shadowColor: const Color.fromARGB(255, 84, 103, 112),
                  child: SizedBox(
                    width: double.infinity,
                    height: 250,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
                        child: Column(
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(0, 30, 0, 10),
                              child: Text(
                                "${(currWeather - 273.15).toStringAsFixed(1)} °C",
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 40,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: currSky == "Clouds" || currSky == "Rain"
                                  ? const Icon(Icons.cloud, size: 50)
                                  : const Icon(Icons.sunny, size: 50),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(15),
                              child: Text(
                                currSky,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Forecast Heading
              const Padding(
                padding: EdgeInsets.all(15),
                child: Text(
                  "Weather Forecast",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
                ),
              ),

              // Forecast Scroll
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (int i = 1; i <= 5; i++)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(5, 0, 5, 0),
                        child: HourlyForecast(
                          time: DateTime.fromMillisecondsSinceEpoch(
                                  data["list"][i]["dt"] * 1000)
                              .toString()
                              .substring(11, 16), // HH:mm
                          ic: data["list"][i]["weather"][0]["main"] == "Rain"
                              ? Icons.thunderstorm
                              : Icons.cloud,
                          weather:
                              "${(data["list"][i]["main"]["temp"] - 273.15).toStringAsFixed(1)} °C",
                        ),
                      )
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Additional Info
              const Padding(
                padding: EdgeInsets.all(15),
                child: Text(
                  "Additional Information",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  AdditionalInfo(
                    icon: Icons.water_drop,
                    label: "Humidity",
                    value: humidity,
                  ),
                  AdditionalInfo(
                    icon: Icons.air,
                    label: "Wind",
                    value: wind,
                  ),
                  AdditionalInfo(
                    icon: Icons.beach_access,
                    label: "Pressure",
                    value: pressure,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class HourlyForecast extends StatelessWidget {
  final String time;
  final IconData ic;
  final String weather;
  const HourlyForecast({
    super.key,
    required this.time,
    required this.ic,
    required this.weather,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      shadowColor: const Color.fromARGB(255, 84, 103, 112),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(25, 10, 25, 10),
        child: Column(
          children: [
            Text(
              time,
              style:
                  const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
            ),
            const SizedBox(height: 5),
            Icon(ic, size: 28),
            const SizedBox(height: 5),
            Text(
              weather,
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
            ),
          ],
        ),
      ),
    );
  }
}
