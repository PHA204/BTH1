import 'package:flutter/material.dart';
import 'package:noidung2/model/Weather.dart';
import 'package:noidung2/service/StorageService.dart';
import 'package:noidung2/service/WeatherService.dart';

class WeatherScreen extends StatefulWidget {
  @override
  _WeatherScreenState createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _cityController = TextEditingController();
  final WeatherService _weatherService = WeatherService();
  final StorageService _storageService = StorageService();
  
  Weather? _weather;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadLastCity();
  }

  Future<void> _loadLastCity() async {
    final lastCity = await _storageService.getLastCity();
    if (lastCity != null && lastCity.isNotEmpty) {
      _cityController.text = lastCity;
      _fetchWeather();
    }
  }

  Future<void> _fetchWeather() async {
    if (_cityController.text.isEmpty) {
      _showError('Vui lòng nhập tên thành phố');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final weather = await _weatherService.getWeather(_cityController.text);
      await _storageService.saveLastCity(_cityController.text);
      
      setState(() {
        _weather = weather;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
      _showErrorDialog(_errorMessage!);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Lỗi'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Đóng'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Thời tiết'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // TextField nhập tên thành phố
            TextField(
              controller: _cityController,
              decoration: InputDecoration(
                labelText: 'Nhập tên thành phố',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_city),
                suffixIcon: IconButton(
                  icon: Icon(Icons.clear),
                  onPressed: () => _cityController.clear(),
                ),
              ),
              onSubmitted: (_) => _fetchWeather(),
            ),
            
            SizedBox(height: 16),
            
            // Nút tìm kiếm
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _fetchWeather,
              icon: Icon(Icons.search),
              label: Text('Tìm kiếm'),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
              ),
            ),
            
            SizedBox(height: 24),
            
            // Hiển thị kết quả
            Expanded(
              child: _buildWeatherDisplay(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherDisplay() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Đang tải dữ liệu...'),
          ],
        ),
      );
    }

    if (_weather == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wb_sunny, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Nhập tên thành phố để xem thời tiết',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Tên thành phố
            Text(
              _weather!.cityName,
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            
            SizedBox(height: 16),
            
            // Icon thời tiết
            Image.network(
              'https://openweathermap.org/img/wn/${_weather!.icon}@4x.png',
              width: 120,
              height: 120,
              errorBuilder: (context, error, stackTrace) {
                return Icon(Icons.cloud, size: 100, color: Colors.blue);
              },
            ),
            
            SizedBox(height: 16),
            
            // Nhiệt độ
            Text(
              '${_weather!.temperature.toStringAsFixed(1)}°C',
              style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
            ),
            
            SizedBox(height: 8),
            
            // Mô tả thời tiết
            Text(
              _weather!.description.toUpperCase(),
              style: TextStyle(fontSize: 20, color: Colors.grey[700]),
            ),
            
            SizedBox(height: 24),
            
            // Độ ẩm
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.water_drop, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'Độ ẩm: ${_weather!.humidity}%',
                  style: TextStyle(fontSize: 18),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }
}