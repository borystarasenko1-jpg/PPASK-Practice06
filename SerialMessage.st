PROGRAM SerialMessage
VAR
    (* Значення від датчиків (програмна модель), варіант 2 *)
    sensorLevel     : REAL := 75.5;     (* рівень, % *)
    sensorPressure  : REAL := 2.4;      (* тиск, бар *)

    (* Формування повідомлення *)
    levelStr        : STRING(20);
    pressureStr     : STRING(20);
    outMessage      : STRING(80);       (* LEVEL=75.5;PRESSURE=2.4<CR><LF> *)

    (* Розбір повідомлення *)
    inMessage       : STRING(80);
    posSemicolon    : INT := 0;
    msgLen          : INT := 0;
    parsedLevel     : REAL := 0.0;
    parsedPressure  : REAL := 0.0;
    messageValid    : BOOL := FALSE;

    (* Таймер циклічного оновлення *)
    updateTimer     : TON1s;
END_VAR

(* ПР 6, варіант 2: формат LEVEL=XX.X;PRESSURE=XX.X *)

updateTimer(NOT updateTimer.Q, 2);       (* імпульс кожні 2 секунди *)

IF updateTimer.Q THEN

    (* --- 1. Формування повідомлення --- *)
    levelStr    := ANY_TO_STRING(sensorLevel);
    pressureStr := ANY_TO_STRING(sensorPressure);

    outMessage := CONCAT(CONCAT(CONCAT(CONCAT(
        'LEVEL=',
        levelStr),
        ';PRESSURE='),
        pressureStr),
        '$R$N');

    (* --- 2. Розбір отриманого повідомлення --- *)
    (* У моделі "отримане" повідомлення дорівнює сформованому *)
    inMessage    := outMessage;
    msgLen       := LEN(inMessage);
    posSemicolon := FIND(inMessage, ';');

    messageValid := (posSemicolon > 7) AND (msgLen > posSemicolon + 10);

    IF messageValid THEN
        (* MID(рядок, довжина, початкова позиція) *)
        (* значення рівня стоїть після "LEVEL=" (6 символів) і до ";" *)
        parsedLevel    := ANY_TO_REAL(MID(inMessage, posSemicolon - 7, 7));
        (* значення тиску стоїть після ";PRESSURE=" (10 символів) і до CR LF *)
        parsedPressure := ANY_TO_REAL(MID(inMessage, msgLen - posSemicolon - 11, posSemicolon + 10));
    END_IF;

END_IF;
