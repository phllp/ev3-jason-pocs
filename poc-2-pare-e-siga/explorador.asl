/* ------------------------------------------------------------------
   explorador.asl  -  LEGO Mindstorms EV3 / chonos-ev3

   Robo explorador que combina os tres grupos de dispositivos do
   conjunto basico: locomocao, sensoriamento e um atuador auxiliar.

   Montagem: dois motores grandes nas saidas A e B (locomocao), um motor
   medio na saida C (braco mecanico, com uma placa de duas faces -
   vermelha e verde), sensor ultrassonico e sensor de cor em quaisquer
   entradas. As portas dos sensores nao importam: a descoberta e feita
   pelo identificador de driver.

   Comportamento:
     explorando          anda para a frente, LED verde
     obstaculo proximo   para, gira sobre o eixo, retoma, LED ambar
     cor vermelha        para e gira o braco expondo a face PARE, LED vermelho
     cor verde           gira o braco de volta e retoma, LED verde
     demais cores        nenhuma reacao
   ------------------------------------------------------------------ */

/* ---------- configuracao ---------- */

/* Distancia, em centimetros, abaixo da qual ha obstaculo */
limiar(25).

/* Quanto recuar antes de girar, em milissegundos de marcha a re */
recuo(770).

/* Quanto tempo girar sobre o proprio eixo ao desviar, em milissegundos. */
giro(900).

/* Posicoes do braco, em pulsos do encoder (360 = uma volta). Sao
   absolutas e contadas a partir do toolReset feito na inicializacao,
   portanto a posicao em que o braco estiver ao iniciar e o SIGA. */
placaPare(180).
placaSiga(0).

/* Tempo para o braco completar o giro, em milissegundos. O toolTo nao
   bloqueia: ele ordena o movimento e devolve o controle de imediato.
   Sem esta espera, o robo voltaria a andar com a placa ainda girando. */
bracoMs(800).

!iniciar.

/* ---------- inicializacao ---------- */

+!iniciar <-
    .argo.port("ev3");
    .argo.limit(100);
    .argo.percepts(open);
    .wait(1500);
    !conferirMontagem.

-!iniciar[error(E), error_msg(M)] <-
    .print("FALHA NA INICIALIZACAO: ", E, " | ", M).


+!conferirMontagem : has(chassis) & has(ultrasonic) & has(color) <-
    .argo.act(toolReset);
    .print("montagem conferida; iniciando exploracao");
    !explorar.

+!conferirMontagem <-
    .print("ERRO: montagem incompleta. Confira o inventario no log de subida.");
    .print("Esperado: chassi (2 motores grandes), ultrassonico e sensor de cor.").

/* ---------- estados ----------

   O agente tem exatamente tres estados, representados por um unico
   valor em estado/1:

     explorando   andando para a frente
     desviando    executando a manobra de desvio
     parado       detido pela cor vermelha, aguardando o verde

   Usar um valor unico, e nao varias crencas independentes, evita o erro
   de dois planos se tornarem elegiveis ao mesmo tempo - por exemplo, a
   reacao ao verde disparar no meio de um desvio e mandar o robo seguir
   em frente enquanto ele ainda gira. */

+!explorar <-
    +estado(explorando);
    .argo.act(led(green));
    .argo.act(goAhead).

/* ---------- obstaculo ----------

   distance/1 e emitida a cada ciclo de percepcao, entao o evento ocorre
   de forma continua enquanto o agente explora. O contexto garante que a
   manobra so comece a partir do estado explorando; durante o desvio o
   estado e outro, e as leituras que chegarem sao descartadas por falta
   de plano aplicavel. */

+distance(D) : estado(explorando) & limiar(L) & D < L <-
    -estado(explorando);
    +estado(desviando);
    .argo.act(stop);
    .argo.act(led(amber));
    .print("obstaculo a ", D, " cm; recuando e desviando");
    .argo.act(goBack);
    ?recuo(R);
    .wait(R);
    .argo.act(stop);
    .argo.act(goRight);
    ?giro(T);
    .wait(T);
    .argo.act(stop);
    -estado(desviando);
    !explorar.

/* ---------- cores ----------

   color/1 é uma percepcao discreta: o evento so ocorre quando a cor
   muda. Enquanto o robo permanece diante do mesmo cartao vermelho nao ha
   novo evento, e e por isso que o agente pode simplesmente aguardar o
   verde sem precisar reconfirmar nada.

   Nenhum plano para as demais cores: sem plano relevante, o evento e
   descartado, que e exatamente o comportamento especificado. */

+color(red) : estado(explorando) <-
    -estado(explorando);
    +estado(parado);
    .argo.act(stop);
    .argo.act(led(red));
    ?placaPare(P);
    .argo.act(toolTo(P));
    .print("vermelho: parado, placa PARE exposta").

+color(green) : estado(parado) <-
    ?placaSiga(P);
    .argo.act(toolTo(P));
    ?bracoMs(T);
    .wait(T);
    -estado(parado);
    .print("verde: retomando exploracao");
    !explorar.