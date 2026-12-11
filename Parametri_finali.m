% =========================================================================
% Parametri_finali.m
% Parametri del modello Modello_Antislittamento_Finale.slx
% Eseguire questo script prima di avviare la simulazione.
%
% Struttura del modello: D. Frylmark, S. Johnsson, "Automatic Slip Control
% for Railway Vehicles", Linkopings universitet, 2003, cap. 4.
% Unita' di misura: SI.
% =========================================================================

%% --- Motore ---
Jm = 2;          % inerzia del rotore del motore                      [kg*m^2]
Km = 5e5;        % rigidezza torsionale albero motore-riduttore       [N*m/rad]
zm = 10;         % smorzamento torsionale albero motore-riduttore     [N*m*s/rad]

%% --- Riduttore e trasmissione ---
it = 10;         % rapporto di trasmissione del riduttore             [-]
Jt = 1;          % inerzia del riduttore                              [kg*m^2]
bt = 0.5;        % coefficiente di attrito viscoso del riduttore      [N*m*s/rad]
Kt = 8e5;        % rigidezza torsionale albero riduttore-ruota        [N*m/rad]
zt = 20;         % smorzamento torsionale albero riduttore-ruota      [N*m*s/rad]

%% --- Ruota e veicolo ---
Jw = 100;        % inerzia della sala (asse con ruote)                [kg*m^2]
r  = 0.45;       % raggio della ruota                                 [m]
m_aw = 20000;    % massa del veicolo (modello a un solo asse)         [kg]

%% --- Aderenza e carico ---
g = 9.81;        % accelerazione di gravita'                          [m/s^2]
N = m_aw * g;    % carico normale sull'asse                           [N]
% Curva di aderenza mu(s), riferimento di slip s_ref = 0,05 e calo di
% aderenza della prova T3 (a t = 800 s, mu x 0,005) sono definiti nei
% blocchi del modello. Resistenze al moto non modellate (F_r = 0).

%% --- Regolatori ---
% Logica "lowest wins": coppia = sign(u_vel) * min(|u_vel|, u_slip)
% Saturazioni nei blocchi: velocita' +/-10000 N*m, anti-slittamento +/-4000 N*m

% Regolatore di velocita': PI (nessuna azione derivativa)
Kp_speed = 25;     % guadagno proporzionale                           [N*m/(m/s)]
Ki_speed = 0.001;  % guadagno integrale                               [N*m/m]

% Regolatore anti-slittamento: PID, con Kd = 0 nella taratura finale
% (ingresso: errore di slip, adimensionale; uscita: coppia)
Kp_slip = 300;     % guadagno proporzionale                           [N*m]
Ki_slip = 10;      % guadagno integrale                               [N*m/s]
Kd_slip = 0;       % guadagno derivativo (usato dal blocco PID)       [N*m*s]
