import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:login/models/chamadoModel.dart';
import 'package:login/shared/loading.dart';
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.nome});

  final String nome;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _formkey = GlobalKey<FormState>();

  final _inputNome = TextEditingController();
  final _inputLocal = TextEditingController();
  final _inputPrioridade = TextEditingController();
  final _inputTitulo = TextEditingController();
  final _inputDescricao = TextEditingController();

  late String dataFormatada;
  late String horaFormatada;

  String? statusSelecionado;
  String? prioridadeSelecionado;

  void quandoGravaCliente() async {
    if (_formkey.currentState!.validate()) {
      var url = 'http://10.125.121.135:8081/API_MATH/chamados';

      var formData = FormData.fromMap({
        'nome': widget.nome,
        'titulo': _inputTitulo.text,
        'descricao': _inputDescricao.text,
        'prioridade': prioridadeSelecionado,
        'local': _inputLocal.text,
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
          setState(() {
            consultaPosts();
            consultaPostsFechados();
          });
          _inputNome.clear();
          _inputLocal.clear();
          _inputDescricao.clear();
          _inputPrioridade.clear();
          _inputTitulo.clear();
          Navigator.pop(context);
        } else {
          print('Erro: ${response.data['message']}');
        }
      } catch (e) {
        print('Erro na requisição: $e');
      }
    }
  }

  void quandoAtualizaStatus(int codigo) async {
    var url = 'http://10.125.121.135:8081/API_MATH/chamados/$codigo';

    if (statusSelecionado != null) {
      try {
        var response = await Dio().put(
          url,
          data: {'status': statusSelecionado},
          options: Options(
            contentType: Headers.formUrlEncodedContentType,
            validateStatus: (status) {
              return status! < 500;
            },
          ),
        );

        if (response.statusCode == 202) {
          setState(() {
            consultaPosts();
            consultaPostsFechados();
          });
        } else {
          if (response.data is Map && response.data.containsKey('message')) {
            print('Erro: ${response.data['message']}');
          } else {
            print('Erro inesperado: ${response.data}');
          }
        }
      } catch (e) {
        if (e is DioException) {
          print('Mensagem: ${e.message}');
        } else {
          print('Erro desconhecido: $e');
        }
      }
    }
  }

  void quandoReabreChamado(int codigo) async {
    var url = 'http://10.125.121.135:8081/API_MATH/chamados/reabrir/$codigo';

    try {
      var response = await Dio().put(
        url,
        data: {'nome': widget.nome},
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          validateStatus: (status) {
            return status! < 500;
          },
        ),
      );

      if (response.statusCode == 202) {
        consultaPosts();
        consultaPostsFechados();
      } else {
        if (response.data is Map && response.data.containsKey('message')) {
          print('Erro: ${response.data['message']}');
        } else {
          print('Erro inesperado: ${response.data}');
        }
      }
    } catch (e) {
      if (e is DioException) {
        print('Mensagem: ${e.message}');
      } else {
        print('Erro desconhecido: $e');
      }
    }
  }

  void consultaPosts() async {
    try {
      Loading.show(context, mensagem: 'consultando Dados ...');

      listaPosts.clear();
      String url = 'http://10.125.121.135:8081/API_MATH/chamados';

      Dio dio = Dio(
        BaseOptions(
          connectTimeout: Duration(seconds: 20),
          receiveTimeout: Duration(seconds: 30),
          validateStatus: (status) {
            return status! < 500;
          },
        ),
      );

      Response response = await dio.get(url);

      var data = response.data;

      if (response.statusCode == 200) {
        setState(() {
          listaPosts =
              (data['chamados'] as List)
                  .map((post) => Chamadomodel.fromJson(post))
                  .toList();
        });
      }
      if (response.statusCode == 404) {
        listaPosts.clear();
        setState(() {});
      }
      Loading.hide();
    } catch (e) {
      Loading.hide();
      print(e);
    }
  }

  void consultaPostsFechados() async {
    try {
      Loading.show(context, mensagem: 'consultando Dados ...');

      listaPostsFechados.clear();
      String url = 'http://10.125.121.135:8081/API_MATH/chamados/fechados';

      Dio dio = Dio(
        BaseOptions(
          connectTimeout: Duration(seconds: 20),
          receiveTimeout: Duration(seconds: 30),
          validateStatus: (status) {
            return status! < 500;
          },
        ),
      );

      Response response = await dio.get(url);

      var data = response.data;

      if (response.statusCode == 200) {
        listaPostsFechados =
            (data['chamados'] as List)
                .map((post) => Chamadomodel.fromJson(post))
                .toList();
        setState(() {});
      }
      if (response.statusCode == 404) {
        listaPosts.clear();
        setState(() {});
      }
      Loading.hide();
    } catch (e) {
      Loading.hide();
      print(e);
    }
  }

  List<Chamadomodel> listaPosts = [];
  List<Chamadomodel> listaPostsFechados = [];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      consultaPosts();
      consultaPostsFechados();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.indigo[50],
        appBar: AppBar(
          title: Text('Chamados'),
          actions: [
            IconButton(
              icon: Icon(Icons.refresh),
              onPressed: () {
                consultaPosts();
                consultaPostsFechados();
              },
            ),
          ],
          bottom: TabBar(tabs: [Tab(text: 'Abertos'), Tab(text: 'Fechados')]),
        ),
        body: TabBarView(
          children: [
            Center(
              child: RefreshIndicator(
                onRefresh: () async => consultaPosts(),
                child: Center(
                  child:
                      listaPosts.isEmpty
                          ? Center(
                            child: Text(
                              'Nenhum chamado encontrado',
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.black54,
                              ),
                            ),
                          )
                          : ListView.separated(
                            itemCount: listaPosts.length,
                            itemBuilder: (context, index) {
                              var corPrioridadeAberto = Colors.green;
                              if (listaPosts[index].prioridade == 'BAIXA') {
                                corPrioridadeAberto = Colors.blue;
                              } else if (listaPosts[index].prioridade ==
                                  'NORMAL') {
                                corPrioridadeAberto = Colors.orange;
                              } else if (listaPosts[index].prioridade ==
                                  'ALTA') {
                                corPrioridadeAberto = Colors.red;
                              } else {
                                corPrioridadeAberto = Colors.purple;
                              }
                              DateTime dataHora = DateTime.parse(
                                listaPosts[index].datahora,
                              );
                              String apenasData = DateFormat(
                                'dd/MM/yyyy',
                              ).format(dataHora);
                              String apenasHora = DateFormat(
                                'HH:mm:ss',
                              ).format(dataHora);

                              return InkWell(
                                key: ValueKey(listaPosts[index].codigo),
                                onTap: () {
                                  int codigoChamado = listaPosts[index].codigo;
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: Row(
                                          spacing: 10,
                                          children: [
                                            Icon(
                                              Icons.error,
                                              color: Colors.green,
                                            ),
                                            Text(
                                              'Chamado $codigoChamado foi concluído?',
                                              style: TextStyle(
                                                color: Colors.green,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                        content: DropdownButtonFormField<
                                          String
                                        >(
                                          decoration: InputDecoration(
                                            labelText: 'Escolha uma opção',
                                            border: OutlineInputBorder(),
                                          ),
                                          items: [
                                            DropdownMenuItem(
                                              value: 'Concluído Com Sucesso',
                                              child: Text(
                                                'Concluído Com Sucesso',
                                              ),
                                            ),
                                            DropdownMenuItem(
                                              value: 'Concluído Sem Sucesso',
                                              child: Text(
                                                'Concluído Sem Sucesso',
                                              ),
                                            ),
                                          ],
                                          onChanged: (String? novoValor) {
                                            setState(() {
                                              statusSelecionado = novoValor;
                                            });
                                          },
                                        ),

                                        actions: [
                                          Center(
                                            child: TextButton(
                                              onPressed: () {
                                                if (statusSelecionado == null) {
                                                  return;
                                                }
                                                quandoAtualizaStatus(
                                                  codigoChamado,
                                                );
                                                Navigator.pop(context);
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    showCloseIcon: true,
                                                    backgroundColor:
                                                        Colors.green,
                                                    content: Text(
                                                      '${listaPosts[index].titulo} atualizado com sucesso!',
                                                    ),
                                                  ),
                                                );
                                                setState(() {
                                                  consultaPosts();
                                                });
                                              },
                                              child: const Text(
                                                'CONFIRMAR',
                                                style: TextStyle(
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                                child: ListTile(
                                  leading: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 57,
                                        height: 40,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: corPrioridadeAberto,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Text(
                                          listaPosts[index].prioridade,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                      Text(listaPosts[index].codigo.toString()),
                                    ],
                                  ),
                                  tileColor: Colors.indigo[50],
                                  title: Text(
                                    listaPosts[index].titulo,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(listaPosts[index].descricao),
                                      Text(
                                        'Local: ${listaPosts[index].local}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      Row(
                                        spacing: 5,
                                        children: [
                                          Text(
                                            "$apenasData   -",
                                            style: TextStyle(fontSize: 9),
                                          ),
                                          Text(
                                            apenasHora,
                                            style: TextStyle(fontSize: 9),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Reportado por:',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      Text(listaPosts[index].nome),
                                    ],
                                  ),
                                ),
                              );
                            },
                            separatorBuilder:
                                (context, index) =>
                                    Divider(color: Colors.grey, thickness: 1),
                          ),
                ),
              ),
            ),
            Center(
              child: RefreshIndicator(
                onRefresh: () async => consultaPostsFechados(),
                child: Center(
                  child:
                      listaPostsFechados.isEmpty
                          ? Center(
                            child: Text(
                              'Nenhum chamado encontrado',
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.black54,
                              ),
                            ),
                          )
                          : ListView.separated(
                            itemCount: listaPostsFechados.length,
                            itemBuilder: (context, index) {
                              var corStatus = Colors.black;
                              var corPrioridade = Colors.green;

                              if (listaPostsFechados[index].status ==
                                  'Concluído Com Sucesso') {
                                corStatus = const Color.fromARGB(
                                  255,
                                  55,
                                  146,
                                  58,
                                );
                              } else if (listaPostsFechados[index].status ==
                                  'Concluído Sem Sucesso') {
                                corStatus = Colors.red;
                              }

                              if (listaPostsFechados[index].prioridade ==
                                  'BAIXA') {
                                corPrioridade = Colors.blue;
                              } else if (listaPostsFechados[index].prioridade ==
                                  'NORMAL') {
                                corPrioridade = Colors.orange;
                              } else if (listaPostsFechados[index].prioridade ==
                                  'ALTA') {
                                corPrioridade = Colors.red;
                              } else {
                                corPrioridade = Colors.purple;
                              }

                              DateTime dataHora = DateTime.parse(
                                listaPostsFechados[index].datahora,
                              );
                              String apenasData = DateFormat(
                                'dd/MM/yyyy',
                              ).format(dataHora);
                              String apenasHora = DateFormat(
                                'HH:mm:ss',
                              ).format(dataHora);

                              return InkWell(
                                key: ValueKey(listaPostsFechados[index].codigo),
                                onTap: () {
                                  int codigoChamado =
                                      listaPostsFechados[index].codigo;
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: Row(
                                          spacing: 10,
                                          children: [
                                            Text(
                                              'Você deseja Reabrir o chamado $codigoChamado?',
                                              style: TextStyle(
                                                color: Colors.green,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                        content: Text(
                                          'Ao reabrir o chamado, ele voltará para a lista de chamados abertos.',
                                          style: TextStyle(fontSize: 14),
                                        ),

                                        actions: [
                                          Center(
                                            child: Row(
                                              spacing: 64,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.pop(context);
                                                    setState(() {
                                                      consultaPostsFechados();
                                                    });
                                                  },
                                                  child: const Text(
                                                    'CANCELAR',
                                                    style: TextStyle(
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                ),
                                                TextButton(
                                                  onPressed: () {
                                                    quandoReabreChamado(
                                                      codigoChamado,
                                                    );
                                                    Navigator.pop(context);
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        showCloseIcon: true,
                                                        backgroundColor:
                                                            Colors.green,
                                                        content: Text(
                                                          '${listaPostsFechados[index].titulo} atualizado com sucesso!',
                                                        ),
                                                      ),
                                                    );
                                                    setState(() {
                                                      consultaPosts();
                                                    });
                                                  },
                                                  child: const Text(
                                                    'CONFIRMAR',
                                                    style: TextStyle(
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                                child: ListTile(
                                  leading: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 57,
                                        height: 40,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: corPrioridade,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Text(
                                          listaPostsFechados[index].prioridade,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        listaPostsFechados[index].codigo
                                            .toString(),
                                      ),
                                    ],
                                  ),
                                  tileColor: Colors.indigo[50],
                                  title: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        listaPostsFechados[index].titulo,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      Text(
                                        listaPostsFechados[index].status,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                          color: corStatus,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(listaPostsFechados[index].descricao),
                                      Text(
                                        'Local: ${listaPostsFechados[index].local}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      Row(
                                        spacing: 5,
                                        children: [
                                          Text(
                                            "$apenasData   -",
                                            style: TextStyle(fontSize: 9),
                                          ),
                                          Text(
                                            apenasHora,
                                            style: TextStyle(fontSize: 9),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Fechado por:',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      Text(listaPostsFechados[index].nome),
                                    ],
                                  ),
                                ),
                              );
                            },
                            separatorBuilder:
                                (context, index) =>
                                    Divider(color: Colors.grey, thickness: 1),
                          ),
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return SingleChildScrollView(
                  child: AlertDialog(
                    title: Row(
                      spacing: 10,
                      children: [
                        Icon(Icons.error, color: Colors.green),
                        const Text(
                          'Adicionar Usuário',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Form(
                          key: _formkey,
                          child: Column(
                            children: [
                              TextFormField(
                                initialValue: widget.nome,
                                readOnly: true,
                                keyboardType: TextInputType.text,
                                decoration: InputDecoration(
                                  fillColor: Colors.grey[300],
                                  filled: true,
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'POE ALGO AE IRMAO';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 20),
                              TextFormField(
                                controller: _inputLocal,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(),
                                  labelText: 'Local do Chamado',
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'POE ALGO AE IRMAO';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 20),
                              DropdownButtonFormField<String>(
                                decoration: InputDecoration(
                                  labelText: 'Escolha uma prioridade',
                                  border: OutlineInputBorder(),
                                ),
                                items: [
                                  DropdownMenuItem(
                                    value: 'BAIXA',
                                    child: Text('Baixa'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'NORMAL',
                                    child: Text('Normal'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'ALTA',
                                    child: Text('Alta'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'URGENTE',
                                    child: Text('Urgente'),
                                  ),
                                ],
                                onChanged: (String? novoValor) {
                                  setState(() {
                                    prioridadeSelecionado = novoValor;
                                  });
                                },
                              ),

                              SizedBox(height: 20),
                              TextFormField(
                                controller: _inputTitulo,
                                obscureText: false,
                                keyboardType: TextInputType.text,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(),
                                  labelText: 'Titulo do Chamado',
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'POE ALGO AE IRMAO';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 20),
                              TextFormField(
                                controller: _inputDescricao,
                                obscureText: false,
                                keyboardType: TextInputType.text,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(),
                                  labelText: 'Descricao do Chamado',
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'POE ALGO AE IRMAO';
                                  }
                                  return null;
                                },
                              ),

                              SizedBox(height: 20),
                              Row(
                                spacing: 5,
                                children: [
                                  ElevatedButton(
                                    onPressed: () {
                                      _inputNome.clear();
                                      _inputLocal.clear();
                                      _inputDescricao.clear();
                                      _inputPrioridade.clear();
                                      _inputTitulo.clear();
                                      Navigator.pop(context);
                                    },
                                    child: Text('CANCELAR'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      if (_formkey.currentState!.validate()) {
                                        quandoGravaCliente();
                                      }
                                    },
                                    child: Text('CADASTRAR'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
          child: Icon(Icons.add),
        ),
      ),
    );
  }
}
