% ========================================================================
% GÉNÉRATION DES FIGURES POUR LE MINI-PROJET DE MODÉLISATION
% Modélisation du chômage en contexte de crise financière
% ========================================================================

clear all; close all; clc;

%% PARAMÈTRES DU MODÈLE (Tableau 2 de l'article)
A = 3000;           % Nouveaux entrants par mois
k = 1.08e-5;        % Taux de matching
beta0 = 0.01;       % Taux de perte d'emploi (sans crise)
lambda = 0.15;      % Taux d'auto-emploi
mu = 0.032;         % Taux de mortalité
alpha = 0.035;      % Taux de retraite
q0 = 1/24;          % Postes créés par auto-entrepreneur
sigma0 = 0.01;      % Taux de création de postes
delta = 0.075;      % Taux d'annulation de postes
epsilon1 = 1;       % Efficacité de l'intermédiation
gamma = 1;          % Paramètre de sensibilité à la crise

% Conditions initiales
U0 = 20000;
E0 = 50000;
V0 = 5000;

% Horizon temporel
tspan = [0 500];  % 500 mois (environ 42 ans)

%% FONCTION DU SYSTÈME D'EDO
% Définition du système d'équations différentielles
unemployment_system = @(t, y, rho) [
    A - k*y(1)*y(3) + beta0*(1+gamma*rho)^epsilon1*y(2) - (mu+lambda)*y(1);
    k*y(1)*y(3) - (beta0*(1+gamma*rho)^epsilon1 + alpha + mu)*y(2) + lambda*y(1);
    (lambda*q0 + sigma0)*(1-rho)^epsilon1*y(1) + (alpha+mu)*y(2) - delta*y(3) - k*y(1)*y(3)
];

%% FONCTION CALCUL DE L'ÉQUILIBRE
function [U_star, E_star, V_star] = compute_equilibrium(A, k, beta0, lambda, mu, alpha, q0, sigma0, delta, epsilon1, gamma, rho)
    % Calcul du discriminant Delta1
    term1 = beta0*(1+gamma*rho)^epsilon1*(mu*delta - k*A) + (alpha+mu)*delta*(lambda+mu);
    term2 = 4*k*A*delta*(beta0*(1+gamma*rho)^epsilon1 + alpha + mu);
    term3 = (alpha+mu)*((lambda*q0+sigma0)*(1-rho)^epsilon1 + lambda) + beta0*(1+gamma*rho)^epsilon1*mu;
    
    Delta1 = term1^2 + term2*term3;
    
    % Calcul de U*
    numerator = sqrt(Delta1) - term1;
    denominator = 2*k*term3;
    U_star = numerator / denominator;
    
    % Calcul de E* et V*
    E_star = (A - mu*U_star) / (alpha + mu);
    V_star = (A + ((lambda*q0 + sigma0)*(1-rho)^epsilon1 - mu)*U_star) / (delta + k*U_star);
end

%% =====================================================================
%% FIGURE 1: IMPACT DE LA CRISE FINANCIÈRE SUR L'EMPLOI
%% =====================================================================
figure('Position', [100 100 1200 800]);

rho_values = [0.01, 0.3, 0.6, 0.9];
colors = [0 0.4470 0.7410; 0.8500 0.3250 0.0980; 0.9290 0.6940 0.1250; 0.4940 0.1840 0.5560];
line_styles = {'-', '--', '-.', ':'};

for i = 1:length(rho_values)
    rho = rho_values(i);
    [t, y] = ode45(@(t,y) unemployment_system(t, y, rho), tspan, [U0; E0; V0]);
    
    % Subplot 1: Chômeurs U(t)
    subplot(2,2,1);
    plot(t, y(:,1), 'LineWidth', 2, 'Color', colors(i,:), 'LineStyle', line_styles{i});
    hold on;
    
    % Subplot 2: Employés E(t)
    subplot(2,2,2);
    plot(t, y(:,2), 'LineWidth', 2, 'Color', colors(i,:), 'LineStyle', line_styles{i});
    hold on;
    
    % Subplot 3: Postes vacants V(t)
    subplot(2,2,3);
    plot(t, y(:,3), 'LineWidth', 2, 'Color', colors(i,:), 'LineStyle', line_styles{i});
    hold on;
    
    % Subplot 4: Taux de chômage τ(t)
    subplot(2,2,4);
    tau = y(:,1) ./ (y(:,1) + y(:,2)) * 100;
    plot(t, tau, 'LineWidth', 2, 'Color', colors(i,:), 'LineStyle', line_styles{i});
    hold on;
end

% Configuration subplot 1
subplot(2,2,1);
xlabel('Temps (mois)', 'FontSize', 12);
ylabel('Nombre de chômeurs U(t)', 'FontSize', 12);
title('Évolution des chômeurs', 'FontSize', 14, 'FontWeight', 'bold');
legend('\rho = 0.01', '\rho = 0.3', '\rho = 0.6', '\rho = 0.9', 'Location', 'best');
grid on;

% Configuration subplot 2
subplot(2,2,2);
xlabel('Temps (mois)', 'FontSize', 12);
ylabel('Nombre d''employés E(t)', 'FontSize', 12);
title('Évolution des employés', 'FontSize', 14, 'FontWeight', 'bold');
legend('\rho = 0.01', '\rho = 0.3', '\rho = 0.6', '\rho = 0.9', 'Location', 'best');
grid on;

% Configuration subplot 3
subplot(2,2,3);
xlabel('Temps (mois)', 'FontSize', 12);
ylabel('Nombre de postes vacants V(t)', 'FontSize', 12);
title('Évolution des postes vacants', 'FontSize', 14, 'FontWeight', 'bold');
legend('\rho = 0.01', '\rho = 0.3', '\rho = 0.6', '\rho = 0.9', 'Location', 'best');
grid on;

% Configuration subplot 4
subplot(2,2,4);
xlabel('Temps (mois)', 'FontSize', 12);
ylabel('Taux de chômage \tau(t) (%)', 'FontSize', 12);
title('Évolution du taux de chômage', 'FontSize', 14, 'FontWeight', 'bold');
legend('\rho = 0.01', '\rho = 0.3', '\rho = 0.6', '\rho = 0.9', 'Location', 'best');
grid on;

sgtitle('Impact de la crise financière sur l''emploi', 'FontSize', 16, 'FontWeight', 'bold');
saveas(gcf, 'figure_unemployment_vs_rho.png');

%% =====================================================================
%% FIGURE 2: TAUX DE CHÔMAGE D'ÉQUILIBRE EN FONCTION DE ρ ET λ
%% =====================================================================
figure('Position', [100 100 1000 800]);

rho_range = linspace(0.01, 0.9, 50);
lambda_range = linspace(0.05, 0.5, 50);
[RHO, LAMBDA] = meshgrid(rho_range, lambda_range);
TAU_STAR = zeros(size(RHO));

for i = 1:size(RHO, 1)
    for j = 1:size(RHO, 2)
        rho_temp = RHO(i, j);
        lambda_temp = LAMBDA(i, j);
        
        % Modifier temporairement lambda pour le calcul
        [U_s, E_s, ~] = compute_equilibrium(A, k, beta0, lambda_temp, mu, alpha, q0, sigma0, delta, epsilon1, gamma, rho_temp);
        TAU_STAR(i, j) = U_s / (U_s + E_s) * 100;
    end
end

surf(RHO, LAMBDA, TAU_STAR, 'EdgeColor', 'none');
colorbar;
xlabel('\rho (densité de banques en difficulté)', 'FontSize', 12);
ylabel('\lambda (taux d''auto-emploi)', 'FontSize', 12);
zlabel('\tau^* (taux de chômage d''équilibre, %)', 'FontSize', 12);
title('Taux de chômage d''équilibre en fonction de \rho et \lambda', 'FontSize', 14, 'FontWeight', 'bold');
view(45, 30);
colormap('jet');
grid on;

saveas(gcf, 'figure_unemployment_rate_vs_rho_lambda.png');

%% =====================================================================
%% FIGURE 3: STABILITÉ GLOBALE - CONVERGENCE VERS L'ÉQUILIBRE
%% =====================================================================
figure('Position', [100 100 1200 800]);

rho = 0.1;  % Crise modérée
[U_eq, E_eq, V_eq] = compute_equilibrium(A, k, beta0, lambda, mu, alpha, q0, sigma0, delta, epsilon1, gamma, rho);

% Différentes conditions initiales
initial_conditions = [
    10000, 80000, 6000;
    30000, 60000, 3000;
    25000, 65000, 8000;
    15000, 75000, 4000
];

colors_init = [0 0.4470 0.7410; 0.8500 0.3250 0.0980; 0.9290 0.6940 0.1250; 0.4940 0.1840 0.5560];

for i = 1:size(initial_conditions, 1)
    U0_temp = initial_conditions(i, 1);
    E0_temp = initial_conditions(i, 2);
    V0_temp = initial_conditions(i, 3);
    
    [t, y] = ode45(@(t,y) unemployment_system(t, y, rho), tspan, [U0_temp; E0_temp; V0_temp]);
    
    % Subplot 1: U(t)
    subplot(2,2,1);
    plot(t, y(:,1), 'LineWidth', 2, 'Color', colors_init(i,:));
    hold on;
    
    % Subplot 2: E(t)
    subplot(2,2,2);
    plot(t, y(:,2), 'LineWidth', 2, 'Color', colors_init(i,:));
    hold on;
    
    % Subplot 3: V(t)
    subplot(2,2,3);
    plot(t, y(:,3), 'LineWidth', 2, 'Color', colors_init(i,:));
    hold on;
end

% Lignes d'équilibre
subplot(2,2,1);
yline(U_eq, 'k--', 'LineWidth', 2, 'Label', 'U^*');
xlabel('Temps (mois)', 'FontSize', 12);
ylabel('Chômeurs U(t)', 'FontSize', 12);
title('Convergence de U(t) vers U^*', 'FontSize', 14, 'FontWeight', 'bold');
legend('CI 1', 'CI 2', 'CI 3', 'CI 4', 'Location', 'best');
grid on;

subplot(2,2,2);
yline(E_eq, 'k--', 'LineWidth', 2, 'Label', 'E^*');
xlabel('Temps (mois)', 'FontSize', 12);
ylabel('Employés E(t)', 'FontSize', 12);
title('Convergence de E(t) vers E^*', 'FontSize', 14, 'FontWeight', 'bold');
legend('CI 1', 'CI 2', 'CI 3', 'CI 4', 'Location', 'best');
grid on;

subplot(2,2,3);
yline(V_eq, 'k--', 'LineWidth', 2, 'Label', 'V^*');
xlabel('Temps (mois)', 'FontSize', 12);
ylabel('Postes vacants V(t)', 'FontSize', 12);
title('Convergence de V(t) vers V^*', 'FontSize', 14, 'FontWeight', 'bold');
legend('CI 1', 'CI 2', 'CI 3', 'CI 4', 'Location', 'best');
grid on;

% Portrait de phase U-E
subplot(2,2,4);
for i = 1:size(initial_conditions, 1)
    U0_temp = initial_conditions(i, 1);
    E0_temp = initial_conditions(i, 2);
    V0_temp = initial_conditions(i, 3);
    
    [t, y] = ode45(@(t,y) unemployment_system(t, y, rho), tspan, [U0_temp; E0_temp; V0_temp]);
    plot(y(:,1), y(:,2), 'LineWidth', 2, 'Color', colors_init(i,:));
    hold on;
    plot(U0_temp, E0_temp, 'o', 'MarkerSize', 10, 'MarkerFaceColor', colors_init(i,:), 'MarkerEdgeColor', 'k');
end
plot(U_eq, E_eq, 'kp', 'MarkerSize', 20, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k', 'LineWidth', 2);
xlabel('Chômeurs U', 'FontSize', 12);
ylabel('Employés E', 'FontSize', 12);
title('Portrait de phase (U, E)', 'FontSize', 14, 'FontWeight', 'bold');
legend('Traj 1', 'Traj 2', 'Traj 3', 'Traj 4', 'Équilibre Q^*', 'Location', 'best');
grid on;

sgtitle('Stabilité globale: convergence vers l''équilibre pour \rho = 0.1', 'FontSize', 16, 'FontWeight', 'bold');
saveas(gcf, 'figure_global_stability.png');

%% =====================================================================
%% FIGURE 4: ANALYSE DE SENSIBILITÉ (ρ, λ) et (ρ, k)
%% =====================================================================
figure('Position', [100 100 1400 600]);

% Subplot 1: τ*(ρ, λ)
subplot(1,2,1);
rho_range = linspace(0.01, 0.9, 50);
lambda_range = linspace(0.05, 0.5, 50);
[RHO, LAMBDA] = meshgrid(rho_range, lambda_range);
TAU_STAR = zeros(size(RHO));

for i = 1:size(RHO, 1)
    for j = 1:size(RHO, 2)
        rho_temp = RHO(i, j);
        lambda_temp = LAMBDA(i, j);
        [U_s, E_s, ~] = compute_equilibrium(A, k, beta0, lambda_temp, mu, alpha, q0, sigma0, delta, epsilon1, gamma, rho_temp);
        TAU_STAR(i, j) = U_s / (U_s + E_s) * 100;
    end
end

contourf(RHO, LAMBDA, TAU_STAR, 20, 'LineColor', 'none');
colorbar;
xlabel('\rho (densité de banques en difficulté)', 'FontSize', 12);
ylabel('\lambda (taux d''auto-emploi)', 'FontSize', 12);
title('\tau^*(\rho, \lambda)', 'FontSize', 14, 'FontWeight', 'bold');
colormap('jet');
grid on;

% Subplot 2: τ*(ρ, k)
subplot(1,2,2);
rho_range = linspace(0.01, 0.9, 50);
k_range = linspace(1e-6, 1e-4, 50);
[RHO, K] = meshgrid(rho_range, k_range);
TAU_STAR = zeros(size(RHO));

for i = 1:size(RHO, 1)
    for j = 1:size(RHO, 2)
        rho_temp = RHO(i, j);
        k_temp = K(i, j);
        [U_s, E_s, ~] = compute_equilibrium(A, k_temp, beta0, lambda, mu, alpha, q0, sigma0, delta, epsilon1, gamma, rho_temp);
        TAU_STAR(i, j) = U_s / (U_s + E_s) * 100;
    end
end

contourf(RHO, K*1e5, TAU_STAR, 20, 'LineColor', 'none');
colorbar;
xlabel('\rho (densité de banques en difficulté)', 'FontSize', 12);
ylabel('k \times 10^{-5} (taux de matching)', 'FontSize', 12);
title('\tau^*(\rho, k)', 'FontSize', 14, 'FontWeight', 'bold');
colormap('jet');
grid on;

sgtitle('Analyse de sensibilité du taux de chômage d''équilibre', 'FontSize', 16, 'FontWeight', 'bold');
saveas(gcf, 'figure_sensitivity_analysis.png');

%% =====================================================================
%% FIGURE 5: PORTRAIT DE PHASE DÉTAILLÉ (pour Partie B)
%% =====================================================================
figure('Position', [100 100 1000 800]);

rho = 0.1;
[U_eq, E_eq, V_eq] = compute_equilibrium(A, k, beta0, lambda, mu, alpha, q0, sigma0, delta, epsilon1, gamma, rho);

% Grille pour le champ de vecteurs
U_grid = linspace(10000, 40000, 20);
E_grid = linspace(40000, 85000, 20);
[U_mesh, E_mesh] = meshgrid(U_grid, E_grid);
V_mesh = ones(size(U_mesh)) * V_eq;  % On fixe V à son équilibre

dU = zeros(size(U_mesh));
dE = zeros(size(E_mesh));

for i = 1:numel(U_mesh)
    state = [U_mesh(i); E_mesh(i); V_mesh(i)];
    derivatives = unemployment_system(0, state, rho);
    dU(i) = derivatives(1);
    dE(i) = derivatives(2);
end

% Normalisation pour la visualisation
magnitude = sqrt(dU.^2 + dE.^2);
dU_norm = dU ./ magnitude;
dE_norm = dE ./ magnitude;

quiver(U_mesh, E_mesh, dU_norm, dE_norm, 0.5, 'k', 'LineWidth', 1);
hold on;

% Trajectoires depuis différentes conditions initiales
for i = 1:size(initial_conditions, 1)
    U0_temp = initial_conditions(i, 1);
    E0_temp = initial_conditions(i, 2);
    V0_temp = initial_conditions(i, 3);
    
    [t, y] = ode45(@(t,y) unemployment_system(t, y, rho), tspan, [U0_temp; E0_temp; V0_temp]);
    plot(y(:,1), y(:,2), 'LineWidth', 2.5, 'Color', colors_init(i,:));
    plot(U0_temp, E0_temp, 'o', 'MarkerSize', 12, 'MarkerFaceColor', colors_init(i,:), 'MarkerEdgeColor', 'k', 'LineWidth', 1.5);
end

% Point d'équilibre
plot(U_eq, E_eq, 'pentagram', 'MarkerSize', 25, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k', 'LineWidth', 2);

xlabel('Nombre de chômeurs U', 'FontSize', 13);
ylabel('Nombre d''employés E', 'FontSize', 13);
title(sprintf('Portrait de phase dans le plan (U,E) pour \\rho = %.1f', rho), 'FontSize', 14, 'FontWeight', 'bold');
legend('Champ de vecteurs', 'Traj. 1', '', 'Traj. 2', '', 'Traj. 3', '', 'Traj. 4', '', 'Équilibre Q^*', 'Location', 'best');
grid on;
axis tight;

saveas(gcf, 'figure_phase_portrait.png');

%% =====================================================================
%% FIGURE 6: COMPARAISON AVEC DONNÉES 2008 (stylisées)
%% =====================================================================
figure('Position', [100 100 1000 600]);

% Simulation d'une crise: passage de ρ = 0.1 à ρ = 0.6 au temps t = 100
tspan1 = [0 100];
tspan2 = [100 500];

% Phase 1: avant crise
rho_pre = 0.1;
[U_eq_pre, E_eq_pre, V_eq_pre] = compute_equilibrium(A, k, beta0, lambda, mu, alpha, q0, sigma0, delta, epsilon1, gamma, rho_pre);
[t1, y1] = ode45(@(t,y) unemployment_system(t, y, rho_pre), tspan1, [U_eq_pre; E_eq_pre; V_eq_pre]);

% Phase 2: pendant/après crise
rho_post = 0.6;
[t2, y2] = ode45(@(t,y) unemployment_system(t, y, rho_post), tspan2, [y1(end,1); y1(end,2); y1(end,3)]);

% Concaténation
t_total = [t1; t2];
tau_total = [y1(:,1)./(y1(:,1)+y1(:,2))*100; y2(:,1)./(y2(:,1)+y2(:,2))*100];

plot(t_total, tau_total, 'b-', 'LineWidth', 2.5);
hold on;

% Ligne de base avant crise
yline(U_eq_pre/(U_eq_pre+E_eq_pre)*100, 'k--', 'LineWidth', 1.5, 'Label', 'Niveau pré-crise');

% Nouveau niveau d'équilibre
[U_eq_post, E_eq_post, ~] = compute_equilibrium(A, k, beta0, lambda, mu, alpha, q0, sigma0, delta, epsilon1, gamma, rho_post);
yline(U_eq_post/(U_eq_post+E_eq_post)*100, 'r--', 'LineWidth', 1.5, 'Label', 'Nouveau équilibre post-crise');

% Marqueur du choc
xline(100, 'g--', 'LineWidth', 2, 'Label', 'Début de la crise (t=100)', 'LabelOrientation', 'horizontal');

xlabel('Temps (mois depuis t=0)', 'FontSize', 12);
ylabel('Taux de chômage \tau(t) (%)', 'FontSize', 12);
title('Simulation d''une crise financière: passage de \rho=0.1 à \rho=0.6', 'FontSize', 14, 'FontWeight', 'bold');
legend('Taux de chômage simulé', 'Location', 'southeast');
grid on;

% Annotation
text(250, 28, sprintf('Hausse du chômage:\n%.1f%% → %.1f%% (+%.1f points)', ...
    U_eq_pre/(U_eq_pre+E_eq_pre)*100, U_eq_post/(U_eq_post+E_eq_post)*100, ...
    (U_eq_post/(U_eq_post+E_eq_post) - U_eq_pre/(U_eq_pre+E_eq_pre))*100), ...
    'FontSize', 11, 'BackgroundColor', 'w', 'EdgeColor', 'k');

saveas(gcf, 'figure_comparison_2008.png');

%% =====================================================================
%% AFFICHAGE DES RÉSULTATS NUMÉRIQUES DANS LA CONSOLE
%% =====================================================================
fprintf('\n========================================\n');
fprintf('RÉSULTATS NUMÉRIQUES POUR LA PRÉSENTATION\n');
fprintf('========================================\n\n');

fprintf('Tableau des équilibres pour différentes valeurs de rho:\n');
fprintf('------------------------------------------------------\n');
fprintf('rho\t\tU*\t\tE*\t\tV*\t\ttau* (%%)\n');
fprintf('------------------------------------------------------\n');

rho_table = [0.01, 0.3, 0.6, 0.9];
for i = 1:length(rho_table)
    rho = rho_table(i);
    [U_s, E_s, V_s] = compute_equilibrium(A, k, beta0, lambda, mu, alpha, q0, sigma0, delta, epsilon1, gamma, rho);
    tau_s = U_s / (U_s + E_s) * 100;
    fprintf('%.2f\t\t%.0f\t\t%.0f\t\t%.0f\t\t%.2f\n', rho, U_s, E_s, V_s, tau_s);
end

fprintf('\n========================================\n');
fprintf('VÉRIFICATION DES CONDITIONS DE STABILITÉ\n');
fprintf('========================================\n\n');

rho_test = 0.1;
[U_s, E_s, V_s] = compute_equilibrium(A, k, beta0, lambda, mu, alpha, q0, sigma0, delta, epsilon1, gamma, rho_test);

% Condition C1
LHS_C1 = beta0*(1+gamma*rho_test)^epsilon1 * E_s;
RHS_C1 = ((lambda*q0+sigma0)*(1-rho_test)^epsilon1 * k * U_s^2) / delta;

fprintf('Condition (C1) pour rho = %.1f:\n', rho_test);
fprintf('LHS = beta0*(1+gamma*rho)^eps1 * E* = %.2f\n', LHS_C1);
fprintf('RHS = [(lambda*q0+sigma0)*(1-rho)^eps1 * k * U*^2] / delta = %.2f\n', RHS_C1);
fprintf('LHS >= RHS? %s\n\n', string(LHS_C1 >= RHS_C1));

% Condition C2
LHS_C2 = 1 / (lambda + (lambda*q0+sigma0)*(1-rho_test)^epsilon1 + k*V_s);
RHS_C2 = (1/mu) * (k*U_s/delta);

fprintf('Condition (C2) pour rho = %.1f:\n', rho_test);
fprintf('LHS = 1 / [lambda + (lambda*q0+sigma0)*(1-rho)^eps1 + k*V*] = %.6f\n', LHS_C2);
fprintf('RHS = (1/mu) * (k*U*/delta) = %.6f\n', RHS_C2);
fprintf('LHS >= RHS? %s\n\n', string(LHS_C2 >= RHS_C2));

fprintf('========================================\n');
fprintf('Toutes les figures ont été générées!\n');
fprintf('========================================\n');