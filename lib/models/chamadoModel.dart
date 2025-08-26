class Chamadomodel {
  int codigo = 0;
  String titulo = '';
  String nome = '';
  String descricao = '';
  String prioridade = '';
  String datahora = '';
  String local = '';
  String status = '';

  Chamadomodel();

  Chamadomodel.fromJson(Map<String, dynamic> json) {
    codigo = json['codigo'];
    titulo = json['titulo'];
    nome = json['nome'];
    descricao = json['descricao'];
    prioridade = json['prioridade'];
    datahora = json['datahora'];
    local = json['local'];
    status = json['status'];
  }
}
