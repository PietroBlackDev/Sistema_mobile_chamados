import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:login/pages/login_page.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _formkey = GlobalKey<FormState>();

  final _inputNome = TextEditingController();
  final _inputSenha = TextEditingController();
  final _inputEmail = TextEditingController();

  void quandoGravaCliente() async {
    if (_formkey.currentState!.validate()) {
      var url = 'http://10.125.121.135:8081/API_MATH/usuarios';

      var formData = FormData.fromMap({
        'nome': _inputNome.text,
        'senha': _inputSenha.text,
        'email': _inputEmail.text,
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

        if (response.statusCode == 201) {
          print('Dados inseridos com sucesso!');
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => LoginPage(title: '')));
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
      appBar: AppBar(title: Text('Cadastro')),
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
                    controller: _inputNome,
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
                    controller: _inputEmail,
                    obscureText: false,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Email do Usuario',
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
                        if (_formkey.currentState!.validate()) {
                          quandoGravaCliente();
                        }
                      },
                      child: Text(
                        'CADASTRAR',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => LoginPage(title: ''),
                        ),
                      );
                    },
                    child: Text('Já tenho conta. Fazer Login'),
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
