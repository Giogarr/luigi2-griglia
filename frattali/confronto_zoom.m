function confronto_zoom(fileOrig, fileZoom)
% CONFRONTO_ZOOM  Confronta una matrice MD/FMD intera con il suo zoom 4x (stessa omega, ll, c).
% Ogni 4 punti dello zoom ricadono sulla griglia originale: per quei punti si confrontano
% i parametri (a, E) bit a bit e i risultati MD. Uscite in ./out_confronto: F11 png + confronto.txt
if nargin < 1, fileOrig = 'MDFMD_400x400_w2p8_l1p25.mat'; end
if nargin < 2, fileZoom = 'MDFMD_400x400_w2p8_l1p25_z2_0p5_0p1_0p05.mat'; end
base = fileparts(mfilename('fullpath'));  dati = fileparts(base);  out = fullfile(base, 'out_confronto');
if ~exist(out, 'dir'), mkdir(out); end
O = load(fullfile(dati, fileOrig));  Z = load(fullfile(dati, fileZoom));
[NI, NJ] = size(O.MD);  ao = 0.5 + (1:NJ) * (2/NJ);  Eo = 0.1 + (1:NI) * (0.2/NI);
az = Z.a_assi;  Ez = Z.E_assi;  r = round((2/NJ) / (Z.as/NJ));   % fattore di zoom (qui 4)
iz = r:r:NI;  jz = r:r:NJ;                                          % indici zoom sui punti della griglia originale
[~, jo] = min(abs(ao(:) - az(jz)), [], 1);  [~, io] = min(abs(Eo(:) - Ez(iz)), [], 1);   % indici corrispondenti nell'originale
pa = ao(jo) == az(jz);  pE = Eo(io) == Ez(iz);  stessi = pE(:) & pa(:)';                 % parametri identici bit a bit
dMD = abs(Z.MD(iz, jz) - O.MD(io, jo));
fid = fopen(fullfile(out, 'confronto.txt'), 'w');
fprintf(fid, 'zoom %s su %s: fattore %d, %d x %d punti in comune\n', fileZoom, fileOrig, r, numel(iz), numel(jz));
fprintf(fid, 'max |a_zoom - a_orig| = %.3g · max |E_zoom - E_orig| = %.3g\n', max(abs(ao(jo) - az(jz))), max(abs(Eo(io) - Ez(iz))));
fprintf(fid, 'parametri identici bit a bit: %d celle -> MD identico in %d\n', nnz(stessi), nnz(dMD(stessi) == 0));
fprintf(fid, 'parametri diversi di 1 ulp (~4e-16): %d celle -> MD identico in %d, |dMD| > 1e-3 in %d\n', ...
    nnz(~stessi), nnz(dMD(~stessi) == 0), nnz(dMD(~stessi) > 1e-3));
fclose(fid);
C = zeros(size(stessi));  C(stessi & dMD == 0) = 1;  C(~stessi & dMD <= 1e-3) = 2;  C(~stessi & dMD > 1e-3) = 3;
f = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1500 620]);
subplot(1,2,1); imagesc(ao(jo), Eo(io), C, [0 3]); colormap(gca, [1 1 1; 0.75 0.75 0.75; 0.3 0.55 0.9; 0.85 0.2 0.2]);
xlabel('a'); ylabel('E'); title({'punti comuni alle due griglie', 'grigio: parametri identici -> MD identico \cdot blu: 1 ulp, |\DeltaMD| \leq 1e-3 \cdot rosso: 1 ulp, |\DeltaMD| > 1e-3'});
subplot(1,2,2); imagesc(ao(jo), Eo(io), log10(dMD + 1e-17)); colormap(gca, parula); c = colorbar; c.Label.String = 'log_{10} |\DeltaMD|';
xlabel('a'); ylabel('E'); title('|MD_{zoom} - MD_{orig}| negli stessi punti (1e-17 = identico)');
sgtitle({'F11 \cdot sensibilita'': una variazione di a di 1 ulp (~4e-16) cambia MD?', strrep([fileOrig ' vs ' fileZoom], '_', '\_')});
exportgraphics(f, fullfile(out, 'F11_sensibilita_1ulp.png'), 'Resolution', 150); close(f);
fprintf('FINE confronto_zoom: %s\n', out);
end
