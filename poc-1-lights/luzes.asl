proxima(red,   green).
proxima(green, amber).
proxima(amber, red).

/* Primeira cor do ciclo. */
inicial(red).

/* Tempo entre trocas, em milissegundos. */
intervalo(2000).

!iniciar.

+!iniciar <-
    .argo.port("ev3");
    .argo.limit(500);
    .argo.percepts(open);
    .print("conectado ao firmware");
    .wait(1500);
    !conferirLeds.

-!iniciar[error(E), error_msg(M)] <-
    .print("FALHA NA INICIALIZACAO: ", E, " | ", M).

+!conferirLeds : has(led) <-
    ?inicial(C);
    .print("leds presentes; iniciando ciclo em ", C);
    !!alternar(C).

+!alternar(Cor) <-
    .argo.act(led(Cor));
    .print("led -> ", Cor);
    ?intervalo(T);
    .wait(T);
    ?proxima(Cor, Proxima);
    !!alternar(Proxima).