import 'dart:convert';

import 'media_file.dart';

/// SIMULADO: un píxel gris que hace de foto hasta tener la API.
MediaFile samplePhoto(String name) =>
    MediaFile(name: name, bytes: base64Decode(_grayPixel));

const _grayPixel =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGPYceQyAASH'
    'AlDCGjJMAAAAAElFTkSuQmCC';
