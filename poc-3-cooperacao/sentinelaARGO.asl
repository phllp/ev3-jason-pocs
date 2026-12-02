/* ------------------------------------------------------------------
   sentinelaARGO.asl  -  ChonBot (Raspberry + Arduino)

   Vigia uma passagem com o sensor ultrassonico. Quando algo se aproxima,
   pede ao agente de comunicação que avise o explorador. Quando a
   passagem libera, avisa de novo.

   Só informa TRANSICOES (livre -> ocupado, ocupado -> livre), nunca cada
   leitura: o sensor produz uma percepção por ciclo, e reenviar todas
   inundaria a rede com mensagens identicas.

   Exige duas leituras consecutivas abaixo do limiar antes de declarar
   presença. O ultrassônico é ruidoso em ambiente aberto - medido no EV3,
   leituras sucessivas variaram de 106 a 239 cm com o robo em movimento
   uniforme. Reagir a primeira leitura causaria alertas fantasma.
   ------------------------------------------------------------------ */

porta(ttyACM0).
limiar(20).

!iniciar.

+!iniciar : porta(P) <-
    .argo.port(P);
    .argo.limit(100);
    .argo.percepts(open);
    .argo.act(stop);
    .argo.act(flashLightOff);
    .argo.act(buzzerOff);
    .print("SENTINELA ATIVA - vigiando a passagem").

/* ---------- livre -> ocupado ---------- */

// Segunda leitura baixa consecutiva: confirma a presenca.
+distance(D) : limiar(L) & D < L & suspeita & not ocupado <-
    -suspeita;
    +ocupado;
    .print("PRESENCA DETECTADA a ", D, " cm");
    .argo.act(flashLOn);
    .send(sentinelaHERMES, achieve, avisar(presenca(D))).

// Primeira leitura baixa: registra a suspeita sem avisar ainda.
+distance(D) : limiar(L) & D < L & not suspeita & not ocupado <-
    +suspeita.

/* ---------- ocupado -> livre ---------- */

+distance(D) : limiar(L) & D >= L & ocupado <-
    -ocupado;
    .print("PASSAGEM LIVRE");
    .argo.act(flashLightOff);
    .send(sentinelaHERMES, achieve, avisar(livre)).

// Leitura alta depois de uma unica leitura baixa: era ruido.
+distance(D) : limiar(L) & D >= L & suspeita <-
    -suspeita.

/* ---------- retorno do explorador ---------- */

+!confirmado(Estado) <-
    .print("EXPLORADOR CONFIRMOU: ", Estado).