function [MDij, FMDij, SIij] = una_coppia4(iL, jL, da, de, omb, ll, cc, metodo, delta)
% DIAGNOSTICA del metodo di stima dell'armonica (richiesta di Luigi). Dinamica e sweep identici a Luigi3.m.
% metodo 0 = come Luigi3.m: proiezione sui punti (non uniformi) restituiti da ode45, tolleranze di default
% metodo 1 = campionamento UNIFORME su un numero INTERO di periodi della risposta (omega_f/2), tolleranze di default
% metodo 2 = come 1 + ode45 con RelTol 1e-7, AbsTol 1e-9 (le opzioni gia' presenti, commentate, nello script di Luigi)
% delta    = spostamento assoluto di a (es. 1e-9) per misurare la sensibilita' del risultato
    ED = iL*de + .1;
    AL = .5 + jL*da + delta;
    p.c = cc;  p.a = AL;  p.b = 1.0;  p.g = 9.8;  p.l = 1;
    p.E = ED;   p.ll = ll;  p.e = 1.0;  p.omega_base = omb;
    w_forward  = linspace(1.0, 8.0, 150);
    w_backward = fliplr(w_forward);
    amp_fwd = zeros(size(w_forward));
    amp_bwd = zeros(size(w_backward));
    T_max = 300;  tspan = [0 T_max];
    opts = odeset('RelTol', 1e-7, 'AbsTol', 1e-9);
    y0 = [0.05; 0.0];
    for i = 1:length(w_forward)
        p.wf = w_forward(i);
        [amp_fwd(i), y0] = passo(p, tspan, y0, T_max, metodo, opts);
    end
    [MF, KKF] = max(amp_fwd);
    for i = 1:length(w_backward)
        p.wf = w_backward(i);
        [amp_bwd(i), y0] = passo(p, tspan, y0, T_max, metodo, opts);
    end
    [MB, KKB] = max(amp_bwd);
    MDij  = abs(MF - MB);
    FMDij = abs(w_forward(1, KKF) - w_backward(1, KKB));
    SIij  = double(MF > MB);
end

function [A, y0] = passo(p, tspan, y0, T_max, metodo, opts)
    f = @(t,y) ode_system(t, y, p);
    if metodo == 0                                   % identico a Luigi3.m
        [t, y] = ode45(f, tspan, y0);
        phi = y(:,1);  t_ss = t > (T_max - 100);
        A = get_harmonic_amplitude(t(t_ss), phi(t_ss), p.wf);
        y0 = y(end,:)';
        return
    end
    if metodo == 2, sol = ode45(f, tspan, y0, opts); else, sol = ode45(f, tspan, y0); end
    wr = p.wf / 2;  Tp = 2*pi / wr;  np = floor(100 / Tp);         % numero intero di periodi negli ultimi 100 s
    ns = 64 * np;  tt = (T_max - np*Tp) + (0:ns-1) * (np*Tp / ns);  % 64 campioni uniformi per periodo
    ph = deval(sol, tt, 1);  s = ph - mean(ph);
    c = (2/ns) * sum(s .* cos(wr * tt));  d = (2/ns) * sum(s .* sin(wr * tt));
    A = sqrt(c^2 + d^2);
    y0 = sol.y(:, end);
end

function dydt = ode_system(t, y, p)
    phi  = y(1);
    dphi = y(2);
    term_omega     = (p.omega_base)^2;
    forcing_term   = (term_omega + p.a * p.b * cos(p.wf * t));
    nonlinear_term = ((p.E / p.ll) * cos(phi) + 0.5 * sin(2 * phi));
    restoring_term = (p.g / p.ll) * sin(phi);
    dphi_dt  = dphi;
    ddphi_dt = -p.c * dphi + (forcing_term * nonlinear_term) - restoring_term;
    dydt = [dphi_dt; ddphi_dt];
end

function A_harm = get_harmonic_amplitude(t, phi_ss, wf)
    omega_resp = wf / 2;
    signal = phi_ss - mean(phi_ss);
    cos_component = (2 / length(signal)) * sum(signal .* cos(omega_resp * t));
    sin_component = (2 / length(signal)) * sum(signal .* sin(omega_resp * t));
    A_harm = sqrt(cos_component^2 + sin_component^2);
end
