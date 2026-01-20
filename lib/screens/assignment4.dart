import 'package:flutter/material.dart';
import 'package:bluetooth_low_energy/bluetooth_low_energy.dart';

class Assignment4 extends StatefulWidget {
  @override
  _Assignment4State createState() => _Assignment4State();
}

class _Assignment4State extends State<Assignment4> {
  final TextEditingController _emojiController = TextEditingController();
  final List<String> _receivedEmojis = [];
  final Set<String> _seenAdvertisements = {}; // Track shown broadcasts

  late PeripheralManager _peripheral;
  late CentralManager _central;

  @override
  void initState() {
    super.initState();
    _peripheral = PeripheralManager();
    _central = CentralManager();
    _setupBluetooth();
  }

  Future<void> _setupBluetooth() async {
    try {
      // Ask permissions for scanning and advertising
      await _central.authorize();
      await _peripheral.authorize();

      // Listen for discovered devices
      _central.discovered.listen(_onDiscovered);

      // Start scanning
      _central.startDiscovery();
    } catch (e) {
      print("BLE setup error: $e");
    }
  }

  void _onDiscovered(DiscoveredEventArgs event) {
    final advName = event.advertisement.name;
    if (advName != null && advName.startsWith('sHCI:')) {
      if (!_seenAdvertisements.contains(advName)) {
        _seenAdvertisements.add(advName);
        final emoji = advName.substring(5);
        print("Discovered emoji: $emoji"); // <- debug
        setState(() {
          _receivedEmojis.insert(0, emoji);
        });
      }
    }
  }

  void _startAdvertising(String emoji) async {
    await _peripheral.stopAdvertising(); // stop previous first
    await Future.delayed(Duration(milliseconds: 100));
    await _peripheral.startAdvertising(Advertisement(name: 'sHCI:$emoji'));
    print("Advertising: $emoji"); // debugging
  }

  @override
  void dispose() {
    _emojiController.dispose();
    _peripheral.stopAdvertising();
    super.dispose();
  }

  bool isSingleEmoji(String input) {
    // Must be exactly one grapheme cluster
    if (input.characters.length != 1) return false;

    // Check if the single grapheme contains an emoji code point
    final codeUnit = input.runes.first;
    // Basic emoji ranges (covers most common emojis)
    return (codeUnit >= 0x1F300 && codeUnit <= 0x1FAFF) || // Misc & symbols
        (codeUnit >= 0x1F600 && codeUnit <= 0x1F64F) || // Emoticons
        (codeUnit >= 0x1F680 && codeUnit <= 0x1F6FF) || // Transport & map
        (codeUnit >= 0x2600 && codeUnit <= 0x26FF) || // Misc symbols
        (codeUnit >= 0x2700 && codeUnit <= 0x27BF) || // Dingbats
        (codeUnit >= 0xFE00 && codeUnit <= 0xFE0F); // Variation selectors
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('BLE Emoji Broadcast')),
      body: Column(
        children: [
          // Emoji list
          Expanded(
            child: _receivedEmojis.isEmpty
                ? Center(
                    child: Text(
                      'No emojis received yet',
                      style: TextStyle(fontSize: 20, color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    reverse: false,
                    itemCount: _receivedEmojis.length,
                    itemBuilder: (context, index) {
                      final emoji = _receivedEmojis[index];
                      return ListTile(
                        title: Text(
                          emoji,
                          style: TextStyle(fontSize: 40),
                          textAlign: TextAlign.center,
                        ),
                      );
                    },
                  ),
          ),

          // Input + Send button
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _emojiController,
                    decoration: InputDecoration(
                      labelText: 'Enter emoji to broadcast',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    final text = _emojiController.text.trim();
                    if (text.isNotEmpty && isSingleEmoji(text)) {
                      _startAdvertising(text);
                      setState(() {
                        if (!_receivedEmojis.contains(text)) {
                          _receivedEmojis.insert(0, text);
                        }
                      });
                      _emojiController.clear();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Please enter a single emoji!')),
                      );
                    }
                  },
                  child: Text('Send'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
