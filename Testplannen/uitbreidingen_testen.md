# Testplan

- Auteur(s): Renzo

## Netwerken 

### Test: Redundante router

Testprocedure:
1. Controleer of beide routers correct zijn aangesloten op het netwerk
2. Controleer of de redundante verbindingen tussen de routers goed zijn geconfigureerd
3. Zorg voor een storing bij de primaire router door de netwerkkabel ofzo uit te trekken
4. Monitor de netwerkactiviteit om te controleren of de secundaire router de taken overneemt
5. Controleer of alle netwerkapparaten connectiviteit blijven hebben met het netwerk

Verwachte resultaten:
1. Beide routers zijn correct aangesloten op het netwerk
2. De redundante verbindingen tussen de routers zijn actief en functioneel
3. Na het uitvallen van de primaire router, neemt de secundaire router automatisch de taken over zonder iets te merken aan de netwerkconnectiviteit
4. Netwerkapparaten kunnen ten alle tijden blijven communiceren met het netwerk

Oplossing bij fouten:
1. Controleer de fysieke verbindingen en zorg ervoor dat alle kabels correct zijn aangesloten
2. Controleer de status van de redundante verbindingen en herconfigureer deze indien nodig
3. Zorg ervoor dat de secundaire router correct is geconfigureerd om automatisch taken van de primaire router over te nemen
4. Herstart de routers indien nodig en voer de test opnieuw uit

### Test: NAT port forwarding

Testprocedure:
1. Identificeer welke interne host en service moeten worden benaderd vanaf het externe netwerk
2. Vanaf een hostapparaat zoals een pc, probeer toegang te krijgen tot de service door het externe IP-adres en de poort te gebruiken die zijn geconfigureerd
3. Bevestig of de externe toegang succesvol is en of de doelhost de verzoeken ontvangt

Verwachte resultaten:
1. De port forwarding-regels zijn correct geconfigureerd
2. Externe toegang tot de service is mogelijk met behulp van het externe IP-adres en de poort die zijn geconfigureerd voor port forwarding
3. De doelhost ontvangt de inkomende verzoeken en reageert met de verwachte service

Oplossing bij fouten:
1. Controleer of de port forwarding-regels juist zijn geconfigureerd
2. Zorg ervoor dat de doelhost correct functioneert en dat de service actief is op de opgegeven poort
3. Controleer of er geen firewallregels op de router of op de doelhost zijn die de externe toegang blokkeren

## Windows

### Test: CA installeren en certificaten uitrollen op Windows

Testprocedure:
1. Installeer de certificeringsinstantie (CA) op een Windows-server volgens de documentatie van de CA-software
2. Genereer een testcertificaat op de CA-server
3. Stel een testclient in, zoals een Windows-desktop, in om verbinding te maken met services die certificaten vereisen
4. Distribueer het testcertificaat naar de testclient.
5. Configureer de testclient om certificaatverificatie te vereisen voor toegang tot de services
6. Probeer verbinding te maken met de services vanaf de testclient en controleer of de certificaatverificatie succesvol is

Verwachte resultaten:
1. De CA is succesvol geïnstalleerd op de Windows-server
2. Het testcertificaat is correct gegenereerd door de CA
3. Het testcertificaat is succesvol uitgerold naar de testclient
4. De testclient kan verbinding maken met de services en de certificaatverificatie wordt succesvol voltooid

Oplossing bij fouten:
1. Controleer de instellingen en configuraties van de CA om ervoor te zorgen dat het juiste certificaattype wordt gegenereerd en uitgegeven
2. Controleer de distributie-instellingen van de CA om ervoor te zorgen dat het certificaat correct wordt uitgerold naar de testclient
3. Controleer of er problemen zijn met de netwerkconnectiviteit tussen de CA-server en de testclient die de distributie van het certificaat kunnen verstoren

### Test: Redundante Windows server set-up

Testprocedure:
1. Identificeer de primaire en secundaire Windows Server-machines in de redundante opstelling
2. Simuleer een storing op de primaire server door bijvoorbeeld de primaire server uit te schakelen
3. Monitor de failover-tijd om te controleren hoe snel de secundaire server de taken van de primaire server overneemt
4. Controleer of alle services en toepassingen na de failover correct blijven functioneren
5. Herstel de primaire server en controleer of deze zonder probleem opnieuw wordt geïntegreerd in de opstelling zonder storingen of conflicten

Verwachte resultaten:
1. De secundaire Windows Server neemt automatisch de taken van de primaire server over na een storing
2. De failover-tijd is binnen een acceptabel bereik, afhankelijk van de configuratie en de beschikbare resources
3. Alle services en toepassingen blijven beschikbaar en functioneel na de failover
4. Na het herstellen van de primaire server werkt de opstelling weer normaal zonder enige onderbrekingen

Oplossing bij fouten:
1. Controleer de netwerkverbindingen tussen de servers en zorg ervoor dat alle communicatiekanalen operationeel zijn

## Linux

### Test: Matrix.org linux server

Testprocedure:
1. Controleer de installatie van de Matrix.org-server en zorg ervoor dat alle vereiste software en afhankelijkheden correct zijn geïnstalleerd
2. Start de Matrix.org-server en controleer of deze succesvol wordt uitgevoerd zonder fouten of waarschuwingen
3. Verifieer de netwerkconfiguratie van de vm om ervoor te zorgen dat de Matrix.org-server toegankelijk is via het netwerk
4. Maak een testaccount aan op de Matrix.org-server en probeer in te loggen vanaf een externe client, zoals Element
5. Stuur berichten vanaf de testclient naar andere gebruikers op de Matrix.org-server en controleer of de berichten correct worden afgeleverd
6. Maak en beheer verschillende ruimtes op de Matrix.org-server en controleer of gebruikers kunnen deelnemen en communiceren in deze ruimtes
7. Voer een test uit voor het uploaden en delen van bestanden op de Matrix.org-server en controleer of de bestanden succesvol worden verzonden en ontvangen

Verwachte resultaten:
1. De Matrix.org-server is correct geïnstalleerd en draait zonder fouten
2. De Matrix.org-server is toegankelijk via het netwerk en kan worden bereikt vanaf externe clients
3. Gebruikers kunnen succesvol inloggen, berichten verzenden en ontvangen, en deelnemen aan ruimtes op de Matrix.org-server
4. Bestanden kunnen succesvol worden geüpload en gedeeld op de Matrix.org-server

Oplossing bij fouten:
1. Controleer de logbestanden van de Matrix.org-server om foutmeldingen te identificeren en te begrijpen wat er misgaat
2. Controleer de installatie- en configuratiestappen opnieuw om er zeker van te zijn dat alle vereisten zijn voldaan en dat er geen stappen zijn overgeslagen
3. Controleer of de benodigde poorten open staan en of de firewall-instellingen geen verbindingen blokkeren

### Test: Nextcloud linux server

Testprocedure:
1. Controleer de installatie van Nextcloud op de vm en zorg ervoor dat alle vereiste software en afhankelijkheden correct zijn geïnstalleerd
2. Start de Nextcloud-server en controleer of deze succesvol wordt uitgevoerd zonder fouten of waarschuwingen
3. Verifieer de netwerkconfiguratie van de vm om ervoor te zorgen dat de Nextcloud-server toegankelijk is via het netwerk
4. Open een webbrowser op de client en navigeer naar het IP-adres of domein van de Nextcloud-server om de gebruikersinterface te bereiken
5. Log in op de Nextcloud-server met een testaccount en controleer of de inlogprocedure succesvol is
6. Maak een testbestand aan en upload het naar de Nextcloud-server om te controleren of bestanden succesvol kunnen worden geüpload en opgeslagen
7. Maak een kalenderafspraak en een taak aan om de functionaliteit van de agenda en takenlijst te testen
8. Deel een bestand of map met een andere gebruiker op de Nextcloud-server en controleer of de delen-functionaliteit correct werkt

Verwachte resultaten:
1. De Nextcloud-server is correct geïnstalleerd en draait zonder fouten
2. De Nextcloud-gebruikersinterface is toegankelijk via het netwerk en kan worden bereikt vanaf externe clients
3. Gebruikers kunnen succesvol inloggen op de Nextcloud-server
4. Bestanden kunnen succesvol worden geüpload, opgeslagen en gedeeld op de Nextcloud-server
5. De functionaliteit voor kalenders, takenlijsten en delen werkt zoals verwacht

Oplossing bij fouten:
1. Controleer de installatie- en configuratiestappen opnieuw om er zeker van te zijn dat alle vereisten zijn voldaan en dat er geen stappen zijn overgeslagen
2. Controleer of de benodigde poorten open staan en of de firewall-instellingen geen verbindingen blokkeren