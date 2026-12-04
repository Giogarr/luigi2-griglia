function verifica_ci4(omb, ll, cc)
% Gate: il metodo 0 della chain Luigi4 deve dare MD e FMD identici a Luigi3.m originale (10x10, stessi parametri).
    a = {omb, ll, cc};  for q = 1:3, if ischar(a{q}), a{q} = str2double(a{q}); end, end;  [omb, ll, cc] = a{:};
    src = fileread('Luigi3.m');
    src = strrep(src, 'p.omega_base = 3.13;', sprintf('p.omega_base = %.15g;', omb));
    src = strrep(src, 'p.ll  = 1;', sprintf('p.ll  = %.15g;', ll));
    src = strrep(src, 'p.c = 0.1;', sprintf('p.c = %.15g;', cc));
    fid = fopen('Luigi3_rif.m','w'); fwrite(fid, src); fclose(fid);
    [MD_o, FMD_o] = esegui('Luigi3_rif.m');
    run_shard4(1, 1, 10, 10, omb, ll, cc, 0, 0);
    nome = merge_shards4(10, 10, omb, ll, cc, 0, 0);  S = load([nome '.mat']);  delete('shard_1.mat');
    ok = isequal(MD_o, S.MD) && isequal(FMD_o, S.FMD);
    fprintf('VERIFICA metodo 0 = Luigi3.m (MD e FMD identiche): %s\n', string(ok));
    if ~ok; error('VERIFICA fallita'); end
end
function [MD, FMD] = esegui(nome)
    try
        run(nome);
    catch err
        if ~(contains(err.message, 'SI') && exist('MD','var') && exist('FMD','var')), rethrow(err); end
    end
end
