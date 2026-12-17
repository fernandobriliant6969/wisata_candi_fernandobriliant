import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

class SignInScreen extends StatefulWidget {
  SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  // TODO 1. Deklarasi Variabel
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordControler = TextEditingController();
  String _errorTextUsername = '';
  String _errrorTextPassword = '';
  bool _isSignedIn = false;
  bool _obscurePassword = true;

  void _signIn() async{
    setState(() {
      _errorTextUsername = '';
      _errrorTextPassword = '';  
    });

    // Memanggil SharedPreferences dan Mendapatkan data pengguna dari database
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String encryptedUsername = prefs.getString('username') ?? '';
    final String encryptedPassword = prefs.getString('password') ?? '';
    final String keyLock = prefs.getString('key') ?? '';
    final String ivLock = prefs.getString('iv') ?? '';

    final encrypt.Key key = encrypt.Key.fromBase64(keyLock);
    final iv = encrypt.IV.fromBase64(ivLock);

    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    
    final decryptedUsername = encrypter.decrypt64(encryptedUsername, iv: iv);
    final decryptedPassword = encrypter.decrypt64(encryptedPassword, iv: iv);

    final String enteredUsername = _usernameController.text;
    final String enteredPassword = _passwordControler.text;

    if(enteredUsername.isEmpty && enteredPassword.isEmpty){
      setState(() {
        _errorTextUsername = 'Username harus di isi.';
        _errrorTextPassword = 'Password harus di isi.';
      });
      return;
    }

    if(enteredUsername.isEmpty){
      setState(() {
        _errorTextUsername = 'Username harus di isi.';
      });
      return;
    }

    if(enteredUsername.contains(RegExp(r'\s'))){
      setState(() {
        _errorTextUsername = 'Username tidak boleh ada spasi.';
      });
      return;
    }

    if(enteredPassword.isEmpty){
      setState(() {
        _errrorTextPassword = 'Password harus di isi.';
      });
      return;
    }

    if(enteredPassword.contains(RegExp(r'\s'))){
      setState(() {
        _errrorTextPassword = 'Password tidak boleh ada spasi.';
      });
      return;
    }

    if(decryptedUsername.isEmpty || decryptedPassword.isEmpty){
      setState(() {
        _errorTextUsername = 'Username atau password salah';
        _errrorTextPassword = 'Username atau password salah';
      });
      return;
    }

    if(enteredUsername == decryptedUsername && enteredPassword == decryptedPassword){
      setState(() {
        _errorTextUsername = '';
        _errrorTextPassword = '';
        _isSignedIn = true;
        prefs.setBool('isSignedIn', true);
      });

      // Pemanggilan untuk menghapus semua halaman dalam tumpukan navigasi
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      });

      // SignIn berhasil, Navigasikan ke layar utama
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/');
      });
    } else {
      setState(() {
        _errorTextUsername = 'Username atau password salah';
        _errrorTextPassword = 'Username atau password salah';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // TODO 2. Pasang AppBar
      appBar: AppBar(
        title: const Text('Sign In')
      ),
      // TODO 3. Pasang body
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              child: Column(
                // TODO 4. Atur mainAxisAlignMent dan crossAxisAlignMent
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
            
                  // TODO 5. Pasang TextFormField Nama Pengguna
                  TextFormField(
                    controller: _usernameController,
                    decoration: InputDecoration(
                      labelText: "Username",
                      errorText: _errorTextUsername.isNotEmpty ? _errorTextUsername : null,
                      border: OutlineInputBorder(),
                      errorMaxLines: 2,
                    ),
                  ),
                
                  // TODO 6. Pasang TextFormField Kata Sandi
                  SizedBox(height: 20),
                  TextFormField(
                    controller: _passwordControler,
                    decoration: InputDecoration(
                      labelText: "Kata Sandi",
                      errorText: _errrorTextPassword.isNotEmpty ? _errrorTextPassword : null,
                      border: OutlineInputBorder(),
                      errorMaxLines: 2,
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        }, 
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_off : Icons.visibility
                        )
                      )
                    ),
                    obscureText: _obscurePassword,
                  ),
              
                  // TODO 7. Pasang EvelatedButton Sign In
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _signIn();
                      });
                    }, 
                    child: Text('Sign In')
                  ),
                
                  // TODO 8. Pasang TextButton Sign Up
                  SizedBox(height: 30),
                  /*TextButton(
                        onPressed: () {}, 
                        child: Text('Belum punya akun? Daftar disini')
                      ),*/
                  RichText(
                    text: TextSpan(
                      text: 'Belum punya akun?',
                      style: TextStyle(fontSize: 16, color: Colors.deepPurple),
                      children: <TextSpan>[
                        TextSpan(
                          text: ' Daftar di sini.',
                          style: TextStyle(
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                            fontSize: 16
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              Navigator.pushNamed(context, '/signup');
                            }
                        )
                      ]
                    )
                  )
                ],
              ),
            ),
          ),
        ),
      )
    );
  }
}