# Controllo dell'aderenza ruota–rotaia in MATLAB/Simulink

## Summary

Simulink model of a railway traction drive with anti-slip control, developed for my bachelor's thesis in Automation Engineering (University of Naples Federico II, 2026). If the wheel torque exceeds the available adhesion, the wheel slips and traction is lost.

The model includes a multi-mass drivetrain (motor, gearbox and wheelset, with torsional stiffness and damping), a nonlinear adhesion curve μ(s) and the longitudinal dynamics of the vehicle.

Two controllers run in parallel: a PI speed controller and a PID anti-slip controller on the slip error (s_ref = 0.05, Kd = 0 in the final tuning). The lower torque command wins.

With step and ramp speed profiles (tests T1 and T2), the slip stays below about 0.01 and the speed follows the reference without overshoot. After a sudden adhesion drop to 0.5% of the nominal value (T3), the slip rises to about 0.9 for about 75 s before returning to 0.05, because the non-selected controller winds up.

Known limits: no running resistance, one axle for the whole vehicle, constant controller gains. The rest of this page is in Italian.

---

Modello Simulink della trazione ferroviaria con controllo anti-slittamento, sviluppato per la tesi di laurea triennale in Ingegneria dell'Automazione (Università di Napoli Federico II, 2026; relatore prof. Giammaria De Tommasi).

## Il problema

Una ruota motrice trasmette forza al binario solo finché resta entro l'aderenza disponibile. Il coefficiente di aderenza μ cresce con lo slittamento s fino a un massimo, poi diminuisce: oltre il picco, più coppia significa più slittamento e meno trazione. Pioggia, foglie o sporco sulla rotaia possono ridurre l'aderenza da un momento all'altro.

L'obiettivo del controllo è tenere lo slittamento vicino al valore utile, limitando la coppia quando la ruota inizia a slittare.

![Curva di aderenza](img/Curva_di_aderenza.png)

## Il modello

- **Trasmissione** a più masse (motore, riduttore e sala, collegati da alberi elastici) con rigidezze e smorzamenti torsionali
- **Slittamento normalizzato**: s = (r·ω − v) / max(r·ω, v)
- **Curva di aderenza** μ(s) in tabella, con picco μ = 0,16 a s = 0,05
- **Dinamica longitudinale** di un veicolo da 20 t
- **Scenari selezionabili**: riferimento di velocità a gradino o a rampa, anti-slittamento attivo o escluso, calo improvviso dell'aderenza

La struttura del modello riprende il capitolo 4 di D. Frylmark e S. Johnsson, *Automatic Slip Control for Railway Vehicles*, tesi magistrale, Linköpings universitet, 2003 (LiTH-ISY-EX-3366-2003).

![Livello top del modello](img/Livello_Top.png)

## Architettura di controllo

Due regolatori lavorano in parallelo e vince il comando più basso (override *lowest wins*):

| Regolatore | Ingresso | Compito | Saturazione |
| --- | --- | --- | --- |
| PI di velocità | errore di velocità | coppia per seguire il profilo di marcia | ±10 000 N·m |
| PID anti-slittamento | errore di slip, riferimento s_ref = 0,05 | coppia massima compatibile con l'aderenza | ±4 000 N·m |

Coppia applicata = segno(u_vel) · min(|u_vel|, u_slip). Entrambi i regolatori hanno anti-windup a back-calculation. Il regolatore anti-slittamento è un PID: con la taratura finale il guadagno derivativo è nullo (Kd = 0).

![Controllo di trazione](img/Controllore.png)

## Requisiti

Definiti a partire dagli obiettivi della tesi.

| ID | Requisito |
| --- | --- |
| R1 | Con aderenza nominale, lo slittamento resta entro \|s\| ≤ 0,05 per tutta la marcia |
| R2 | Con aderenza nominale, la velocità raggiunge il riferimento senza sovraelongazione |
| R3 | La coppia comandata resta entro i limiti di saturazione dei regolatori |
| R4 | Dopo un calo improvviso dell'aderenza, lo slittamento torna entro s_ref e il treno continua ad accelerare con l'aderenza residua |

## Prove e risultati

Profilo a gradino: 28 m/s a t = 10 s, 8 m/s a t = 500 s, 23 m/s a t = 1000 s. Profilo a rampa: da 0 a 15 m/s in 500 s, poi discesa a 9 m/s tra 800 e 1200 s. Durata di ogni simulazione: 1500 s.

| Prova | Scenario | Requisiti | Esito |
| --- | --- | --- | --- |
| T1 | Gradino, anti-slittamento attivo | R1, R2, R3 | ✅ slip massimo ≈ 0,01; velocità a regime senza sovraelongazione |
| T2 | Rampa, anti-slittamento attivo | R1, R2, R3 | ✅ slip massimo ≈ 0,01; la rampa è seguita con un ritardo costante |
| T3 | Gradino, calo dell'aderenza allo 0,5% del valore nominale a t = 800 s | R4 | ⚠️ parziale: alla richiesta di accelerazione (t = 1000 s) lo slip sale fino a ≈ 0,9 per circa 75 s, poi torna a 0,05 e il treno accelera con la sola aderenza residua |

**T1: gradino con anti-slittamento**

![Velocità T1](img/Confronto_vel_Step_PID.png) ![Slip T1](img/Confronto_Slip_Step_PID.png)

**T2: rampa con anti-slittamento**

![Velocità T2](img/Confronto_vel_Ramp_PID.png) ![Slip T2](img/Confronto_Slip_Ramp_PID.png)

**T3: calo improvviso dell'aderenza**

![Velocità T3](img/Confronto_vel_senzaAderenza.png) ![Slip T3](img/Confronto_slip_senzaAderenza.png)

Il calo allo 0,5% è volutamente estremo: rappresenta un caso limite, con aderenza quasi nulla. Dopo il transitorio, l'accelerazione del treno (circa 0,008 m/s²) corrisponde a quella fisicamente consentita dall'aderenza residua.

## Limiti noti e sviluppi

- **Transitorio di T3.** Il regolatore anti-slittamento, finché non è selezionato, accumula l'integrale fino alla saturazione e interviene in ritardo quando l'aderenza cala. Lo sviluppo naturale è il *tracking* della coppia effettivamente applicata.
- **Con l'anti-slittamento escluso la simulazione diverge all'avvio.** La curva di aderenza è definita solo per s ≥ 0 e l'estrapolazione lineare produce valori di μ negativi e illimitati quando lo slip diventa negativo. La correzione prevista è una curva simmetrica con estrapolazione limitata.
- **Resistenze al moto non modellate** (F_r = 0) e un solo asse rappresenta l'intero veicolo.
- **s_ref coincide con il picco della curva di aderenza**: nella pratica si sceglie un valore leggermente inferiore, per avere margine.
- **Regolatore a parametri costanti**: per aderenza variabile servono strategie più evolute, come la stima online dell'aderenza o la ricerca dello slittamento ottimo.

## Come eseguire il modello

1. MATLAB/Simulink R2026a o successivo.
2. Eseguire `Parametri_finali.m` per caricare i parametri (ogni parametro è commentato con significato e unità di misura).
3. Aprire `Modello_Antislittamento_Finale.slx`.
4. Nel sottosistema `Controllo_Trazione`, con gli interruttori manuali (doppio clic), scegliere il profilo (gradino o rampa) e attivare o escludere l'anti-slittamento. Nel sottosistema `Aderenza_Ruota_Rotaia` attivare il calo di aderenza.
5. Avviare la simulazione e aprire gli scope `Confronto_Velocità` e `Confronto_Slip`.

## Documenti

- [Tesi di laurea (PDF)](docs/Tesi_Gaetano_Rota.pdf)
- [Presentazione (PDF)](docs/Presentazione_Tesi.pdf)

## Autore

Gaetano Rota · [LinkedIn](https://www.linkedin.com/in/gaetano-rota-30bb47328)
