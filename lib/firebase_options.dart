// configuração do firebase (web); esses valores são públicos
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => web;

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAaMjjzcAdB5cxvpnJ7t-DXvEW17UbICHA',
    appId: '1:125443164368:web:c52e7ae894a7849cc236d5',
    messagingSenderId: '125443164368',
    projectId: 'equaliza-devweb',
    authDomain: 'equaliza-devweb.firebaseapp.com',
    storageBucket: 'equaliza-devweb.firebasestorage.app',
  );
}
