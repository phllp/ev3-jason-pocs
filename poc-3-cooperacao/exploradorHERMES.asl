/* ------------------------------------------------------------------
   exploradorHERMES.asl  -  LEGO Mindstorms EV3
   ------------------------------------------------------------------ */

myUUID("22222222-2222-2222-2222-222222222222").
sentinelaUUID("11111111-1111-1111-1111-111111111111").
gateway("192.168.0.113",5500).

!connect.

+!connect <-
    ?gateway(Server,Port);
    ?myUUID(ID);
    .hermes.configureContextNetConnection("local",Server,Port,ID);
    .hermes.connect("local");
    .print("EXPLORADOR CONECTADO").

-!connect[error(E), error_msg(M)] <-
    .print("FALHA NA CONEXAO: ", E, " | ", M).

/* ---------- entrada: rede -> local ---------- */

+!alerta(Msg)[source(S)] <-
    .print("ALERTA RECEBIDO: ", Msg);
    .send(exploradorARGO, achieve, reagir(Msg)).

/* ---------- saida: local -> rede ---------- */

+!confirmar(Estado) <-
    ?sentinelaUUID(U);
    .hermes.sendOut(U, achieve, confirmacao(Estado)).

-!confirmar(Estado)[error(E), error_msg(M)] <-
    .print("FALHA AO CONFIRMAR ", Estado, ": ", E, " | ", M).