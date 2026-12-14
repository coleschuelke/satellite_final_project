function [] = plotSyms(YiMat,tau,phi,modSchemes,p)
%PLOTSYMS Summary of this function goes here
%   Detailed explanation goes here
N = p.sl.Nosympf;
idx = 1:N;

% Reference constellations indexed to match modSchemes categories (1:5)
c16 = ((-3:2:3) + 1j*(-3:2:3).') / sqrt(10);
c32 = ((-5:2:5) + 1j*(-5:2:5).') / sqrt(20);
c32 = c32(~(abs(real(c32))*sqrt(20) > 4.5 & abs(imag(c32))*sqrt(20) > 4.5));
refConst = { ...
    nan, ...
    [1, 1j, -1, -1j], ...
    [1, 1j, -1, -1j] * exp(1j*pi/4), ...
    c16(:), ...
    c32(:)};

fig = figure('Name', 'Symbol Sync & Demodulation');
tl = tiledlayout(fig, 4, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

% --- Top: Constellation (spans 2 rows, 2 columns) ---
axSym = nexttile(tl, [2, 2]);
hold(axSym, 'on');
theta = linspace(0, 2*pi, 200);
plot(axSym, cos(theta), sin(theta), ':', 'Color', [0.5 0.5 0.5], 'LineWidth', 1);
xline(axSym, 0, ':', 'Color', [0.5 0.5 0.5]);
yline(axSym, 0, ':', 'Color', [0.5 0.5 0.5]);

hScat = scatter(axSym, nan, nan, 20, 'filled', 'MarkerFaceAlpha', 0.65);
hRef = plot(axSym, nan, nan, '+', 'Color', '#EDB120', 'MarkerSize', 9, 'LineWidth', 1.5);
axis(axSym, 'equal');
xlim(axSym, [-2, 2]);
ylim(axSym, [-2, 2]);
grid(axSym, 'on');
xlabel(axSym, 'In-Phase (I)');
ylabel(axSym, 'Quadrature (Q)');
hTitle = title(axSym, '');

% --- Middle Left: tau estimate ---
axTau = nexttile(tl);
plot(axTau, idx, [tau(1), tau], 'LineWidth', 1.2);
hLineTau = xline(axTau, 1, '--', 'Color', '#D95319', 'LineWidth', 1.5);
xlim(axTau, [1, N]);
grid(axTau, 'on');
xlabel(axTau, 'Symbol Index');
ylabel(axTau, '\tau');
title(axTau, 'Timing Estimate (\tau)');

% --- Middle Right: phi estimate ---
axPhi = nexttile(tl);
plot(axPhi, idx, [phi(1), phi], 'LineWidth', 1.2);
hLinePhi = xline(axPhi, 1, '--', 'Color', '#D95319', 'LineWidth', 1.5);
xlim(axPhi, [1, N]);
grid(axPhi, 'on');
xlabel(axPhi, 'Symbol Index');
ylabel(axPhi, '\phi');
title(axPhi, 'Phase Estimate (\phi)');

% --- Bottom Strip: Detected Modulation ---
axMod = nexttile(tl, [1, 2]);
cats = categories(modSchemes);
stairs(axMod, idx, double(modSchemes), 'LineWidth', 1.2);
hLineMod = xline(axMod, 1, '--', 'Color', '#D95319', 'LineWidth', 1.5);
xlim(axMod, [1, N]);
ylim(axMod, [0.5, numel(cats) + 0.5]);
yticks(axMod, 1:numel(cats));
yticklabels(axMod, cats);
grid(axMod, 'on');
xlabel(axMod, 'Symbol Index');
title(axMod, 'Detected Modulation');

% Capture keypresses without blocking mouse zoom/pan
fig.KeyPressFcn = @(src, evt) set(src, 'UserData', evt.Key);

k = 1;
while k <= N && isvalid(fig)
    Ymik = YiMat(:, k);
    ref = refConst{double(modSchemes(k))};

    % Update constellation, reference points, and cursors in place
    hScat.XData = real(Ymik);
    hScat.YData = imag(Ymik);
    hRef.XData = real(ref);
    hRef.YData = imag(ref);
    hLineTau.Value = k;
    hLinePhi.Value = k;
    hLineMod.Value = k;
    hTitle.String = sprintf('Symbol %d / %d  |  %s   [\\rightarrow / Space: Next | \\leftarrow: Prev | q / Esc: Quit]', ...
        k, N, string(modSchemes(k)));
    drawnow;

    % Wait for a keypress or figure close
    fig.UserData = '';
    waitfor(fig, 'UserData');
    if ~isvalid(fig)
        break;
    end

    switch fig.UserData
        case {'q', 'escape'}
            break;
        case 'leftarrow'
            k = max(1, k - 1);
        case {'rightarrow', 'space', 'return'}
            k = k + 1;
    end
end


end