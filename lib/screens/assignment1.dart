import 'package:flutter/material.dart';

class Assignment1 extends StatefulWidget {
  @override
  _Assignment1State createState() => _Assignment1State();
}

class _Assignment1State extends State<Assignment1> {
  final PageController _controller = PageController();

  final List<Map<String, dynamic>> slides = [
    {
      'title': 'Limited Power Supply',
      'app': 'Life360',
      'image': 'assets/images/limited_power_supply.png',
      'points': [
        'Location sharing app',
        'Meant for safety, automatically detects crashes and such',
        'Handles the limited power supply by automatically turning off when battery saver is on, or when battery is low (see screenshot 2)',
        'Not entirely sure if turning it off with battery saver is the app or the phone',
      ],
    },
    {
      'title': 'Limited Storage',
      'app': 'YouTube Music (RVX Music)',
      'image': 'assets/images/limited_storage.png',
      'points': [
        'Music app',
        'Handles limited storage by allowing you to specify how many songs to download. There’s also a smart function, where it only automatically downloads the songs you listen to the most',
        'The ability to download songs actually also solves the wireless issue of unpredictable availability, since your songs will always be available to you',
      ],
    },
    {
      'title': 'Privacy & Security',
      'app': 'Work Mode',
      'image': 'assets/images/privacy_and_security.png',
      'points': [
        'Safe mode intended for work apps on personal phones',
        'Meant for safety, automatically detects crashes and such',
      ],
    },
    {
      'title': 'Limited & Different I/O Capabilities',
      'app': 'Google Maps',
      'image': 'assets/images/limited_and_different_io_capabilities.png',
      'points': [
        'Google Maps offers different modes of input based on your circumstances',
        'Voice input to avoid having to use touchscreens while driving',
        'It also has specific functions for finding petrol stations if you are driving',
      ],
    },
  ];

  void goNext() {
    if (_controller.page! < slides.length - 1) {
      _controller.nextPage(
        duration: Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void goPrevious() {
    if (_controller.page! > 0) {
      _controller.previousPage(
        duration: Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Assignment 1: Big Issues')),
      body: GestureDetector(
        onTapDown: (details) {
          final width = MediaQuery.of(context).size.width;
          if (details.localPosition.dx > width / 2) {
            goNext(); // right half → next
          } else {
            goPrevious(); // left half → previous
          }
        },
        child: PageView.builder(
          controller: _controller,
          itemCount: slides.length,
          physics: BouncingScrollPhysics(),
          itemBuilder: (context, index) {
            final slide = slides[index];
            // Inside PageView.builder, replace the slide content with this:

            return Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.white,
              child: Column(
                children: [
                  // Image (tappable)
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (_) => Dialog(
                          backgroundColor: Colors.black,
                          insetPadding: EdgeInsets.all(0),
                          child: Stack(
                            children: [
                              Center(
                                child: Image.asset(
                                  slide['image'],
                                  fit: BoxFit.contain,
                                ),
                              ),
                              Positioned(
                                top: 40,
                                right: 20,
                                child: IconButton(
                                  icon: Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 30,
                                  ),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.45,
                      padding: EdgeInsets.all(16),
                      child: Image.asset(slide['image'], fit: BoxFit.contain),
                    ),
                  ),

                  // Text content below the image
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(height: 8),
                          Text(
                            slide['title'],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (slide['app'] != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text(
                                slide['app'],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ),
                          SizedBox(height: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: slide['points']
                                .map<Widget>(
                                  (point) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 2.0,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '• ',
                                          style: TextStyle(fontSize: 18),
                                        ),
                                        Expanded(
                                          child: Text(
                                            point,
                                            style: TextStyle(fontSize: 18),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                          SizedBox(height: 16),
                          Text(
                            '${index + 1} / ${slides.length}',
                            style: TextStyle(color: Colors.grey),
                          ),
                          SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
