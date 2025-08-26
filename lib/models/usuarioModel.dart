class UsuarioModel {
  int codigo = 0;
  String nome = '';
  String email = '';
  String cargo = '';

  UsuarioModel();

  UsuarioModel.fromJson(Map<String, dynamic> json) {
    codigo = json['codigo'];
    nome = json['nome'];
    email = json['email'];
    cargo = json['cargo'];
  }
}
