% --- Parametri Fisici ---
Jm = 2;      
Km = 5e5;    
zm = 10;     
Jt = 1;      
it = 10;     
bt = 0.5;    
Kt = 8e5;    
zt = 20;     
Jw = 100;    
r  = 0.45;   
% --- Carico e Aderenza ---
m_aw = 20000;         % Massa veicolo
g = 9.81;             % Gravità
N = m_aw * g;         % Carico Normale sull'asse
% Resistenze fisse (attrito volvente)
mu_aw = 0.002;
Fa_w = mu_aw * N;     
Ta_val = Fa_w * r; 


% TUNING PID
% --- Riferimento di Velocità ---
V_target = 100;  

% 1.PID VELOCITA'
Kp_speed = 25;  
Ki_speed = 0.001;  
Kd_speed = 5;    

% 2.PID ANTIPATTINAMENTO 
Kp_slip = 300; 
Ki_slip = 10; 
Kd_slip = 0;