% Señales Fásicas
phasic_component_eda = phasic_component;
phasic_component_shimmer = phasic_component_shimmer;

%Correlación cruzada
[cross_corr, lags] = xcorr(phasic_component_eda, phasic_component_shimmer, 'coeff');

% Encontrar el desfase óptimo
[~, max_idx] = max(cross_corr);
optimal_lag = lags(max_idx);  % El desfase temporal óptimo

figure(5);
plot(lags, cross_corr);
title('Correlación Cruzada');
xlabel('Lags');
ylabel('Coeficiente de Correlación');
legend('Correlación Cruzada');
grid on;

