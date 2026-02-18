clc;
clear;
close all;

%% Battery Parameters
C_nominal = 2.2;          % Capacity (Ah)
SOC_initial = 0.8;        % Initial SOC (80%)
V_nominal = 3.7;          % Nominal Voltage (V)
R0 = 0.2;                 % Internal resistance at 25°C (Ohm)

%% Temperature Parameters
T_ambient = 25;           % Ambient temperature (°C)
T = zeros(1,3601);        % Temperature array
T(1) = T_ambient;
alpha = 0.004;            % Resistance temperature coefficient
thermal_mass = 500;       % Thermal constant (bigger = slower heating)

%% Simulation Parameters
Ts = 1;
T_end = 3600;
t = 0:Ts:T_end;

%% Step Current Input
I = zeros(size(t));
I(t >= 300) = 0.5;        % 0.5A discharge after 300s

%% SOC Calculation
SOC = zeros(size(t));
SOC(1) = SOC_initial;

for k = 2:length(t)
    SOC(k) = SOC(k-1) - (I(k) * Ts) / (C_nominal * 3600);
end

SOC = max(0, min(1, SOC));   % Limit between 0 and 1

%% Temperature + Resistance Update
R = zeros(size(t));
V = zeros(size(t));

for k = 2:length(t)
    
    % Heating due to I^2R loss
    heat = I(k)^2 * R0;
    
    % Simple temperature rise model
    T(k) = T(k-1) + (heat / thermal_mass);
    
    % Temperature dependent resistance
    R(k) = R0 * (1 + alpha * (T(k) - 25));
    
    % Terminal voltage
    V(k) = V_nominal - I(k) * R(k);
end

%% Plot Results
figure;

subplot(4,1,1)
plot(t, I, 'LineWidth', 2)
grid on
xlabel('Time (s)')
ylabel('Current (A)')
title('Step Current Input')

subplot(4,1,2)
plot(t, V, 'LineWidth', 2)
grid on
xlabel('Time (s)')
ylabel('Voltage (V)')
title('Battery Terminal Voltage')

subplot(4,1,3)
plot(t, SOC*100, 'LineWidth', 2)
grid on
xlabel('Time (s)')
ylabel('SOC (%)')
title('Battery State of Charge')

subplot(4,1,4)
plot(t, T, 'LineWidth', 2)
grid on
xlabel('Time (s)')
ylabel('Temperature (°C)')
title('Battery Temperature Rise')