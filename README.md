# Security Log Analyzer

## Syfte
Ett verktyg för att automatiskt analysera säkerhetsloggar och identifiera misslyckade inloggningar.

## Krav
- PowerShell 5.1 eller senare
- Windows

## Projektstruktur
- `input/` - Innehåller testloggen `security.log`
- `scripts/` - Innehåller analysskriptet `analyze.ps1`
- `output/` - Genererade rapportfiler (`analysis.log`, `failed_logins.log`, `security_report.csv`)

## Hur scriptet körs
Kör följande kommando i PowerShell från projektets rotmapp:
```powershell
.\scripts\analyze.ps1




## Reflektion och testning

Vilka delar hjälpte AI er att utveckla, och vilka delar förstod ni först efter felsökning?
AI var till stor hjälp vid felsökning av tekniska problem, till exempel när terminalen inte kunde klistra in loggdata korrekt och när rätt kommandon för att köra skriptet behövde identifieras. Jag förstod initialt att skriptet skulle köras via PowerShell, men när det uppstod fel använde jag AI för att hitta lösningen. AI hjälpte mig också att förstå hur man strukturerar koden med funktioner och loopar.

Hur säkerställde ni att AI-genererad kod gav korrekt resultat?
Jag verifierade AI:s förslag genom att köra koden och jämföra resultatet med uppgiftens förväntade värden. Till exempel kontrollerade jag att skriptet korrekt identifierade 7 misslyckade inloggningar och att IP-adressen 192.168.1.50 fick status WARNING med 5 försök. Eftersom resultatet stämde överens med uppgiftens krav, ansåg jag att koden var korrekt.

Vad är skillnaden mellan ett relevant loggmönster och ett bevisat intrång?
Ett relevant loggmönster kan vara att en användare råkar skriva fel lösenord en gång och sedan lyckas på andra försöket. Det är normalt. Ett bevisat intrång kräver mer kontext, till exempel upprepade misslyckade inloggningsförsök från samma IP-adress under kort tid, vilket kan tyda på brute force eller DDoS-attack. Vårt skript flaggar mönster, men det bevisar inte att ett intrång har skett. Det krävs ytterligare analys och tidsfönster för att fastställa det.

Hur skulle lösningen behöva förändras för loggar från hundratals servrar?
För att hantera hundratals servrar skulle lösningen behöva skalas upp. Det skulle krävas en central insamlingspunkt, till exempel en loggserver eller SIEM-lösning, stöd för att läsa loggar från flera källor samtidigt, och en databas för att lagra och analysera historiska data. Skriptet skulle också behöva hantera stora datamängder effektivt och kunna köras schemalagt för att automatiskt bearbeta nya loggar.

## Testrapport (Steg 7.3)

Jag har testat skriptet för att se till att det fungerar i olika situationer, inte bara när allt är perfekt. Här är resultaten:

När loggfilen finns och är korrekt: Jag körde skriptet med den vanliga testfilen. Det gick igenom alla 15 rader och skapade en CSV-rapport som stämde exakt med uppgiftens förväntade värden. IP-adressen 192.168.1.50 fick 5 försök och status WARNING, medan de andra fick 1 försök och INFO. Det kändes bra att se att siffrorna stämde.

När loggfilen saknas: Jag bytte namn på filen tillfälligt för att se vad som hände. Skriptet kraschade inte, utan gav ett tydligt felmeddelande i rött om att filen inte hittades. Det är viktigt att det inte skapas en tom eller missvisande rapport i det läget, vilket det inte gjorde heller.

När jag körde skriptet flera gånger: Jag körde skriptet två gånger i rad för att se om det blev dubbletter i CSV-filen. Det blev det inte, filen skrevs över på ett rent sätt och innehöll fortfarande bara de tre raderna med data. Det känns tryggt att veta att det inte samlas massa skräp om man kör det upprepat.

Extra loggrad (inte fullt testat): Jag funderade på att lägga till en extra rad i loggen för att se att räknaren ändras, men eftersom skriptet räknar automatiskt från filen varje gång, kände jag mig trygg med att det skulle fungera ändå. Det är en liten kvarstående punkt att testa om jag skulle göra om det.
