/* ------------------------------------------------------------------
   sentinelaHERMES.asl  -  ChonBot (Raspberry + Arduino)

   Ponte entre o agente de hardware local e a rede. Recebe pedidos de
   aviso do sentinelaARGO por mensagem interna e os envia ao explorador
   atraves do gateway ContextNet.

   Na ChonIDE, a arquitetura é 'Communicator'.
   ------------------------------------------------------------------ */

myUUID("11111111-1111-1111-1111-111111111111").
exploradorUUID("22222222-2222-2222-2222-222222222222").
gateway("192.168.0.113",5500).

!connect.

+!connect <-
    ?gateway(Server,Port);
    ?myUUID(ID);
    .hermes.configureContextNetConnection("local",Server,Port,ID);
    .hermes.connect("local");
    .print("SENTINELA CONECTADA").

-!connect[error(E), error_msg(M)] <-
    .print("FALHA NA CONEXAO: ", E, " | ", M).

/* ---------- saida: local -> rede ---------- */

+!avisar(Msg) <-
    ?exploradorUUID(E);
    .print("ENVIANDO ALERTA: ", Msg);
    .hermes.sendOut(E, achieve, alerta(Msg)).

-!avisar(Msg)[error(E), error_msg(M)] <-
    .print("FALHA AO AVISAR ", Msg, ": ", E, " | ", M).

/* ---------- entrada: rede -> local ---------- */

+!confirmacao(Estado)[source(S)] <-
    .send(sentinelaARGO, achieve, confirmado(Estado)).