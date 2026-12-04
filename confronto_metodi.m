function confronto_metodi(N)
% Confronta i 3 metodi di stima dell'armonica (Luigi4) e la loro sensibilita' a uno spostamento di a di 1e-9.
% Ingresso: L4_<N>x<N>_w2p8_l1p25_m{0,1,2}_d{0,1e-09}.mat nella cartella corrente. Uscite: out_notte/
if nargin < 1, N = 80; end
out = fullfile(pwd, 'out_notte');  if ~exist(out, 'dir'), mkdir(out); end
st = 7/149;  nomeM = {'0: come Luigi3', '1: campionamento uniforme', '2: uniforme + RelTol 1e-7'};
fid = fopen(fullfile(out, 'report_notte.txt'), 'w');
fprintf(fid, 'Sensibilita'' a delta_a = 1e-9 (griglia %dx%d, omega 2.8, ll 1.25, c 0.1)\n', N, N);
fprintf(fid, '%-28s %12s %14s %14s %12s\n', 'metodo', 'SI cambiate', '|dMD|>1e-3', 'mediana|dMD|', 'FMD cambiate');
f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1350 1250]);
R = cell(3, 2);
for m = 0:2
    A = load(sprintf('L4_%dx%d_w2p8_l1p25_m%d_d0.mat', N, N, m));
    B = load(sprintf('L4_%dx%d_w2p8_l1p25_m%d_d1e-09.mat', N, N, m));
    R{m+1,1} = A;  R{m+1,2} = B;
    dSI = A.SI ~= B.SI;  dMD = abs(A.MD - B.MD);  dF = round(A.FMD/st) ~= round(B.FMD/st);
    fprintf(fid, '%-28s %11.1f%% %13.1f%% %14.2e %11.1f%%\n', nomeM{m+1}, 100*mean(dSI(:)), 100*mean(dMD(:) > 1e-3), median(dMD(:)), 100*mean(dF(:)));
    subplot(3,3,3*m+1); imagesc(A.a_assi, A.E_assi, A.SI); colormap(gca, [0.93 0.93 0.93; 0.16 0.47 0.84]); xlabel('a'); ylabel('E'); title(sprintf('metodo %s \\cdot M (\\delta = 0)', nomeM{m+1}(1)));
    subplot(3,3,3*m+2); imagesc(B.a_assi, B.E_assi, B.SI); colormap(gca, [0.93 0.93 0.93; 0.16 0.47 0.84]); xlabel('a'); ylabel('E'); title('M (\delta a = 1e-9)');
    subplot(3,3,3*m+3); imagesc(A.a_assi, A.E_assi, dSI); colormap(gca, [1 1 1; 0.85 0.2 0.2]); xlabel('a'); ylabel('E');
    title(sprintf('celle cambiate: %.1f%%', 100*mean(dSI(:))));
end
sgtitle({'Metodo di stima dell''armonica e sensibilita'' a \delta a = 1e-9', '0 = Luigi3 \cdot 1 = campioni uniformi su periodi interi \cdot 2 = 1 + tolleranze ode45 piu'' strette'});
exportgraphics(f, fullfile(out, 'F12_metodi_sensibilita.png'), 'Resolution', 150);  close(f);
fprintf(fid, '\nAccordo tra metodi (delta = 0), celle con stesso M:\n');
fprintf(fid, '  metodo 0 vs 2: %.1f%%\n  metodo 1 vs 2: %.1f%%\n', 100*mean(R{1,1}.SI(:) == R{3,1}.SI(:)), 100*mean(R{2,1}.SI(:) == R{3,1}.SI(:)));
fclose(fid);
fprintf('FINE confronto_metodi: %s\n', out);
end
