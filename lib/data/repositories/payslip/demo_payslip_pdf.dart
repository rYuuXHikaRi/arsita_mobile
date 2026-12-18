import 'dart:convert';
import 'dart:typed_data';

/// A tiny one-page PDF for demo mode and tests: the words "CONTOH SLIP GAJI"
/// and a line saying the data is fake. It holds no employee data.
///
/// Built by hand (no embedded fonts, no images) so it stays under 1 KB and the
/// system PDF renderer on Android 5.0 can open it.
Uint8List demoPayslipPdf() => base64Decode(_base64);

const String _base64 =
    'JVBERi0xLjQKMSAwIG9iago8PCAvVHlwZSAvQ2F0YWxvZyAvUGFnZXMgMiAwIFIgPj4KZW5k'
    'b2JqCjIgMCBvYmoKPDwgL1R5cGUgL1BhZ2VzIC9LaWRzIFszIDAgUl0gL0NvdW50IDEgPj4K'
    'ZW5kb2JqCjMgMCBvYmoKPDwgL1R5cGUgL1BhZ2UgL1BhcmVudCAyIDAgUiAvTWVkaWFCb3gg'
    'WzAgMCA1OTUgODQyXSAvQ29udGVudHMgNCAwIFIgL1Jlc291cmNlcyA8PCAvRm9udCA8PCAv'
    'RjEgNSAwIFIgPj4gPj4gPj4KZW5kb2JqCjQgMCBvYmoKPDwgL0xlbmd0aCAxNTIgPj4Kc3Ry'
    'ZWFtCkJUIC9GMSAyMCBUZiA3MiA3NjAgVGQgKENPTlRPSCBTTElQIEdBSkkpIFRqIEVUIEJU'
    'IC9GMSAxMiBUZiA3MiA3MzUgVGQgKERhdGEgcGFsc3UgdW50dWsgbW9kZSBkZW1vLiBCdWth'
    'biBzbGlwIGdhamkgc2ViZW5hcm55YS4pIFRqIEVUIDcyIDcyNSA0NTEgMSByZSBmCmVuZHN0'
    'cmVhbQplbmRvYmoKNSAwIG9iago8PCAvVHlwZSAvRm9udCAvU3VidHlwZSAvVHlwZTEgL0Jh'
    'c2VGb250IC9IZWx2ZXRpY2EgPj4KZW5kb2JqCnhyZWYKMCA2CjAwMDAwMDAwMDAgNjU1MzUg'
    'ZiAKMDAwMDAwMDAwOSAwMDAwMCBuIAowMDAwMDAwMDU4IDAwMDAwIG4gCjAwMDAwMDAxMTUg'
    'MDAwMDAgbiAKMDAwMDAwMDI0MSAwMDAwMCBuIAowMDAwMDAwNDQ0IDAwMDAwIG4gCnRyYWls'
    'ZXIKPDwgL1NpemUgNiAvUm9vdCAxIDAgUiA+PgpzdGFydHhyZWYKNTE0CiUlRU9GCg==';
