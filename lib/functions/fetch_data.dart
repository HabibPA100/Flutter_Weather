import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_weather/model/weather_model.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive/hive.dart';
import 'package:get/get.dart';

const key = "4df9479620c3bbb9e98ef89039a5eab0";

Box? _box;
var data;

fetchDataAndSave(lat, long) async {
  try {
    print("==============================");
    print("fetchDataAndSave() Started");
    print("Latitude : $lat");
    print("Longitude: $long");

    final connectivityResult = await Connectivity().checkConnectivity();
    print("Connectivity Result : $connectivityResult");

    if (connectivityResult.contains(ConnectivityResult.mobile) ||
        connectivityResult.contains(ConnectivityResult.wifi) ||
        connectivityResult.contains(ConnectivityResult.ethernet)) {
      print("Internet Connected");

      var link =
          "https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$long&appid=$key&units=metric";

      print("Request URL:");
      print(link);

      var response = await http.get(Uri.parse(link));

      print("Status Code : ${response.statusCode}");
      print("Response Body :");
      print(response.body);

      if (response.statusCode == 200) {
        print("API Success");

        data = savedDataFromJson(response.body);

        print("JSON Parsed Successfully");

        var jsonData = jsonDecode(response.body);

        print("Opening Hive Box...");
        _box = await Hive.openBox('myBox');

        print("Saving Data into Hive...");
        await _box!.put('data', jsonData);

        print("Hive Save Success");

        return data;
      } else {
        print("API Failed");
        print("Status Code : ${response.statusCode}");
        print(response.body);

        return null;
      }
    } else {
      print("No Internet");
      print("Reading Cached Data...");

      _box = await Hive.openBox('myBox');

      var valueAsString = _box!.get('data');

      print("Hive Data:");
      print(valueAsString);

      if (valueAsString == null) {
        print("Hive returned NULL");
        return null;
      }

      var valueAsJson = json.encode(valueAsString);

      print("JSON From Hive:");
      print(valueAsJson);

      data = savedDataFromJson(valueAsJson);

      print("Hive Data Parsed Successfully");

      return data;
    }
  } catch (e, stackTrace) {
    print("================ ERROR ================");
    print(e);
    print(stackTrace);
    print("=======================================");

    return null;
  }
}