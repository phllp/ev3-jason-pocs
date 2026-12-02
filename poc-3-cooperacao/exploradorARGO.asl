/* ------------------------------------------------------------------
   exploradorARGO.asl  -  LEGO Mindstorms EV3

   Explora o ambiente e reage a dois tipos de estimulo, com respostas
   deliberadamente DISTINTAS, para que se possa observar a qual deles o
   robo esta reagindo:

     obstaculo proprio  (sensor do EV3)       -> recua, desvia e segue
                                                 explorando
     alerta remoto      (sensor da sentinela) -> para e so retoma quando
                                                 a passagem liberar

   O segundo é a demonstracao de cooperacao: o robo para sem que o
   sensor dele detecte nada, agindo sobre informacão que só existe em
   outro dispositivo. Um observador externo distingue os dois casos pelo
   que o robo faz - manobra e segue, contra parada sustentada -, sem
   precisar inspecionar registro de execucao.
   ------------------------------------------------------------------ */

limiar(25).

/* Quanto recuar antes de girar, em milissegundos de marcha a re */
recuo(770).

/* Duracao do giro sobre o proprio eixo, em milissegundos. */
desvio(800).

!iniciar.

+!iniciar <-
    .argo.port("ev3");
    .argo.limit(100);
    .argo.percepts(open);
    .wait(1000);
    +explorando;
    .argo.act(goAhead);
    .print("EXPLORANDO").

/* ---------- obstaculo proprio: recua, desvia e segue ---------- */

+distance(D) : limiar(L) & D < L & explorando & not bloqueado & not desviando <-
    +desviando;
    .print("OBSTACULO PROPRIO a ", D, " cm - recuando e desviando");
    .argo.act(stop);
    .argo.act(goBack);
    ?recuo(R);
    .wait(R);
    .argo.act(stop);
    .argo.act(goRight);
    ?desvio(T);
    .wait(T);
    !seguirSePossivel;
    -desviando.

// Um alerta remoto pode chegar durante a manobra. Nesse caso o robo nao
// deve retomar o movimento ao fim dela.
+!seguirSePossivel : not bloqueado <- .argo.act(goAhead).
+!seguirSePossivel.

/* ---------- alerta remoto: para e espera ----------

   A ordem do corpo dos dois planos não é arbitraria. A ação sobre os
   motores é emitida PRIMEIRO, e a confirmação logo em seguida. O motivo
   é de medição: a confirmação é o instante T1 do protocolo de latencia,
   e tudo que viesse antes dela entraria no tempo de reação atribuído ao
   EV3. */

+!reagir(presenca(D)) <-
    +bloqueado;
    -explorando;
    .argo.act(stop);
    .send(exploradorHERMES, achieve, confirmar(parado));
    .print("ALERTA REMOTO: presenca a ", D, " cm na sentinela - PARADO").

+!reagir(livre) <-
    -bloqueado;
    +explorando;
    .argo.act(goAhead);
    .send(exploradorHERMES, achieve, confirmar(retomado));
    .print("PASSAGEM LIBERADA - RETOMANDO").