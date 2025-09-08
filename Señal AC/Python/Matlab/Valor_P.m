Graficas_paper_EDA;

%Diferencias entre pares 
% diff = ac_mean - dc_mean;
diff = dc_mean - ac_mean;

% Test de normalidad (Lilliefors, versión de KS para varianza estimada)
[h_norm, p_norm] = lillietest(diff);

if h_norm == 0
    fprintf('Distribución normal (p = %.4f). Usar t-test pareado.\n', p_norm);
else
    fprintf('Distribución no normal (p = %.4f). Usar Wilcoxon (signrank).\n', p_norm);
end

%t-test pareado
[p_ttest, h_ttest, stats_ttest] = ttest(dc_mean, ac_mean);
fprintf('t-test pareado: p = %.4f\n', p_ttest);