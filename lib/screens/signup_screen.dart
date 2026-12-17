import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordControler = TextEditingController();

  String _errorTextNama = '';
  String _errorTextUsername = '';
  String _errorTextPassword = '';

  bool _obscurePassword = true;

  // TODO: 1. Membuat fungsi SignUp
  void _signUp() async {
    setState(() {
      _errorTextNama = ''; 
      _errorTextUsername = '';
      _errorTextPassword = '';
    });

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String name = _nameController.text;
    String username = _usernameController.text;
    String password = _passwordControler.text;

    if(name.isEmpty && username.isEmpty && password.isEmpty){
      setState(() {
        _errorTextNama = 'Nama pengguna harus di isi.';
        _errorTextUsername = 'Username harus di isi.';
        _errorTextPassword = 'Password harus di isi';
      });
      return;
    } else if(name.isEmpty && username.isEmpty && !password.isEmpty){
      setState(() {
        _errorTextNama = 'Nama pengguna harus di isi.';
        _errorTextUsername = 'Username harus di isi.';
      });
      return;
    } else if(!name.isEmpty && username.isEmpty && password.isEmpty){
      setState(() {
        _errorTextUsername = 'Username harus di isi.';
        _errorTextPassword = 'Password harus di isi';
      });
      return;
    } else if(name.isEmpty && !username.isEmpty && password.isEmpty){
      setState(() {
        _errorTextNama = 'Nama pengguna harus di isi.';
        _errorTextPassword = 'Password harus di isi';
      });
      return;
    }

    if(name.isEmpty){
      setState(() {
        _errorTextNama = 'Nama harus di isi.';
      });
      return;
    }

    if(username.isEmpty){
      setState(() {
        _errorTextUsername = 'Username harus di isi.';
      });
      return;
    } else if(username.contains(RegExp(r'\s'))){
      setState(() {
        _errorTextUsername = 'Username tidak boleh ada spasi.';
      });
    }

    if(password.isEmpty){
      setState(() {
        _errorTextPassword = 'Password harus di isi.';
      });
      return;
    } else if(password.length < 8){ 
      setState(() {
        _errorTextPassword = 'Panjang password harus minimal 8 karakter.';
      });
      return;
    } else if(!password.contains(RegExp(r'[A-Z]')) || !password.contains(RegExp(r'[a-z]'))){ 
      setState(() {
        _errorTextPassword = 'Password harus mengandung karakter alfabet dan setidak nya 1 huruf besar.';
      });
      return;
    } else if(!password.contains(RegExp(r'[0-9]'))){ 
      setState(() {
        _errorTextPassword = 'Password harus mengandung angka.';
      });
      return;
    } else if(password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))){ 
      setState(() {
        _errorTextPassword = 'Password tidak boleh mangandung simbol karakter.';
      });
      return;
    } else if(password.contains(RegExp(r'\s'))){
      setState(() {
        _errorTextPassword = 'Password tidak boleh ada spasi.';
      });
    }

    // Menyiapkan encrypter untuk mengekripsi data
    final encrypt.Key key = encrypt.Key.fromLength(32);
    final iv = encrypt.IV.fromLength(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    
    // Mengenkripsi data
    final encryptedFullName = encrypter.encrypt(name, iv: iv);
    final encryptedUsername = encrypter.encrypt(username, iv: iv);
    final encryptedPassword = encrypter.encrypt(password, iv: iv);

    // Simpan data pengguna di SharedPreferences
    prefs.setString('fullname', encryptedFullName.base64);
    prefs.setString('username', encryptedUsername.base64);
    prefs.setString('password', encryptedPassword.base64);
    prefs.setString('key', key.base64);
    prefs.setString('iv', iv.base64);

    // Buat Navigasi ke SignInScreen
    Navigator.pushReplacementNamed(context, '/signin');
  }

  // TODO: 2. Membuat fungsi dispose
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign Up')
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Form(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Nama Lengkap',
                      errorText: _errorTextNama.isNotEmpty ? _errorTextNama : null,
                      border: OutlineInputBorder(),
                      errorMaxLines: 2,
                    )
                  ),
                  SizedBox(height: 20),
                  TextFormField(
                    controller: _usernameController,
                    decoration: InputDecoration(
                      labelText: 'Username',
                      errorText: _errorTextUsername.isNotEmpty ? _errorTextUsername : null,
                      border: OutlineInputBorder(),
                      errorMaxLines: 2,
                    )
                  ),
                  SizedBox(height: 20),
                  TextFormField(
                    controller: _passwordControler,
                    decoration: InputDecoration(
                      labelText: 'Kata Sandi',
                      errorText: _errorTextPassword.isNotEmpty ? _errorTextPassword : null,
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
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _signUp();
                      });
                    }, 
                    child: Text('Sign Up')
                  ),
                  RichText(
                    text: TextSpan(
                      text: 'Sudah punya akun?',
                      style: TextStyle(fontSize: 16, color: Colors.deepPurple),
                      children: <TextSpan>[
                        TextSpan(
                          text: ' Masuk di sini.',
                          style: TextStyle(
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                            fontSize: 16
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              Navigator.pushNamed(context, '/signin');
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
      ),
    );
  }
}