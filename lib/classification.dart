import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;


class Classification extends StatefulWidget {
  const Classification({super.key});

  @override
  State<Classification> createState() => _ClassificationState();
}

class _ClassificationState extends State<Classification> {
  Interpreter? interpreter;
  bool modelloaded = false;

  File? image;

  String result = "No Prediction";

  List<String> classes = [
    "acne",
    "eksim",
    "herpes",
    "panu",
    "rosacea"
  ];

  @override
  void initState() {
    super.initState();
    loadModel();
  }

  Future loadModel() async {


    try {

      interpreter = await Interpreter.fromAsset(
          'assets/image_classifier.tflite');

      print("Model Loaded Successfully");

      setState(() {
        modelloaded = true;
      });

    } catch (e) {
         print("The error is there $e");
    }
  }
  Future getImage(ImageSource source) async {

    if (!modelloaded) {
      print("Model still loading...");
      return;
    }

    final pickedImage = await ImagePicker().pickImage(source: source);

    if (pickedImage == null) return;

    final imageTemporary = File(pickedImage.path);

    setState(() {
      image = imageTemporary;
    });

    predictImage(imageTemporary);
  }

  Future predictImage(File file) async {

    if (interpreter == null) {
      print("Model not loaded yet");
      return;
    }

    final imageBytes = await file.readAsBytes();

    img.Image? originalImage = img.decodeImage(imageBytes);

    if (originalImage == null) {
      print("Image decode failed");
      return;
    }

    img.Image resizedImage =
    img.copyResize(originalImage, width: 224, height: 224);

    var input = List.generate(
        1,
            (index) => List.generate(
            224,
                (y) => List.generate(
                224,
                    (x) => List.generate(
                    3,
                        (c) => resizedImage.getPixel(x, y)[c] / 255.0))));

    var output = List.generate(1, (index) => List.filled(classes.length, 0.0));

    interpreter!.run(input, output);

    int predictedIndex = 0;
    double confidence = 0;

    for (int i = 0; i < classes.length; i++) {
      if (output[0][i] > confidence) {
        confidence = output[0][i];
        predictedIndex = i;
      }
    }

    setState(() {
      result =
      "${classes[predictedIndex]} \nConfidence: ${(confidence * 100).toStringAsFixed(2)}%";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Skin Disease Classification",style: TextStyle(color: Colors.white),),
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: Column(
          children: [
            const SizedBox(height: 40),

            Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blue, width: 2),
                borderRadius: BorderRadius.circular(20), // Corner radius
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: image != null
                    ? Image.file(
                  image!,
                  fit: BoxFit.cover,
                )
                    : Image.network(
                  "https://img.freepik.com/premium-vector/vector-illustration-people-suffers-from-skin-disease-flat-design-style_844724-5615.jpg",
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              result,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 30),

            CustomButton(
              title: "Pick Image From Gallery",
              icon: Icons.image,
              onClick: () => getImage(ImageSource.gallery),
            ),

            const SizedBox(height: 15),

            CustomButton(
              title: "Capture From Camera",
              icon: Icons.camera_alt,
              onClick: () => getImage(ImageSource.camera),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onClick;

  const CustomButton(
      {super.key,
        required this.title,
        required this.icon,
        required this.onClick});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 50,
      child: ElevatedButton(
        onPressed: onClick,
        style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}