import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/endpoints.dart';
import '../../core/services/intruder_service.dart';


class IntruderGalleryScreen
    extends StatefulWidget {

  const IntruderGalleryScreen({
    super.key,
  });

  @override
  State<IntruderGalleryScreen> createState() =>
      _IntruderGalleryScreenState();
}


class _IntruderGalleryScreenState
    extends State<IntruderGalleryScreen> {

  final IntruderService _intruderService =
      IntruderService();

  List<dynamic> images = [];

  bool loading = true;

  String? error;


  // =========================================================
  // LOAD INTRUDERS
  // =========================================================

  @override
  void initState() {

    super.initState();

    loadIntruders();
  }


  Future<void> loadIntruders() async {

    try {

      setState(() {

        loading = true;

        error = null;
      });

      final result =
          await _intruderService.getIntruders();

      if (!mounted) return;

      setState(() {

        images = result;

        loading = false;
      });

    } catch (e) {

      debugPrint(
        "Intruder gallery error: $e",
      );

      if (!mounted) return;

      setState(() {

        loading = false;

        error = e.toString();
      });
    }
  }


  // =========================================================
  // FORMAT DATE AND TIME
  // =========================================================

  String formatDate(dynamic value) {

    if (value == null ||
        value.toString().isEmpty) {

      return "Date unavailable";
    }

    try {

      final date =
          DateTime.parse(
        value.toString(),
      ).toLocal();

      return
          "${date.day.toString().padLeft(2, '0')}/"
          "${date.month.toString().padLeft(2, '0')}/"
          "${date.year}";

    } catch (e) {

      return value.toString();
    }
  }


  String formatTime(dynamic value) {

    if (value == null ||
        value.toString().isEmpty) {

      return "Time unavailable";
    }

    try {

      final date =
          DateTime.parse(
        value.toString(),
      ).toLocal();

      final hour =
          date.hour == 0
              ? 12
              : date.hour > 12
                  ? date.hour - 12
                  : date.hour;

      final minute =
          date.minute
              .toString()
              .padLeft(
                2,
                '0',
              );

      final period =
          date.hour >= 12
              ? "PM"
              : "AM";

      return
          "$hour:$minute $period";

    } catch (e) {

      return value.toString();
    }
  }


  // =========================================================
  // OPEN GOOGLE MAPS
  // =========================================================

  Future<void> openLocation(
    String mapsUrl,
  ) async {

    try {

      final Uri url =
          Uri.parse(
        mapsUrl,
      );

      final launched =
          await launchUrl(
        url,
        mode:
            LaunchMode.externalApplication,
      );

      if (!launched) {

        if (!mounted) return;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          const SnackBar(
            content:
                Text(
              "Unable to open Google Maps",
            ),
          ),
        );
      }

    } catch (e) {

      debugPrint(
        "Open maps error: $e",
      );

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content:
              Text(
            "Invalid location link",
          ),
        ),
      );
    }
  }


  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(
    BuildContext context,
  ) {

    return Scaffold(

      appBar: AppBar(

        title: const Text(
          "Intruder Gallery",
        ),

        actions: [

          IconButton(

            onPressed:
                loadIntruders,

            icon:
                const Icon(
              Icons.refresh,
            ),
          ),
        ],
      ),


      body: loading

          // =================================================
          // LOADING
          // =================================================

          ? const Center(

              child:
                  CircularProgressIndicator(),
            )


          // =================================================
          // ERROR
          // =================================================

          : error != null

              ? Center(

                  child: Padding(

                    padding:
                        const EdgeInsets.all(
                      20,
                    ),

                    child: Column(

                      mainAxisAlignment:
                          MainAxisAlignment.center,

                      children: [

                        const Icon(
                          Icons.error_outline,
                          size: 70,
                          color: Colors.red,
                        ),

                        const SizedBox(
                          height: 20,
                        ),

                        Text(
                          error!,
                          textAlign:
                              TextAlign.center,
                        ),

                        const SizedBox(
                          height: 20,
                        ),

                        ElevatedButton(

                          onPressed:
                              loadIntruders,

                          child:
                              const Text(
                            "Retry",
                          ),
                        ),
                      ],
                    ),
                  ),
                )


              // =================================================
              // NO IMAGES
              // =================================================

              : images.isEmpty

                  ? const Center(

                      child: Column(

                        mainAxisAlignment:
                            MainAxisAlignment.center,

                        children: [

                          Icon(
                            Icons
                                .photo_library_outlined,
                            size: 80,
                            color: Colors.grey,
                          ),

                          SizedBox(
                            height: 20,
                          ),

                          Text(
                            "No intruders detected",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          SizedBox(
                            height: 8,
                          ),

                          Text(
                            "Captured intruder images will appear here.",
                            textAlign:
                                TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    )


                  // =================================================
                  // IMAGE GRID
                  // =================================================

                  : GridView.builder(

                      padding:
                          const EdgeInsets.all(
                        12,
                      ),

                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(

                        crossAxisCount: 2,

                        crossAxisSpacing: 10,

                        mainAxisSpacing: 10,

                        childAspectRatio:
                            0.68,
                      ),

                      itemCount:
                          images.length,

                      itemBuilder:
                          (
                        context,
                        index,
                      ) {

                        final image =
                            images[index];

                        // ------------------------------------------------
                        // IMAGE URL
                        // ------------------------------------------------

                        final String imageUrl =
                            "${EndPoints.baseUrl}${image["url"]}";

                        // ------------------------------------------------
                        // MESSAGE
                        // ------------------------------------------------

                        final String message =
                            image["message"]
                                    ?.toString()
                                    .isNotEmpty ==
                                true
                            ? image["message"]
                                .toString()
                            : "Unknown Person";

                        // ------------------------------------------------
                        // LOCATION
                        // ------------------------------------------------

                        final latitude =
                            image["latitude"];

                        final longitude =
                            image["longitude"];

                        final String? mapsUrl =
                            image["maps_url"]
                                    ?.toString();

                        // ------------------------------------------------
                        // DATE / TIME
                        // ------------------------------------------------

                        final detectedAt =
                            image["detected_at"];

                        final String date =
                            formatDate(
                          detectedAt,
                        );

                        final String time =
                            formatTime(
                          detectedAt,
                        );

                        return Card(

                          elevation: 4,

                          clipBehavior:
                              Clip.antiAlias,

                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(
                              15,
                            ),
                          ),

                          child:
                              Column(

                            crossAxisAlignment:
                                CrossAxisAlignment.start,

                            children: [

                              // =================================================
                              // IMAGE
                              // =================================================

                              Expanded(

                                flex: 5,

                                child:
                                    GestureDetector(

                                  onTap: () {

                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            FullScreenImage(
                                          imageUrl:
                                              imageUrl,
                                        ),
                                      ),
                                    );
                                  },

                                  child:
                                      Stack(

                                    fit:
                                        StackFit.expand,

                                    children: [

                                      Image.network(

                                        imageUrl,

                                        fit:
                                            BoxFit.cover,

                                        loadingBuilder:
                                            (
                                          context,
                                          child,
                                          progress,
                                        ) {

                                          if (progress ==
                                              null) {

                                            return child;
                                          }

                                          return const Center(
                                            child:
                                                CircularProgressIndicator(),
                                          );
                                        },

                                        errorBuilder:
                                            (
                                          context,
                                          error,
                                          stackTrace,
                                        ) {

                                          return const Center(
                                            child:
                                                Icon(
                                              Icons
                                                  .broken_image,
                                              size:
                                                  50,
                                              color:
                                                  Colors.grey,
                                            ),
                                          );
                                        },
                                      ),

                                      // -----------------------------------------
                                      // UNKNOWN PERSON BADGE
                                      // -----------------------------------------

                                      Positioned(

                                        top: 8,

                                        left: 8,

                                        child:
                                            Container(

                                          padding:
                                              const EdgeInsets.symmetric(
                                            horizontal:
                                                8,
                                            vertical:
                                                5,
                                          ),

                                          decoration:
                                              BoxDecoration(

                                            color:
                                                Colors.red.withOpacity(
                                              0.9,
                                            ),

                                            borderRadius:
                                                BorderRadius.circular(
                                              20,
                                            ),
                                          ),

                                          child:
                                              Row(

                                            mainAxisSize:
                                                MainAxisSize.min,

                                            children: [

                                              const Icon(
                                                Icons.warning_amber_rounded,
                                                color:
                                                    Colors.white,
                                                size:
                                                    15,
                                              ),

                                              const SizedBox(
                                                width:
                                                    4,
                                              ),

                                              Text(
                                                message,
                                                style:
                                                    const TextStyle(
                                                  color:
                                                      Colors.white,
                                                  fontSize:
                                                      11,
                                                  fontWeight:
                                                      FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),


                              // =================================================
                              // INFORMATION
                              // =================================================

                              Expanded(

                                flex: 4,

                                child:
                                    Padding(

                                  padding:
                                      const EdgeInsets.all(
                                    10,
                                  ),

                                  child:
                                      Column(

                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [

                                      // -----------------------------------------
                                      // DATE
                                      // -----------------------------------------

                                      Row(

                                        children: [

                                          const Icon(
                                            Icons.calendar_today,
                                            size:
                                                15,
                                          ),

                                          const SizedBox(
                                            width:
                                                6,
                                          ),

                                          Expanded(

                                            child:
                                                Text(
                                              date,
                                              maxLines:
                                                  1,
                                              overflow:
                                                  TextOverflow.ellipsis,
                                              style:
                                                  const TextStyle(
                                                fontSize:
                                                    12,
                                                fontWeight:
                                                    FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),


                                      const SizedBox(
                                        height:
                                            6,
                                      ),


                                      // -----------------------------------------
                                      // TIME
                                      // -----------------------------------------

                                      Row(

                                        children: [

                                          const Icon(
                                            Icons.access_time,
                                            size:
                                                15,
                                          ),

                                          const SizedBox(
                                            width:
                                                6,
                                          ),

                                          Expanded(

                                            child:
                                                Text(
                                              time,
                                              maxLines:
                                                  1,
                                              overflow:
                                                  TextOverflow.ellipsis,
                                              style:
                                                  const TextStyle(
                                                fontSize:
                                                    12,
                                                fontWeight:
                                                    FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),


                                      const SizedBox(
                                        height:
                                            6,
                                      ),


                                      // -----------------------------------------
                                      // LOCATION
                                      // -----------------------------------------

                                      if (latitude != null &&
                                          longitude != null)

                                        Row(

                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,

                                          children: [

                                            const Icon(
                                              Icons.location_on,
                                              size:
                                                  16,
                                              color:
                                                  Colors.red,
                                            ),

                                            const SizedBox(
                                              width:
                                                  5,
                                            ),

                                            Expanded(

                                              child:
                                                  Text(

                                                "${double.tryParse(latitude.toString())?.toStringAsFixed(4) ?? latitude}, "
                                                "${double.tryParse(longitude.toString())?.toStringAsFixed(4) ?? longitude}",

                                                maxLines:
                                                    2,

                                                overflow:
                                                    TextOverflow.ellipsis,

                                                style:
                                                    const TextStyle(
                                                  fontSize:
                                                      11,
                                                ),
                                              ),
                                            ),
                                          ],
                                        )

                                      else

                                        const Row(

                                          children: [

                                            Icon(
                                              Icons.location_off,
                                              size:
                                                  16,
                                              color:
                                                  Colors.grey,
                                            ),

                                            SizedBox(
                                              width:
                                                  5,
                                            ),

                                            Expanded(

                                              child:
                                                  Text(
                                                "Location unavailable",
                                                style:
                                                    TextStyle(
                                                  fontSize:
                                                      11,
                                                  color:
                                                      Colors.grey,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),


                                      const Spacer(),


                                      // =================================================
                                      // VIEW LOCATION BUTTON
                                      // =================================================

                                      if (mapsUrl != null &&
                                          mapsUrl.isNotEmpty)

                                        SizedBox(

                                          width:
                                              double.infinity,

                                          height:
                                              32,

                                          child:
                                              ElevatedButton.icon(

                                            onPressed:
                                                () {

                                              openLocation(
                                                mapsUrl,
                                              );
                                            },

                                            icon:
                                                const Icon(
                                              Icons.map,
                                              size:
                                                  15,
                                            ),

                                            label:
                                                const Text(
                                              "View Location",
                                              style:
                                                  TextStyle(
                                                fontSize:
                                                    11,
                                              ),
                                            ),

                                            style:
                                                ElevatedButton.styleFrom(
                                              padding:
                                                  EdgeInsets.zero,
                                              shape:
                                                  RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  8,
                                                ),
                                              ),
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
                      },
                    ),
    );
  }
}


// =============================================================
// FULL SCREEN IMAGE
// =============================================================

class FullScreenImage
    extends StatelessWidget {

  final String imageUrl;

  const FullScreenImage({
    super.key,
    required this.imageUrl,
  });


  @override
  Widget build(
    BuildContext context,
  ) {

    return Scaffold(

      backgroundColor:
          Colors.black,

      appBar:
          AppBar(
        backgroundColor:
            Colors.black,
      ),

      body:
          Center(

        child:
            InteractiveViewer(

          child:
              Image.network(
            imageUrl,
            fit:
                BoxFit.contain,
          ),
        ),
      ),
    );
  }
}