import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:login/pages/home_page.dart';
import 'package:login/pages/cadastro_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.title});

  final String title;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formkey = GlobalKey<FormState>();

  final inputNome = TextEditingController();
  final _inputSenha = TextEditingController();

  void quandoGravaCliente() async {
    if (_formkey.currentState!.validate()) {
      var url = 'http://10.125.121.135:8081/API_MATH/usuarios/teste';

      var formData = FormData.fromMap({
        'nome': inputNome.text,
        'senha': _inputSenha.text,
      });

      try {
        Dio dio = Dio(
          BaseOptions(
            connectTimeout: Duration(seconds: 5),
            receiveTimeout: Duration(seconds: 5),
            validateStatus: (status) => status! < 500,
          ),
        );

        Response response = await dio.post(url, data: formData);

        if (response.statusCode == 200) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => HomePage(nome: inputNome.text),
            ),
          );
        } else {
          print('Erro: ${response.data['message']}');
        }
      } catch (e) {
        print('Erro na requisição: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      backgroundColor: Colors.indigo[50],
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Form(
              key: _formkey,
              child: Column(
                children: [
                  TextFormField(
                    controller: inputNome,
                    obscureText: false,
                    keyboardType: TextInputType.text,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Nome do Usuario',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'POE ALGO AE IRMAO';
                      }
                      // if (value.length < 10) {
                      //   return 'Precisa ter mais de 10 digitos';
                      // }
                      return null;
                    },
                  ),
                  SizedBox(height: 20),
                  TextFormField(
                    controller: _inputSenha,
                    obscureText: true,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Senha do Usuario',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'POE ALGO AE IRMAO';
                      }
                      // if (int.tryParse(value)! < 18) {
                      //   return 'tem de ser maior de 18';
                      // }
                      // if (int.tryParse(value)! > 30) {
                      //   return 'tem de ter MENOS DE 30 ANOS';
                      // }
                      return null;
                    },
                  ),
                  SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                      ),
                      onPressed: () {
                        quandoGravaCliente();
                      },
                      child: Text(
                        'ENTRAR',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => MyHomePage(title: ''),
                        ),
                      );
                    },
                    child: Text('Não tenho conta. Fazer Cadastro'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
