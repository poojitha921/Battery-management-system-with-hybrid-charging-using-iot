clc;
clear;
close all;

%% ------------------ Battery Parameters ------------------
C_nominal = 2.3;           % Capacity (Ah)
Ts = 1;                    % Sampling time (s)
time = 0:Ts:600;           % 10-minute simulation
N = length(time);

SOC = zeros(1,N);
V = zeros(1,N);
T = zeros(1,N);
I = zeros(1,N);
R = zeros(1,N);
P = zeros(1,N);
eta = zeros(1,N);

SOC(1) = 0.9;              % Initial SOC (90%)
T(1) = 25;                 % Initial temperature (°C)

efficiency = 0.95;         % Battery efficiency factor
R0 = 0.05;                 % Base internal resistance
thermal_mass = 500;        % Thermal constant

%% ------------------ Hybrid Charging Current Profile ------------------
for k = 1:N
    if time(k) < 200
        I(k) = 2;          % Discharging
    elseif time(k) < 400
        I(k) = -1.5;       % Charging
    else
        I(k) = 1;          % Mild discharge
    end
end

%% ------------------ Simulation Loop ------------------
for k = 2:N
    
    % Temperature-dependent internal resistance
    R(k) = R0 * (1 + 0.01*(T(k-1)-25));
    
    % SOC update (Coulomb Counting)
    SOC(k) = SOC(k-1) - (I(k)*Ts*efficiency)/(C_nominal*3600);
    
    % Protection limits
    if SOC(k) > 1
        SOC(k) = 1;
    elseif SOC(k) < 0.1
        SOC(k) = 0.1;
    end
    
    % SOC-dependent open circuit voltage
    V_oc = 3.2 + 1.0*SOC(k);
    
    % Terminal voltage
    V(k) = V_oc - I(k)*R(k);
    
    % Power dissipation (I^2R loss)
    P(k) = I(k)^2 * R(k);
    
    % Temperature update
    T(k) = T(k-1) + P(k)/thermal_mass;
    
    % Efficiency estimation
    eta(k) = V(k) / V_oc;
end

%% ------------------ Plots ------------------

%% ------------------ Combined Plots ------------------

figure;
tiledlayout(4,2)   % 4 rows, 2 columns layout

% 1️⃣ SOC
nexttile
plot(time,SOC*100,'LineWidth',1.5)
title('State of Charge')
ylabel('SOC (%)')
grid on

% 2️⃣ Voltage
nexttile
plot(time,V,'LineWidth',1.5)
title('Battery Voltage')
ylabel('Voltage (V)')
grid on

% 3️⃣ Temperature
nexttile
plot(time,T,'LineWidth',1.5)
title('Temperature Variation')
ylabel('Temp (°C)')
grid on

% 4️⃣ Current
nexttile
plot(time,I,'LineWidth',1.5)
title('Hybrid Charging Current')
ylabel('Current (A)')
grid on

% 5️⃣ Power Dissipation
nexttile
plot(time,P,'LineWidth',1.5)
title('Power Dissipation (I^2R)')
ylabel('Power (W)')
grid on

% 6️⃣ Efficiency
nexttile
plot(time,eta*100,'LineWidth',1.5)
title('Efficiency')
ylabel('Efficiency (%)')
grid on

% 7️⃣ Voltage vs SOC
nexttile
plot(SOC*100,V,'LineWidth',1.5)
title('Voltage vs SOC')
xlabel('SOC (%)')
ylabel('Voltage (V)')
grid on
