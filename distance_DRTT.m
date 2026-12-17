% calculate the distance to the DRTT from sweet spot map
D = fullfile(ea_getconnectomebase('dMRI'), 'FOCUS Atlas Connectome (Friedrich 2026)');
f = dir(fullfile(D, 'dDRTT*_right.mat'));  f = f(~startsWith({f.name}, '._'));
P = cell2mat(arrayfun(@(x) double(getfield(load(fullfile(D, x.name), 'fibers'), 'fibers')), f, 'Uni', 0));
d = @(p) min(vecnorm(P(:, 1:3) - p, 2, 2));
fprintf('%d streamlines; peak %.2f mm; centre of mass %.2f mm\n', ...
    numel(unique(P(:, 4))) * numel(f), d([12.5 -13.5 -4.5]), d([12.6 -13.5 -4.74]))