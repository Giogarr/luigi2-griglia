function nome = merge_shards4(NI, NJ, omb, ll, cc, metodo, delta)
    a = {NI, NJ, omb, ll, cc, metodo, delta};
    for q = 1:numel(a), if ischar(a{q}), a{q} = str2double(a{q}); end, end
    [NI, NJ, omb, ll, cc, metodo, delta] = a{:};
    MDv = nan(NI*NJ,1);  FMDv = MDv;  SIv = MDv;  cnt = zeros(NI*NJ,1);  t_tot = 0;
    f = dir('**/shard_*.mat');
    for n = 1:numel(f)
        S = load(fullfile(f(n).folder, f(n).name));
        assert(isfield(S,'metodo') && S.metodo == metodo && S.delta == delta && S.omb == omb && S.ll == ll && S.cc == cc && S.NI == NI, 'shard %s diversa', f(n).name);
        MDv(S.idx) = S.MDv;  FMDv(S.idx) = S.FMDv;  SIv(S.idx) = S.SIv;  cnt(S.idx) = cnt(S.idx) + 1;  t_tot = t_tot + S.el;
    end
    assert(all(cnt == 1), '%d celle mancanti o doppie', nnz(cnt ~= 1));
    assert(all(isfinite(MDv)) && all(isfinite(FMDv)), 'valori non finiti');
    MD = reshape(MDv, NI, NJ);  FMD = reshape(FMDv, NI, NJ);  SI = reshape(SIv, NI, NJ);
    a_assi = .5 + (1:NJ)*(2/NJ) + delta;  E_assi = .1 + (1:NI)*(.2/NI);  omega_base = omb;  p_ll = ll;  p_c = cc;
    nome = sprintf('L4_%dx%d_w%s_l%s_m%d_d%s', NI, NJ, strrep(num2str(omb),'.','p'), strrep(num2str(ll),'.','p'), metodo, strrep(sprintf('%g', delta),'.','p'));
    save([nome '.mat'], 'MD', 'FMD', 'SI', 'NI', 'NJ', 'a_assi', 'E_assi', 'omega_base', 'p_ll', 'p_c', 'metodo', 'delta');
    fprintf('[Luigi4] metodo %d · delta %g · VERIFICA merge: OK · %d shard · %d celle · somma tempi %.2f h\n', metodo, delta, numel(f), NI*NJ, t_tot/3600);
end
