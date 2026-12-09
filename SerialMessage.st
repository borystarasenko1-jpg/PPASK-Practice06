PROGRAM SerialMessage
VAR
    sensorLevel     : REAL := 75.5;     (* рівень, % *)
    sensorPressure  : REAL := 2.4;      (* тиск, бар *)
    levelStr        : STRING(20);
    pressureStr     : STRING(20);
    outMessage      : STRING(80);       (* LEVEL=75.5;PRESSURE=2.4<CR><LF> *)
    inMessage       : STRING(80);       (* "отримане" повідомлення *)
    posSemicolon    : DINT;             (* позиція ; у рядку *)
    posCR           : DINT;             (* позиція CR у рядку *)
    parsedLevel     : REAL;
    parsedPressure  : REAL;
    messageValid    : BOOL;
    updateTimer     : TON1s;
END_VAR

updateTimer(NOT updateTimer.Q, 2);
IF updateTimer.Q THEN
    levelStr := ANY_TO_STRING(sensorLevel);
    pressureStr := ANY_TO_STRING(sensorPressure);
    outMessage := CONCAT(CONCAT(CONCAT(CONCAT('LEVEL=', levelStr), ';PRESSURE='), pressureStr), '$R$N');
    inMessage := outMessage;
    posSemicolon := STRINGFIND(inMessage, ';');
    posCR := STRINGFIND(inMessage, '$R');
    messageValid := (posSemicolon > 7) AND (posCR > posSemicolon + 10);
    IF messageValid THEN
        parsedLevel := ANY_TO_REAL(STRINGMID(inMessage, posSemicolon - 7, 6));
        parsedPressure := ANY_TO_REAL(STRINGMID(inMessage, posCR - posSemicolon - 10, posSemicolon + 9));
    END_IF;
END_IF;
