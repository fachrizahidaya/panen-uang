// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';

// class FormImage extends StatefulWidget {
//   final String fieldName;
//   final Function onChange;
//   final bool required;
//   final bool? disabled;

//   const FormImage({
//     super.key,
//     required this.fieldName,
//     required this.onChange,
//     required this.required,
//     this.disabled,
//   });

//   @override
//   State<FormImage> createState() => _FormImageState();
// }

// class _FormImageState extends State<FormImage> {
//   String _imagePath = '';

//   void _pickImage() async {
//     if (widget.disabled == true) return;

//     final picker = ImagePicker();
//     final pickedFile = await picker.pickImage(source: ImageSource.gallery);
//     if (pickedFile != null) {
//       setState(() {
//         _imagePath = pickedFile.path;
//         widget.onChange(widget.fieldName, _imagePath);
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Upload Image',
//           style: TextStyle(
//             fontSize: 16,
//             color: widget.disabled == true ? Colors.grey : Colors.black,
//           ),
//         ),
//         const SizedBox(height: 12),
//         InkWell(
//           onTap: _pickImage,
//           child: Container(
//             height: 150,
//             width: double.infinity,
//             decoration: BoxDecoration(
//               color: Colors.grey[300],
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(
//                 color: Colors.grey[400]!,
//                 width: 1.5,
//               ),
//             ),
//             child: _imagePath.isEmpty
//                 ? const Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
//                       SizedBox(height: 8),
//                       Text(
//                         'Tap to upload image',
//                         style: TextStyle(color: Colors.grey),
//                       ),
//                     ],
//                   )
//                 : ClipRRect(
//                     borderRadius: BorderRadius.circular(8),
//                     child: Image.file(
//                       File(_imagePath),
//                       fit: BoxFit.cover,
//                       width: double.infinity,
//                       height: 150,
//                     ),
//                   ),
//           ),
//         ),
//         const SizedBox(height: 12),
//         if (widget.required && _imagePath.isEmpty)
//           const Text(
//             'Image is required',
//             style: TextStyle(color: Colors.red, fontSize: 14),
//           ),
//       ],
//     );
//   }
// }
