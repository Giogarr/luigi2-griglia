function run_shard4(k, K, NI, NJ, omb, ll, cc, metodo, delta)
    a = {k, K, NI, NJ, omb, ll, cc, metodo, delta};
    for q = 1:numel(a), if ischar(a{q}), a{q} = str2double(a{q}); end, end
    [k, K, NI, NJ, omb, ll, cc, metodo, delta] = a{:};
    da = 2/NJ;  de = .2/NI;  idx = k:K:NI*NJ;
    MDv = nan(size(idx));  FMDv = nan(size(idx));  SIv = nan(size(idx));
    try
        if isempty(gcp('nocreate')); parpool('Processes'); end
        nw = gcp().NumWorkers;  modo = sprintf('parfor %d worker', nw);
    catch err
        nw = 0;  modo = ['seriale: ' err.message];
    end
    fprintf('[Luigi4] shard %d/%d · omega_base %.4g · ll %.4g · c %.4g · metodo %d · delta %g · %d coppie · %s\n', k, K, omb, ll, cc, metodo, delta, numel(idx), modo);
    t0 = tic;
    parfor (q = 1:numel(idx), nw)
        [iL, jL] = ind2sub([NI NJ], idx(q));
        [MDv(q), FMDv(q), SIv(q)] = una_coppia4(iL, jL, da, de, omb, ll, cc, metodo, delta);
    end
    el = toc(t0);
    fprintf('shard %d: %.1f min · %.1f s/coppia (tempo reale)\n', k, el/60, el/numel(idx));
    save(sprintf('shard_%d.mat', k), 'idx', 'MDv', 'FMDv', 'SIv', 'NI', 'NJ', 'el', 'omb', 'll', 'cc', 'metodo', 'delta');
end
