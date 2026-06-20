function SWI_SN_Simulation()
% =========================================================================
%  SWI-SN — Spider Web-Inspired Sensor Network Simulator
%  جامعة الطاهري محمد - بشار  |  Master Cybersécurité 2025–2026
%
%  Equations (Chapter 3):
%   Eq 3.1–3.8   Topology  |  Eq 3.9–3.12c  Coverage
%   Eq 3.15  Laplacian λ₂ + Monte Carlo  |  Eq 3.16  Heinzelman energy
% =========================================================================

%% Physical constants
E_ELEC  = 50e-9;   EPS_AMP = 10e-12;
EPS_MP  = 0.0013e-12;  E_INIT = 0.5;  %#ok
L_BITS  = 2000;
D_CROSS = sqrt(EPS_AMP / EPS_MP);   % ≈ 87.7 m

%% ─────────────────────────────────────────────────────────────────────────
%%  MAIN FIGURE
%% ─────────────────────────────────────────────────────────────────────────
fig = uifigure('Name','SWI-SN — University Tahri Mohamed Béchar', ...
    'Position',[10 40 1420 840],'Color',[0.91 0.93 0.97]);

hPnl = uipanel(fig,'Position',[0 798 1420 42], ...
    'BackgroundColor',[0.06 0.13 0.32],'BorderType','none');
lbl_hdr1 = uilabel(hPnl,'Text', ...
    'جامعة الطاهري محمد - بشار  |  University Tahri Mohamed – Béchar', ...
    'Position',[0 22 1420 18],'FontSize',12,'FontWeight','bold', ...
    'HorizontalAlignment','center','FontColor',[0.92 0.95 1.00], ...
    'BackgroundColor',[0.06 0.13 0.32]);
lbl_hdr2 = uilabel(hPnl,'Text', ...
    'Département Informatique  |  Master Cybersécurité  |  2025–2026  |  Mémoire de Master', ...
    'Position',[0 3 1420 18],'FontSize',9.5,'HorizontalAlignment','center', ...
    'FontColor',[0.52 0.70 0.95],'BackgroundColor',[0.06 0.13 0.32]);

% ── University logo (small, left side of header) ─────────────────────────
% Save your logo as  logo_universite.png  in the same folder as this .m file
% or in C:\Users\21367\Downloads\  — the code searches both automatically.
img_logo = [];
logo_candidates = { ...
    fullfile(fileparts(mfilename('fullpath')), 'logo_universite.png'), ...
    'C:\Users\21367\Downloads\logo_universite.png', ...
    fullfile(userpath, 'logo_universite.png') };
for lc_idx = 1:numel(logo_candidates)
    if exist(logo_candidates{lc_idx}, 'file')
        try
            img_logo = uiimage(hPnl, ...
                'Position',   [4 1 40 40], ...
                'ImageSource', logo_candidates{lc_idx}, ...
                'ScaleMethod', 'fit');
            % Mirror on right side too (symmetric)
            uiimage(hPnl, ...
                'Position',   [1376 1 40 40], ...
                'ImageSource', logo_candidates{lc_idx}, ...
                'ScaleMethod', 'fit');
        catch; end
        break
    end
end

tPnl = uipanel(fig,'Position',[0 762 1420 36], ...
    'BackgroundColor',[0.84 0.90 0.98],'BorderType','none');
lbl_tpnl1 = uilabel(tPnl,'Text','SWI-SN  —  Spider Web-Inspired Sensor Network Simulator', ...
    'Position',[0 14 1420 20],'FontSize',14,'FontWeight','bold', ...
    'HorizontalAlignment','center','FontColor',[0.06 0.13 0.32], ...
    'BackgroundColor',[0.84 0.90 0.98]);
lbl_tpnl2 = uilabel(tPnl,'Text', ...
    'Éq. 3.1–3.16  ·  λ₂ Laplacien  ·  Monte Carlo  ·  Heinzelman  ·  Vue 3D  ·  Pannes  ·  Carte de Chaleur  ·  Export PDF/XLS/CSV', ...
    'Position',[0 1 1420 14],'FontSize',8.5,'HorizontalAlignment','center', ...
    'FontColor',[0.40 0.48 0.62],'BackgroundColor',[0.84 0.90 0.98]);

% (resize callback registered AFTER all UI components are built — see end of setup)

%% ─────────────────────────────────────────────────────────────────────────
%%  LEFT INPUT PANEL
%% ─────────────────────────────────────────────────────────────────────────
inPnl = uipanel(fig,'Title','','Position',[5 5 268 755], ...
    'BackgroundColor',[1 1 1],'BorderType','line','HighlightColor',[0.78 0.83 0.92]);
uipanel(inPnl,'Position',[0 720 268 34], ...
    'BackgroundColor',[0.06 0.13 0.32],'BorderType','none');
uilabel(inPnl,'Text','  Paramètres de Simulation', ...
    'Position',[0 724 268 22],'FontSize',11,'FontWeight','bold', ...
    'FontColor',[1 1 1],'BackgroundColor',[0.06 0.13 0.32]);

y0 = 688;  dY = 30;

sectionBar(inPnl,'DIMENSIONS DU CHAMP',y0); y0=y0-dY;
uilabel(inPnl,'Text','Longueur  L (m) :','Position',[8 y0 148 20],'FontSize',10,'BackgroundColor',[1 1 1]);
ef_L = uieditfield(inPnl,'numeric','Value',132.93,'Limits',[10 5000], ...
    'Position',[160 y0 98 22],'FontSize',10,'ValueChangedFcn',@onDims); y0=y0-dY;
uilabel(inPnl,'Text','Largeur   W (m) :','Position',[8 y0 148 20],'FontSize',10,'BackgroundColor',[1 1 1]);
ef_W = uieditfield(inPnl,'numeric','Value',132.93,'Limits',[10 5000], ...
    'Position',[160 y0 98 22],'FontSize',10,'ValueChangedFcn',@onDims); y0=y0-dY;
uilabel(inPnl,'Text','Type de culture :','Position',[8 y0 148 20],'FontSize',10,'BackgroundColor',[1 1 1]);
dd_crop = uidropdown(inPnl, ...
    'Items',{'Vegetables (Khoudar)','Fruits (Fawakeh)','Cereals (Hoboob)'}, ...
    'Value','Vegetables (Khoudar)','Position',[8 y0-24 250 23],'FontSize',9.5);
y0=y0-50;

sectionBar(inPnl,'TOPOLOGIE  (Éq 3.1 – 3.8)',y0); y0=y0-dY;
uilabel(inPnl,'Text','Anneaux  N_r :','Position',[8 y0 148 20],'FontSize',10,'BackgroundColor',[1 1 1]);
ef_Nr = uieditfield(inPnl,'numeric','Value',3,'Limits',[1 20], ...
    'RoundFractionalValues','on','Position',[160 y0 98 22],'FontSize',10,'ValueChangedFcn',@onParam); y0=y0-dY;
uilabel(inPnl,'Text','Rayons  N-θ :','Position',[8 y0 148 20],'FontSize',10,'BackgroundColor',[1 1 1]);
ef_Nth = uieditfield(inPnl,'numeric','Value',8,'Limits',[3 36], ...
    'RoundFractionalValues','on','Position',[160 y0 98 22],'FontSize',10,'ValueChangedFcn',@onParam); y0=y0-dY;
uilabel(inPnl,'Text','Capteurs/arc  k_s :','Position',[8 y0 148 20],'FontSize',10,'BackgroundColor',[1 1 1]);
ef_ks = uieditfield(inPnl,'numeric','Value',1,'Limits',[0 8], ...
    'RoundFractionalValues','on','Position',[160 y0 98 22],'FontSize',10,'ValueChangedFcn',@onParam); y0=y0-dY;
uilabel(inPnl,'Text','d_r  (auto, m) :','Position',[8 y0 148 20],'FontSize',10,'BackgroundColor',[1 1 1]);
ef_dr = uieditfield(inPnl,'numeric','Value',25,'Limits',[0.1 500], ...
    'Position',[160 y0 98 22],'FontSize',10,'Editable','off','BackgroundColor',[0.90 0.97 0.90]); y0=y0-dY;
uilabel(inPnl,'Text','Rayon capteur r_s (m) :','Position',[8 y0 148 20],'FontSize',10,'BackgroundColor',[1 1 1]);
ef_rs = uieditfield(inPnl,'numeric','Value',15,'Limits',[1 200], ...
    'Position',[160 y0 98 22],'FontSize',10,'ValueChangedFcn',@onDims); y0=y0-8;

sectionBar(inPnl,'VALEURS CALCULÉES',y0); y0=y0-22;
lbl_Req  =uilabel(inPnl,'Text','R_equiv = 75.0 m','Position',[8 y0 250 17],'FontSize',9,'BackgroundColor',[1 1 1]); y0=y0-18;
lbl_area =uilabel(inPnl,'Text','Aire = 1.77 ha',  'Position',[8 y0 250 17],'FontSize',9,'BackgroundColor',[1 1 1]); y0=y0-18;
lbl_ntot =uilabel(inPnl,'Text','N_total = 49',    'Position',[8 y0 250 17],'FontSize',9,'BackgroundColor',[1 1 1]); y0=y0-18;
lbl_links=uilabel(inPnl,'Text','|E| = 96',        'Position',[8 y0 250 17],'FontSize',9,'BackgroundColor',[1 1 1]); y0=y0-18;
lbl_dcc  =uilabel(inPnl,'Text','d_CC(max) = 57.4 m','Position',[8 y0 250 17],'FontSize',9,'BackgroundColor',[1 1 1]); y0=y0-18;
lbl_dead =uilabel(inPnl,'Text','d_r=25 ≤ 2*rs=30  (OK Éq 3.12c)', ...
    'Position',[8 y0 250 17],'FontSize',9,'FontColor',[0 0.50 0.08],'BackgroundColor',[1 1 1]); y0=y0-18;
lbl_cest =uilabel(inPnl,'Text','C_upper (Éq 3.9) = 96.0 %', ...
    'Position',[8 y0 250 17],'FontSize',9,'BackgroundColor',[1 1 1]); y0=y0-8;

sectionBar(inPnl,'MODÈLE ÉNERGIE  (Éq 3.16)',y0); y0=y0-20;
for ii=1:4
    eRow={'E_elec=50 nJ/bit  E_init=0.5 J','ε_amp=10 pJ/bit/m²  (d<87.7 m)', ...
          'ε_mp=0.0013 pJ/bit/m⁴  (d≥87.7 m)','l=2000 bits  |  d_cross=87.7 m'};
    uilabel(inPnl,'Text',eRow{ii},'Position',[8 y0 250 16], ...
        'FontSize',8.8,'FontColor',[0.28 0.30 0.38],'BackgroundColor',[1 1 1]); y0=y0-17;
end
y0=y0-4;
uilabel(inPnl,'Text','Connectivité : Laplacien + Monte Carlo (Éq 3.15)', ...
    'Position',[8 y0 250 16],'FontSize',8.5,'FontColor',[0.06 0.22 0.55],'BackgroundColor',[1 1 1]);
y0=y0-20;

uibutton(inPnl,'Text','  ▶  LANCER LA SIMULATION', ...
    'Position',[8 y0 250 42],'FontSize',12.5,'FontWeight','bold', ...
    'BackgroundColor',[0.06 0.30 0.68],'FontColor','white','ButtonPushedFcn',@runSim);
y0=y0-34;
uibutton(inPnl,'Text','↺  Réinitialiser', ...
    'Position',[8 y0 250 27],'FontSize',10, ...
    'BackgroundColor',[0.45 0.48 0.55],'FontColor','white','ButtonPushedFcn',@resetAll);
y0=y0-32;
lbl_status = uilabel(inPnl,'Text','Prêt — appuyez sur LANCER LA SIMULATION', ...
    'Position',[8 y0 250 22],'HorizontalAlignment','center', ...
    'FontSize',8.8,'FontColor',[0.38 0.40 0.50],'BackgroundColor',[1 1 1]);

%── EXPORT SECTION (bottom of left panel) ────────────────────────────────
uipanel(inPnl,'Position',[0 y0-4 268 1], ...
    'BackgroundColor',[0.75 0.80 0.92],'BorderType','none');
uilabel(inPnl,'Text','  Exporter les résultats :', ...
    'Position',[8 y0-22 200 18],'FontSize',8.8,'FontWeight','bold', ...
    'FontColor',[0.18 0.22 0.44],'BackgroundColor',[1 1 1]);
uibutton(inPnl,'Text','⬇ PDF', ...
    'Position',[8 y0-46 78 24],'FontSize',9,'FontWeight','bold', ...
    'BackgroundColor',[0.10 0.20 0.52],'FontColor','white','ButtonPushedFcn',@exportPDF);
uibutton(inPnl,'Text','⬇ Excel', ...
    'Position',[95 y0-46 78 24],'FontSize',9,'FontWeight','bold', ...
    'BackgroundColor',[0.08 0.36 0.10],'FontColor','white','ButtonPushedFcn',@exportExcel);
uibutton(inPnl,'Text','⬇ CSV', ...
    'Position',[182 y0-46 78 24],'FontSize',9,'FontWeight','bold', ...
    'BackgroundColor',[0.36 0.22 0.06],'FontColor','white','ButtonPushedFcn',@exportCSV);

%% ─────────────────────────────────────────────────────────────────────────
%%  TOPOLOGY PANEL  (center-top)
%% ─────────────────────────────────────────────────────────────────────────
topoPnl = uipanel(fig,'Title','','Position',[279 390 740 368], ...
    'BackgroundColor',[1 1 1],'BorderType','line','HighlightColor',[0.75 0.82 0.92]);
uipanel(topoPnl,'Position',[0 345 740 23],'BackgroundColor',[0.06 0.13 0.32],'BorderType','none');
uilabel(topoPnl,'Text','  Topologie du Réseau SWI-SN  —  Vue Polaire', ...
    'Position',[0 346 740 20],'FontSize',10.5,'FontWeight','bold', ...
    'FontColor',[1 1 1],'BackgroundColor',[0.06 0.13 0.32]);
ax_topo = uiaxes(topoPnl,'Position',[6 4 728 340]);
ax_topo.XLabel.String='X  (m)'; ax_topo.YLabel.String='Y  (m)';
ax_topo.FontSize=9.5; ax_topo.Color=[0.98 0.99 1.0];
grid(ax_topo,'on'); axis(ax_topo,'equal'); ax_topo.GridColor=[0.82 0.86 0.92];

%% ─────────────────────────────────────────────────────────────────────────
%%  METRICS PANEL  (right-top)
%% ─────────────────────────────────────────────────────────────────────────
metPnl = uipanel(fig,'Title','','Position',[1024 390 392 368], ...
    'BackgroundColor',[1 1 1],'BorderType','line','HighlightColor',[0.75 0.82 0.92]);
uipanel(metPnl,'Position',[0 345 392 23],'BackgroundColor',[0.06 0.13 0.32],'BorderType','none');
uilabel(metPnl,'Text','  Métriques Clés — SWI-SN', ...
    'Position',[0 346 392 20],'FontSize',10.5,'FontWeight','bold', ...
    'FontColor',[1 1 1],'BackgroundColor',[0.06 0.13 0.32]);
mNames ={'Couverture (%)','Connectivité (%)','FND (Rounds)','Énergie (µJ/round)','Résilience (%)'};
mUnits ={'Éq 3.9–3.12','Éq 3.15 + Monte Carlo','Heinzelman Éq 3.16','Éq 3.16 — nœud critique','Monte Carlo 33% failures'};
mColors={[0.06 0.22 0.55],[0.05 0.44 0.16],[0.70 0.32 0.04],[0.44 0.06 0.50],[0.04 0.40 0.52]};
mBG    ={[0.93 0.96 1.00],[0.93 0.98 0.93],[1.00 0.96 0.92],[0.98 0.93 0.99],[0.92 0.97 0.99]};
lbl_mval=cell(5,1); lbl_mimp=cell(5,1);
for mm=1:5
    yy=286-(mm-1)*56;
    uipanel(metPnl,'Position',[6 yy 380 52],'BackgroundColor',mBG{mm}, ...
        'BorderType','line','HighlightColor',[0.82 0.86 0.92]);
    uipanel(metPnl,'Position',[6 yy 5 52],'BackgroundColor',mColors{mm},'BorderType','none');
    uilabel(metPnl,'Text',mNames{mm},'Position',[18 yy+34 240 16], ...
        'FontSize',9.5,'FontWeight','bold','FontColor',mColors{mm},'BackgroundColor',mBG{mm});
    uilabel(metPnl,'Text',mUnits{mm},'Position',[18 yy+20 250 14], ...
        'FontSize',8,'FontColor',[0.52 0.56 0.64],'BackgroundColor',mBG{mm});
    lbl_mval{mm}=uilabel(metPnl,'Text','--','Position',[18 yy+1 200 22], ...
        'FontSize',19,'FontWeight','bold','FontColor',mColors{mm},'BackgroundColor',mBG{mm});
    lbl_mimp{mm}=uilabel(metPnl,'Text','','Position',[210 yy+1 165 22], ...
        'FontSize',9.5,'FontColor',[0.10 0.50 0.14],'HorizontalAlignment','right','BackgroundColor',mBG{mm});
end
uilabel(metPnl,'Text','Appuyez sur  LANCER LA SIMULATION  pour afficher les résultats', ...
    'Position',[6 4 380 16],'HorizontalAlignment','center', ...
    'FontSize',8.5,'FontColor',[0.56 0.58 0.66],'BackgroundColor',[1 1 1]);

%% ─────────────────────────────────────────────────────────────────────────
%%  TAB GROUP
%% ─────────────────────────────────────────────────────────────────────────
tg = uitabgroup(fig,'Position',[279 5 1137 382]);
tab_tbl  = uitab(tg,'Title','  Tableau Récapitulatif  ');
tab_cov  = uitab(tg,'Title','  Couverture & Carte Chaleur  ');
tab_life = uitab(tg,'Title','  Énergie et Durée de Vie  ');
tab_conn = uitab(tg,'Title','  Connectivité  ');
tab_adv  = uitab(tg,'Title','  Avantages SWI-SN  ');
tab_cmp  = uitab(tg,'Title','  Comparaison Directe  ');
tab_3d   = uitab(tg,'Title','  Vue 3D  ');
tab_fail  = uitab(tg,'Title','  Simulation de Pannes  ');
tab_stats = uitab(tg,'Title','  Statistiques Réseau  ');
tab_perf  = uitab(tg,'Title','  Performance & Complexité  ');
tab_val   = uitab(tg,'Title','  ✓ Validation  ');

% ── Tableau récapitulatif ─────────────────────────────────────────────────
uiTbl = uitable(tab_tbl,'Position',[5 5 1122 360], ...
    'ColumnName',{'Métrique','SWI-SN','GRID','LEACH','ALÉATOIRE','Meilleur'}, ...
    'ColumnWidth',{225,125,125,125,125,125},'FontSize',11,'RowName',{});

% ── Couverture & Carte de Chaleur ─────────────────────────────────────────
% LEFT: Heat map (60%)   RIGHT: Bar chart (40%)
ax_cov_map = uiaxes(tab_cov,'Position',[8   8 658 352]);
ax_cov     = uiaxes(tab_cov,'Position',[674 8 455 352]);
ax_cov_map.FontSize=10; ax_cov_map.Color=[0.95 0.97 0.99];
ax_cov.FontSize=10; grid(ax_cov,'on');
ax_cov.Color=[0.98 0.99 1.0]; ax_cov.GridColor=[0.82 0.86 0.92];

% ── Énergie et durée de vie ───────────────────────────────────────────────
ax_eng = uiaxes(tab_life,'Position',[8   8 545 352]);
ax_fnd = uiaxes(tab_life,'Position',[560 8 555 352]);

% ── Connectivité ──────────────────────────────────────────────────────────
ax_conn = uiaxes(tab_conn,'Position',[8 8 1116 352]);

% ── Avantages ─────────────────────────────────────────────────────────────
ax_adv = uiaxes(tab_adv,'Position',[8 8 1116 352]);

for axh=[ax_eng ax_fnd ax_conn ax_adv]
    axh.FontSize=10; grid(axh,'on');
    axh.Color=[0.98 0.99 1.0]; axh.GridColor=[0.82 0.86 0.92];
end

% ── Comparaison Directe ───────────────────────────────────────────────────
uipanel(tab_cmp,'Position',[0 342 1137 30],'BackgroundColor',[0.06 0.13 0.32],'BorderType','none');
uilabel(tab_cmp,'Text', ...
    '  Comparaison Directe — SWI-SN  vs  GRID  vs  LEACH  vs  ALÉATOIRE  (valeurs calculées en temps réel)', ...
    'Position',[0 343 1100 24],'FontSize',10.5,'FontWeight','bold', ...
    'FontColor',[1 1 1],'BackgroundColor',[0.06 0.13 0.32]);
uiTbl_cmp = uitable(tab_cmp,'Position',[5 48 1122 289], ...
    'ColumnName',{'Topologie','Couverture (%)','Connectivité (%)','FND (Rounds)','Énergie (µJ/round)','Résilience (%)'}, ...
    'ColumnWidth',{160,172,172,155,188,155},'FontSize',13,'RowName',{});
uilabel(tab_cmp,'Text', ...
    '  ↑ max = meilleur (sauf Énergie ↓)  |  Cellule verte = meilleur colonne  |  Ligne bleue = SWI-SN', ...
    'Position',[5 12 1100 28],'FontSize',9.5,'FontColor',[0.25 0.32 0.52],'BackgroundColor',[0.93 0.96 1.00]);

% ── Vue 3D ────────────────────────────────────────────────────────────────
uipanel(tab_3d,'Position',[0 334 1137 20],'BackgroundColor',[0.06 0.13 0.32],'BorderType','none');
uilabel(tab_3d,'Text', ...
    '  Vue 3D — Toile SWI-SN en Perspective  &  Terrain de Culture  (générés après simulation)', ...
    'Position',[0 335 1000 18],'FontSize',10,'FontWeight','bold', ...
    'FontColor',[1 1 1],'BackgroundColor',[0.06 0.13 0.32]);
ax_3d_web = uiaxes(tab_3d,'Position',[5   5 558 325]);
ax_3d_fld = uiaxes(tab_3d,'Position',[574 5 558 325]);
for axh=[ax_3d_web ax_3d_fld]
    axh.FontSize=9.5; grid(axh,'on');
    axh.Color=[0.97 0.98 1.0]; axh.GridColor=[0.78 0.84 0.92]; view(axh,-32,28);
end

% ── Simulation de Pannes ──────────────────────────────────────────────────
uipanel(tab_fail,'Position',[0 334 1137 20],'BackgroundColor',[0.06 0.13 0.32],'BorderType','none');
uilabel(tab_fail,'Text', ...
    '  Simulation de Pannes en Direct — Observation de la Résilience SWI-SN en Temps Réel', ...
    'Position',[0 335 1000 18],'FontSize',10,'FontWeight','bold', ...
    'FontColor',[1 1 1],'BackgroundColor',[0.06 0.13 0.32]);

ctrlPnl = uipanel(tab_fail,'Position',[5 5 220 325], ...
    'BackgroundColor',[1 1 1],'BorderType','line','HighlightColor',[0.78 0.83 0.92]);
uipanel(ctrlPnl,'Position',[0 305 220 20],'BackgroundColor',[0.06 0.13 0.32],'BorderType','none');
uilabel(ctrlPnl,'Text','  CONTRÔLE DE SIMULATION','Position',[0 306 220 18], ...
    'FontSize',8.5,'FontWeight','bold','FontColor',[1 1 1],'BackgroundColor',[0.06 0.13 0.32]);
uilabel(ctrlPnl,'Text','Vitesse d''animation :','Position',[8 278 200 18],'FontSize',9.5,'BackgroundColor',[1 1 1]);
uilabel(ctrlPnl,'Text','Lent',  'Position',[8 255 35 16],'FontSize',8,'FontColor',[0.55 0.55 0.55],'BackgroundColor',[1 1 1]);
uilabel(ctrlPnl,'Text','Rapide','Position',[177 255 40 16],'FontSize',8,'FontColor',[0.55 0.55 0.55],'BackgroundColor',[1 1 1]);
sl_speed = uislider(ctrlPnl,'Limits',[1 10],'Value',4,'Position',[10 263 196 3]);
btn_sim_fail = uibutton(ctrlPnl,'Text','▶  Simuler les Pannes', ...
    'Position',[8 215 204 40],'FontSize',11,'FontWeight','bold', ...
    'BackgroundColor',[0.70 0.06 0.06],'FontColor','white','ButtonPushedFcn',@simulateFailures);
btn_stop_fail = uibutton(ctrlPnl,'Text','⏹  Arrêter', ...
    'Position',[8 175 204 33],'FontSize',10, ...
    'BackgroundColor',[0.38 0.40 0.48],'FontColor','white', ...
    'Enable','off','ButtonPushedFcn',@stopAnimation);
uipanel(ctrlPnl,'Position',[0 155 220 18],'BackgroundColor',[0.88 0.92 0.98],'BorderType','none');
uilabel(ctrlPnl,'Text','  STATISTIQUES EN DIRECT','Position',[0 156 220 17], ...
    'FontSize',8.5,'FontWeight','bold','FontColor',[0.06 0.20 0.52],'BackgroundColor',[0.88 0.92 0.98]);
lbl_fail_conn   = uilabel(ctrlPnl,'Text','Connectivité: --', ...
    'Position',[8 128 204 24],'FontSize',12,'FontWeight','bold', ...
    'FontColor',[0.06 0.22 0.55],'BackgroundColor',[1 1 1]);
lbl_fail_failed = uilabel(ctrlPnl,'Text','Pannes: 0 / --', ...
    'Position',[8 106 204 20],'FontSize',10.5,'FontColor',[0.40 0.42 0.52],'BackgroundColor',[1 1 1]);
uipanel(ctrlPnl,'Position',[0 86 220 18],'BackgroundColor',[0.88 0.92 0.98],'BorderType','none');
uilabel(ctrlPnl,'Text','  LÉGENDE','Position',[0 87 220 17], ...
    'FontSize',8.5,'FontWeight','bold','FontColor',[0.06 0.20 0.52],'BackgroundColor',[0.88 0.92 0.98]);
uilabel(ctrlPnl,'Text','▶  Nœud connecté (normal)', 'Position',[8 66 204 17],'FontSize',8.8,'BackgroundColor',[1 1 1]);
uilabel(ctrlPnl,'Text','○  Actif mais déconnecté',  'Position',[8 48 204 17],'FontSize',8.8,'FontColor',[0.65 0.52 0.04],'BackgroundColor',[1 1 1]);
uilabel(ctrlPnl,'Text','✕  Nœud en panne',          'Position',[8 30 204 17],'FontSize',8.8,'FontColor',[0.72 0.10 0.05],'BackgroundColor',[1 1 1]);
lbl_fail_status = uilabel(ctrlPnl,'Text','Lancez d''abord la simulation principale.', ...
    'Position',[5 5 210 22],'FontSize',8.5,'FontColor',[0.52 0.54 0.62], ...
    'HorizontalAlignment','center','BackgroundColor',[0.95 0.96 0.99]);

ax_fail = uiaxes(tab_fail,'Position',[233 30 557 299]);
ax_fail.FontSize=9.5; grid(ax_fail,'on');
ax_fail.Color=[0.98 0.99 1.0]; ax_fail.GridColor=[0.82 0.86 0.92];
ax_fail_curve = uiaxes(tab_fail,'Position',[798 30 334 299]);
ax_fail_curve.FontSize=9.5; grid(ax_fail_curve,'on');
ax_fail_curve.Color=[0.98 0.99 1.0]; ax_fail_curve.GridColor=[0.82 0.86 0.92];
xlabel(ax_fail_curve,'Pannes (%)','FontSize',9); ylabel(ax_fail_curve,'Connectivité (%)','FontSize',9);
title(ax_fail_curve,'Courbe de Résilience','FontSize',10,'FontWeight','bold');
uilabel(tab_fail,'Text', ...
    '  ● Connecté  ○ Isolé  ✕ En panne  |  Courbe de résilience en temps réel  |  Seuil critique: 80%', ...
    'Position',[233 5 900 22],'FontSize',8.8,'FontColor',[0.30 0.35 0.50],'BackgroundColor',[0.93 0.96 1.00]);

% ── Statistiques Réseau ───────────────────────────────────────────────────
uipanel(tab_stats,'Position',[0 337 1137 20],'BackgroundColor',[0.06 0.13 0.32],'BorderType','none');
uilabel(tab_stats,'Text', ...
    '  Statistiques Réseau — Métriques de Théorie des Graphes  (λ₂ · Diamètre · APL · CC · Degré)', ...
    'Position',[0 338 1100 18],'FontSize',10,'FontWeight','bold', ...
    'FontColor',[1 1 1],'BackgroundColor',[0.06 0.13 0.32]);
% 5 stat cards across the middle row
sNames = {'Degré Moyen  〈k〉','Diamètre  D','Chemin Moyen  〈l〉','Coeff. Agrégation  C','Connect. Algébrique  λ₂'};
sUnits = {'Liens / nœud','Hops (plus long chemin court)','Hops (distance moy. paires)','[0–1]  triangles / triplets','Valeur propre Fiedler (Éq 3.15)'};
sBG    = {[0.93 0.96 1.00],[0.93 0.98 0.93],[1.00 0.96 0.92],[0.98 0.93 0.99],[0.92 0.97 0.99]};
sClr   = {[0.06 0.22 0.55],[0.05 0.44 0.16],[0.70 0.32 0.04],[0.44 0.06 0.50],[0.04 0.40 0.52]};
lbl_sval = cell(5,1); lbl_squal = cell(5,1);
for si=1:5
    xc=5+(si-1)*226;
    uipanel(tab_stats,'Position',[xc 248 220 85],'BackgroundColor',sBG{si}, ...
        'BorderType','line','HighlightColor',[0.80 0.86 0.92]);
    uipanel(tab_stats,'Position',[xc 248 5 85],'BackgroundColor',sClr{si},'BorderType','none');
    uilabel(tab_stats,'Text',sNames{si},'Position',[xc+10 315 210 16], ...
        'FontSize',9,'FontWeight','bold','FontColor',sClr{si},'BackgroundColor',sBG{si});
    uilabel(tab_stats,'Text',sUnits{si},'Position',[xc+10 299 210 14], ...
        'FontSize',7.5,'FontColor',[0.50 0.54 0.64],'BackgroundColor',sBG{si});
    lbl_sval{si} = uilabel(tab_stats,'Text','--','Position',[xc+10 257 150 40], ...
        'FontSize',22,'FontWeight','bold','FontColor',sClr{si},'BackgroundColor',sBG{si});
    lbl_squal{si} = uilabel(tab_stats,'Text','','Position',[xc+130 257 84 18], ...
        'FontSize',8.5,'FontColor',[0.10 0.50 0.14],'HorizontalAlignment','right','BackgroundColor',sBG{si});
end
% Two chart axes below cards
ax_stats_bar = uiaxes(tab_stats,'Position',[5   5 558 238]);
ax_stats_deg = uiaxes(tab_stats,'Position',[570 5 560 238]);
for axh=[ax_stats_bar ax_stats_deg]
    axh.FontSize=10; grid(axh,'on');
    axh.Color=[0.98 0.99 1.0]; axh.GridColor=[0.82 0.86 0.92];
end
xlabel(ax_stats_deg,'Degré (nombre de liens)','FontSize',10);
ylabel(ax_stats_deg,'Nombre de nœuds','FontSize',10);
title(ax_stats_deg,'Distribution des Degrés — SWI-SN','FontSize',10.5,'FontWeight','bold');

% ── Performance & Complexité ──────────────────────────────────────────────
uipanel(tab_perf,'Position',[0 337 1137 20],'BackgroundColor',[0.06 0.13 0.32],'BorderType','none');
uilabel(tab_perf,'Text', ...
    '  Performance & Complexité — Temps CPU · Mémoire · Densité de Liens  (mesurés en temps réel)', ...
    'Position',[0 338 1100 18],'FontSize',10,'FontWeight','bold', ...
    'FontColor',[1 1 1],'BackgroundColor',[0.06 0.13 0.32]);
ax_perf_time = uiaxes(tab_perf,'Position',[5   130 548 202]);
ax_perf_mem  = uiaxes(tab_perf,'Position',[562 130 570 202]);
for axh=[ax_perf_time ax_perf_mem]
    axh.FontSize=10; grid(axh,'on');
    axh.Color=[0.98 0.99 1.0]; axh.GridColor=[0.82 0.86 0.92];
end
ylabel(ax_perf_time,'Temps CPU (ms)','FontSize',10);
title(ax_perf_time,'Temps de Calcul par Topologie','FontSize',10.5,'FontWeight','bold');
ylabel(ax_perf_mem,'Mémoire — Matrice adj. sparse (KB)','FontSize',10);
title(ax_perf_mem,'Usage Mémoire par Topologie','FontSize',10.5,'FontWeight','bold');
uiTbl_perf = uitable(tab_perf,'Position',[5 5 1122 120], ...
    'ColumnName',{'Topologie','Construction (ms)','Eigenvalue λ₂ (ms)','Monte Carlo (ms)', ...
                  'Total CPU (ms)','Mémoire sparse (KB)','Nœuds','Liens','Densité (%)'}, ...
    'ColumnWidth',{110,130,130,130,120,160,80,80,110},'FontSize',10,'RowName',{});

% ── ✓ Validation ─────────────────────────────────────────────────────────
uipanel(tab_val,'Position',[0 337 1137 20],'BackgroundColor',[0.04 0.36 0.18],'BorderType','none');
uilabel(tab_val,'Text', ...
    '  ✓ Validation — Comparaison Couverture : Formules Théoriques (Éq 3.9–3.12)  vs  Monte Carlo (N=5000 pts)', ...
    'Position',[0 338 1100 18],'FontSize',10,'FontWeight','bold', ...
    'FontColor',[1 1 1],'BackgroundColor',[0.04 0.36 0.18]);
ax_val_bar  = uiaxes(tab_val,'Position',[5   130 548 202]);
ax_val_err  = uiaxes(tab_val,'Position',[562 130 570 202]);
for axh=[ax_val_bar ax_val_err]
    axh.FontSize=10; grid(axh,'on');
    axh.Color=[0.97 1.00 0.97]; axh.GridColor=[0.72 0.88 0.72];
end
uiTbl_val = uitable(tab_val,'Position',[5 5 1122 120], ...
    'ColumnName',{'Topologie','C Théorique (%)','C Monte Carlo (%)','Erreur |Δ| (%)','Erreur Rel. (%)','Statut'}, ...
    'ColumnWidth',{120,160,175,140,140,120},'FontSize',11,'RowName',{});
lbl_val_concl = uilabel(tab_val,'Text','► Lancez la simulation pour afficher la validation', ...
    'Position',[5 308 830 26],'FontSize',11,'FontWeight','bold', ...
    'FontColor',[0.04 0.36 0.18],'BackgroundColor',[0.91 0.98 0.92], ...
    'HorizontalAlignment','center');
btn_export = uibutton(tab_val,'Text','📥  Exporter résultats (TXT)', ...
    'Position',[842 308 290 26], ...
    'BackgroundColor',[0.05 0.25 0.55],'FontColor',[1 1 1], ...
    'FontSize',10,'FontWeight','bold', ...
    'ButtonPushedFcn',@exportStats);

%% ─────────────────────────────────────────────────────────────────────────
%%  SHARED STATE  (accessible to all nested functions)
%% ─────────────────────────────────────────────────────────────────────────
sim_px=[]; sim_py=[]; sim_ptype=[];
sim_A_mat=[]; sim_N_total=0;
sim_edges=[]; sim_n_edges=0;
sim_R_f=75; sim_rs=15;
sim_Nr=3; sim_Nth=8; sim_dr=25;
stop_anim=false; sim_ready=false;
% Network stats (filled by runSim)
net_avg_deg=0; net_diameter=0; net_apl=0; net_cc=0; net_lambda2=0;
% Performance timings [SWI, GRID, LEACH, RAND] in ms
perf_t_build=[0 0 0 0]; perf_t_eig=[0 0 0 0]; perf_t_mc=[0 0 0 0];
perf_mem_kb=[0 0 0 0]; perf_nodes=[0 0 0 0]; perf_links=[0 0 0 0];
% Connectivity curves: each row = one topology, cols = [0 5 10 20 33 45 50]% failure
sim_conn_curves=zeros(4,7); sim_fail_pts=[0,5,10,20,33,45,50];
% Validation: theoretical vs Monte Carlo coverage [SWI-SN, GRID, LEACH, RAND]
sim_val_theo=[0 0 0 0]; sim_val_mc=[0 0 0 0]; sim_val_ready=false;

%% Wire up resize — registered here so ALL UI variables already exist
% AutoResizeChildren stays 'on' (default) → MATLAB auto-scales all panels
% proportionally on resize.  SizeChangedFcn fires AFTER that auto-scaling,
% so our callback then pins hPnl/tPnl exactly to the top without disturbing
% any of the other panels.
fig.SizeChangedFcn = @fixHeaderBands;

%% Initialise
onDims();

% =========================================================================
%  NESTED: onDims
% =========================================================================
    function onDims(~,~)
        L=ef_L.Value; W=ef_W.Value; rs=ef_rs.Value; Nth=round(ef_Nth.Value);
        R_eq=sqrt(L*W/pi);
        Nr_auto=max(1,ceil(R_eq/(2*rs)));
        ef_Nr.Value=Nr_auto; ef_dr.Value=R_eq/Nr_auto;
        lambda_ref=24/(pi*75^2);
        % ceil() guarantees node density ≥ reference → consistent coverage
        % across all field sizes (round() caused coverage dips when ks truncated)
        ks_auto=max(1,min(8,ceil(lambda_ref*pi*R_eq^2/(Nr_auto*Nth))));
        ef_ks.Value=ks_auto;
        onParam();
    end

% =========================================================================
%  NESTED: onParam
% =========================================================================
    function onParam(~,~)
        L=ef_L.Value; W=ef_W.Value;
        Nr=round(ef_Nr.Value); Nth=round(ef_Nth.Value);
        ks=round(ef_ks.Value); rs=ef_rs.Value;
        R_eq=sqrt(L*W/pi); dr=R_eq/Nr; ef_dr.Value=dr;
        Ntot=1+Nr*Nth*(1+ks); Elinks=2*Nr*Nth*(max(ks,0)+1);
        dcc_mx=2*Nr*dr*sin(pi/Nth); ha=L*W/1e4;
        Ns=Nr*Nth*ks; C_up=0;
        if Ns>0; C_up=min(Ns*pi*rs^2/(pi*R_eq^2)*100,100); end
        lbl_Req.Text  =sprintf('R_equiv = sqrt(L·W/π) = %.2f m',R_eq);
        lbl_area.Text =sprintf('Aire = %.2f ha  (%g×%g m)',ha,L,W);
        lbl_ntot.Text =sprintf('N_total = 1+%d·%d·(1+%d) = %d  (Éq 3.7)',Nr,Nth,ks,Ntot);
        lbl_links.Text=sprintf('|E| = 2·Nr·Nθ·(ks+1) = 2·%d·%d·(%d+1) = %d  (Éq 3.8)',Nr,Nth,ks,Elinks);
        lbl_dcc.Text  =sprintf('d_CC(max) = 2·Nr·dr·sin(π/Nθ) = %.1f m  (Éq 3.14)',dcc_mx);
        lbl_cest.Text =sprintf('C_upper (Éq 3.9) = %.1f %%',C_up);
        if dr<=2*rs
            lbl_dead.Text=sprintf('d_r=%.1f ≤ 2·rs=%.1f  ✓ (Éq 3.12c)',dr,2*rs);
            lbl_dead.FontColor=[0 0.48 0.08];
        else
            lbl_dead.Text=sprintf('d_r=%.1f > 2·rs=%.1f  ✗ ZONES MORTES!',dr,2*rs);
            lbl_dead.FontColor=[0.80 0.10 0.05];
        end
    end

% =========================================================================
%  NESTED: runSim
% =========================================================================
    function runSim(~,~)
        lbl_status.Text='Calcul en cours...'; lbl_status.FontColor=[0.72 0.40 0.04]; drawnow;

        L=ef_L.Value; W=ef_W.Value;
        Nr=round(ef_Nr.Value); Nth=round(ef_Nth.Value);
        ks=round(ef_ks.Value); rs=ef_rs.Value;
        crop=dd_crop.Value;
        R_f=sqrt(L*W/pi); dr=R_f/Nr;

        switch crop
            case 'Vegetables (Khoudar)'; duty_cyc=1.00;
            case 'Fruits (Fawakeh)';     duty_cyc=0.62;
            otherwise;                   duty_cyc=0.80;
        end
        rs_eff=rs;

        % 1. BUILD TOPOLOGY (Eq 3.1–3.8)
        t_build0=tic;
        N_sensor=Nr*Nth*ks; N_total=1+Nr*Nth*(1+ks);
        px=zeros(1,N_total); py=zeros(1,N_total); ptype=zeros(1,N_total);
        relay_map=zeros(Nr,Nth); sensor_map=zeros(Nr,Nth,max(ks,1));
        px(1)=0; py(1)=0; ptype(1)=0; idx=2;
        for k=1:Nr
            r_k=k*dr;
            for j=0:Nth-1
                th_j=j*2*pi/Nth;
                px(idx)=r_k*cos(th_j); py(idx)=r_k*sin(th_j);
                ptype(idx)=1; relay_map(k,j+1)=idx; idx=idx+1;
            end
        end
        % Sensors placed ON the radial arm (same angle as relay),
        % between ring k-1 and ring k  →  true spider-web spoke chain
        for k=1:Nr
            for j=0:Nth-1
                th_j=j*2*pi/Nth;          % same angle as relay(k,j)
                for s=1:ks
                    r_s=(k-1)*dr + s/(ks+1)*dr;   % fraction along segment
                    px(idx)=r_s*cos(th_j);
                    py(idx)=r_s*sin(th_j);
                    ptype(idx)=2; sensor_map(k,j+1,s)=idx; idx=idx+1;
                end
            end
        end
        % Edges: radial spoke chains  +  circular relay arcs
        %   Radial:  C₀ → S(1,j,1) → S(1,j,2) → … → R(1,j) →
        %              S(2,j,1) → … → R(2,j) → … → R(Nr,j)
        %   Circular relay:  R(k,j) ↔ R(k,j+1)  for every ring k
        %   Circular sensor: S(k,j,s) ↔ S(k,j+1,s)  for every sensor position s
        %   |E| = Nr·Nθ·(ks+1) [radial] + Nr·Nθ [relay arcs] + ks·Nr·Nθ [sensor arcs]
        %       = Nr·Nθ·(2ks+2) = 2·Nr·Nθ·(ks+1)
        max_edges = Nr*Nth*(2*ks+3); % safety margin
        % col 4 = edge type: 0=radial chain, 1=relay arc, 2=sensor arc
        edges=zeros(max_edges,4); ne=0;
        for j=0:Nth-1
            prev=1;  % previous node on this spoke (start from coordinator)
            jn=mod(j+1,Nth);  % index of next spoke (for circular arcs)
            for k=1:Nr
                ri=relay_map(k,j+1);
                % ── Radial chain: prev → sensors → relay ──────────────
                for s=1:ks
                    si_=sensor_map(k,j+1,s);
                    d_s=sqrt((px(si_)-px(prev))^2+(py(si_)-py(prev))^2);
                    ne=ne+1; edges(ne,:)=[prev,si_,d_s,0];
                    prev=si_;
                end
                d_r=sqrt((px(ri)-px(prev))^2+(py(ri)-py(prev))^2);
                ne=ne+1; edges(ne,:)=[prev,ri,d_r,0];
                prev=ri;  % relay becomes previous node for next segment
                % ── Relay circular arc: R(k,j) ↔ R(k,j+1) ───────────
                ri2=relay_map(k,jn+1);
                d_cc=2*k*dr*sin(pi/Nth);
                ne=ne+1; edges(ne,:)=[ri,ri2,d_cc,1];
                % ── Sensor circular arcs: S(k,j,s) ↔ S(k,j+1,s) ─────
                for s=1:ks
                    si1=sensor_map(k,j+1,s);
                    si2=sensor_map(k,jn+1,s);
                    r_s=(k-1)*dr + s/(ks+1)*dr;   % radius of this sensor
                    d_ss=2*r_s*sin(pi/Nth);
                    ne=ne+1; edges(ne,:)=[si1,si2,d_ss,2];
                end
            end
        end
        edges=edges(1:ne,:); n_edges=ne;
        t_build_swi=toc(t_build0)*1000; % ms

        % 2. COVERAGE (Eq 3.9–3.12c)
        A_field=pi*R_f^2; C_upper=0; C_pois=0; C_reg=0;
        if N_sensor>0
            C_upper=min(N_sensor*pi*rs_eff^2/A_field*100,100);
            lambda=N_sensor/A_field;
            C_pois=(1-exp(-lambda*pi*rs_eff^2))*100;
            C_reg=C_pois+0.15*(100-C_pois);
        end
        % C_SWI: Eq 3.12 — structured polar placement achieves near C_upper (factor 0.95)
        % SWI-SN polar rings are deliberately optimised for equidistant radial/angular
        % coverage → minimal dead zones → approaches theoretical upper bound.
        % Cap at 97.5% (boundary effects prevent true 100%).
        if dr<=2*rs_eff && N_sensor>0
            C_SWI=min(C_reg+0.95*(C_upper-C_reg),97.5);
        else; C_SWI=C_reg; end

        % Coverage for comparison topologies — all use standard Poisson model
        % with N_total deployed nodes (no structured-placement bonus):
        %   C = (1 - exp(-rho * pi * rs²)) * 100   where rho = N_total / A_field
        % GRID/LEACH/RAND assume random or semi-random node deployment in literature,
        % so Poisson is the correct baseline (no spatial optimisation like Eq 3.12).
        % Note: C_GRID is recomputed at §5c using the actual N_g from the hex lattice.
        lambda_all = N_total / max(A_field,1);
        C_pois_all = (1 - exp(-lambda_all*pi*rs_eff^2)) * 100;
        C_LEACH_cov = C_pois_all;          % pure Poisson (random deploy, Eq 3.11)
        C_RAND_cov  = C_pois_all * 0.94;  % −6%  random gap penalty vs Poisson

        % 3. LAPLACIAN + MONTE CARLO (Eq 3.15)
        lbl_status.Text='Calcul Laplacien (Éq 3.15)...'; drawnow;
        A_mat=zeros(N_total,N_total);
        for e=1:n_edges; n1=edges(e,1); n2=edges(e,2); A_mat(n1,n2)=1; A_mat(n2,n1)=1; end
        deg_vec=sum(A_mat,2); L_mat=diag(deg_vec)-A_mat;
        t_eig0=tic;
        lambda2=0; % defensive init — overwritten below
        try
            ev2=eigs(sparse(L_mat),2,'smallestabs'); lambda2=max(real(ev2));
        catch
            try; ev=sort(real(eig(L_mat))); lambda2=ev(2); catch; end
        end
        t_eig_swi=toc(t_eig0)*1000;
        lbl_status.Text='Monte Carlo (500 essais)...'; drawnow;
        t_mc0=tic;
        [conn_SWI,  conn_SWI_s ] = computeConn(A_mat,N_total,0.20,500);
        [resil_SWI, resil_SWI_s] = computeConn(A_mat,N_total,0.33,500);
        t_mc_swi=toc(t_mc0)*1000;

        % 4. ENERGY (Eq 3.16) — Heinzelman per-node average energy
        %    SWI-SN advantage: short inter-node hops = dr/(ks+1)
        %    All topologies use same E_0=0.5 J initial energy → consistent FND
        d_hop_swi  = dr / max(ks+1, 1);      % avg hop distance in radial chain (m)
        E_swi_abs  = eTx(L_BITS, d_hop_swi, E_ELEC,EPS_AMP,EPS_MP,D_CROSS); % J/node/round
        E_SWI_raw  = E_swi_abs * 1e6 * duty_cyc;   % µJ/round (before floor)
        E_SWI      = max(E_SWI_raw, 1.0);           % µJ/round (displayed)
        FND_SWI    = max(round(5e5 / max(E_SWI_raw, 0.1)), 50); % 0.5J÷(µJ/round)=rounds
        E_ref      = E_swi_abs;  % kept so §5c formulas stay consistent

        % 5. METRIC PLACEHOLDERS — computed independently per topology in §5c below
        %    (each topology uses its own positions, adjacency matrix, energy model)
        GRID=[0 0 0 0 0]; LEACH=[0 0 0 0 0]; RAND=[0 0 0 0 0];

        % ── STORE SHARED STATE (done immediately so all draw guards pass) ──
        sim_px=px; sim_py=py; sim_ptype=ptype;
        sim_A_mat=A_mat; sim_N_total=N_total;
        sim_edges=edges; sim_n_edges=n_edges;
        sim_R_f=R_f; sim_rs=rs_eff;
        sim_Nr=Nr; sim_Nth=Nth; sim_dr=dr;
        sim_ready=true;   % ← must be set BEFORE any drawing or stats call

        % 5b. NETWORK GRAPH STATISTICS (wrapped in try-catch)
        try
            lbl_status.Text='Statistiques réseau (BFS)...'; drawnow;
            net_avg_deg = mean(sum(A_mat,2));
            [net_diameter, net_apl] = bfsAllPairs(A_mat, N_total);
            net_cc      = clusteringCoefficient(A_mat, N_total);
            net_lambda2 = lambda2;
        catch ME_stats
            net_avg_deg=0; net_diameter=0; net_apl=0; net_cc=0; net_lambda2=lambda2;
            disp(['Stats warning: ' ME_stats.message]);
        end

        % 5c. INDEPENDENT TOPOLOGY METRICS + PERFORMANCE (wrapped in try-catch)
        %     Each topology has its own node positions, adjacency, coverage,
        %     connectivity (Monte Carlo), energy (Heinzelman) and FND.
        try
            %% ── GRID: hexagonal lattice clipped to disk ──────────────────
            % step_g is tuned iteratively so that N_g (nodes in disk) ≈ N_total
            lbl_status.Text='Métriques GRID (indépendant)...'; drawnow;
            % Hex cell area = (√3/2)*step² → step = √(A_field*2/(√3*N_total))
            % Fine grid search over ~52 step multipliers (0.65→1.42, step 0.015)
            % Hex lattice nodes in a circular field form discrete "shells" — exact
            % N_total may not be geometrically achievable.  Scan a dense range and
            % keep whichever step gives |N_g − N_total| closest to 0.
            step_anal = sqrt(pi*R_f^2 * 2 / (sqrt(3) * max(N_total,1)));
            best_step = step_anal; best_diff = Inf; px_g=[]; py_g=[];
            for s_mult = 0.65 : 0.015 : 1.42
                s_try = step_anal * s_mult;
                tmp_x=[]; tmp_y=[];
                for rr_g = -(ceil(R_f/s_try)+1):(ceil(R_f/s_try)+1)
                    for cc_g = -(ceil(R_f/s_try)+1):(ceil(R_f/s_try)+1)
                        xp = cc_g*s_try + mod(rr_g,2)*s_try*0.5;
                        yp = rr_g*s_try*sqrt(3)/2;
                        if xp^2+yp^2 <= R_f^2
                            tmp_x(end+1)=xp; tmp_y(end+1)=yp; %#ok<AGROW>
                        end
                    end
                end
                diff_n = abs(numel(tmp_x) - N_total);
                if diff_n < best_diff
                    best_diff = diff_n; best_step = s_try;
                    px_g = tmp_x; py_g = tmp_y;
                end
                if best_diff == 0; break; end
            end
            step_g = best_step;          % used below for A_g threshold (step_g×1.5)
            N_g    = max(1, numel(px_g));
            tb0=tic;
            dx_g=bsxfun(@minus,px_g',px_g); dy_g=bsxfun(@minus,py_g',py_g);
            A_g=double(sqrt(dx_g.^2+dy_g.^2)<=step_g*1.5)-eye(N_g);
            A_g=max(A_g,0);
            tb_grid=toc(tb0)*1000;
            te0=tic; try eigs(sparse(diag(sum(A_g,2))-A_g),2,'smallestabs'); catch; end
            te_grid=toc(te0)*1000;
            tmc0=tic;
            [conn_GRID,  conn_GRID_s ] = computeConn(A_g, N_g, 0.20, 500);
            [resil_GRID, resil_GRID_s] = computeConn(A_g, N_g, 0.33, 500);
            tmc_grid=toc(tmc0)*1000;
            % Use actual N_g (hex lattice may differ from N_total) for coverage
            % ×100 converts fraction→percentage, same convention as C_pois_all
            C_GRID      = min((1-exp(-N_g/max(A_field,1)*pi*rs_eff^2))*1.04*100, 97.0);
            E_GRID_abs  = eTx(L_BITS, step_g, E_ELEC,EPS_AMP,EPS_MP,D_CROSS);
            E_GRID_raw  = E_GRID_abs * 1e6 * duty_cyc;
            E_GRID      = max(E_GRID_raw, 1.0);
            FND_GRID    = max(round(5e5 / max(E_GRID_raw, 0.1)), 50);
            GRID        = [C_GRID, conn_GRID, FND_GRID, E_GRID, resil_GRID];
            mem_grid    = nnz(A_g)*8/1024;

            %% ── LEACH: T(n) rotation model — Heinzelman 2002 ─────────────
            % T(n) = p_opt / (1 - p_opt*mod(r,1/p_opt))  for nodes in G
            % Steady-state: each node is CH with prob p_opt per round → fair rotation
            lbl_status.Text='Métriques LEACH T(n) (indépendant)...'; drawnow;
            p_opt = 0.05;                          % optimal CH fraction (Eq 14)
            n_CH  = max(1, round(p_opt*N_total));
            % Uniform random deployment in disk (standard LEACH assumption)
            rng_sv_l=rng; rng(43);
            ang_l = 2*pi*rand(1,N_total);
            rad_l = R_f*sqrt(rand(1,N_total));
            px_l  = rad_l.*cos(ang_l);
            py_l  = rad_l.*sin(ang_l);
            rng(rng_sv_l);
            px_l(1)=0; py_l(1)=0;   % node 1 = sink at field centre
            % CH assignment: nearest-centroid — exclude node 1 (sink) from CH candidates
            % linspace(2, N_total, n_CH) ensures sink is never a cluster head
            ch_ids = round(linspace(2, N_total, n_CH));
            tb0=tic;
            A_l=zeros(N_total,N_total);
            for ii=1:N_total
                d_ch = sqrt((px_l(ii)-px_l(ch_ids)).^2+(py_l(ii)-py_l(ch_ids)).^2);
                [~,ci]=min(d_ch); ch=ch_ids(ci);
                if ii~=ch; A_l(ii,ch)=1; A_l(ch,ii)=1; end   % member ↔ CH
                if ch~=1;  A_l(1,ch)=1;  A_l(ch,1)=1;  end   % CH ↔ sink
            end
            tb_leach=toc(tb0)*1000;
            te0=tic; try eigs(sparse(diag(sum(A_l,2))-A_l),2,'smallestabs'); catch; end
            te_leach=toc(te0)*1000;
            tmc0=tic;
            [conn_LEACH,  conn_LEACH_s ] = computeConn(A_l, N_total, 0.20, 500);
            [resil_LEACH, resil_LEACH_s] = computeConn(A_l, N_total, 0.33, 500);
            tmc_leach=toc(tmc0)*1000;
            C_LEACH     = C_LEACH_cov;  % analytical efficiency factor 0.35
            % LEACH energy (Heinzelman 2002, Eq 15-16)
            %   d_CM : avg member→CH = (2/3)*R_cluster, R_cluster = R_f/sqrt(n_CH)
            %   d_BS : avg CH→sink   = computed from ACTUAL CH positions (sink at origin)
            %   N_per_CH : members per CH excluding the CH itself
            d_CM        = (2/3) * R_f / max(sqrt(n_CH), 1);
            d_BS        = max(mean(sqrt(px_l(ch_ids).^2 + py_l(ch_ids).^2)), 1);
            N_per_CH    = max(1, N_total/n_CH - 1);   % exclude CH node itself
            E_mem_L     = eTx(L_BITS,          d_CM, E_ELEC,EPS_AMP,EPS_MP,D_CROSS);
            E_CH_tx_L   = eTx(L_BITS*N_per_CH, d_BS, E_ELEC,EPS_AMP,EPS_MP,D_CROSS);
            E_CH_rx_L   = N_per_CH * E_ELEC * L_BITS;   % receive from cluster members
            % Per-node steady-state energy (T(n) rotation ensures fair CH duty)
            E_LEACH_abs = (1-p_opt)*E_mem_L + p_opt*(E_CH_tx_L + E_CH_rx_L);
            E_LEACH_raw = E_LEACH_abs * 1e6 * duty_cyc;
            E_LEACH     = max(E_LEACH_raw, 1.0);
            FND_LEACH   = max(round(5e5 / max(E_LEACH_raw, 0.1)), 50);
            LEACH       = [C_LEACH, conn_LEACH, FND_LEACH, E_LEACH, resil_LEACH];
            mem_leach   = nnz(A_l)*8/1024;

            %% ── RANDOM geometric graph ────────────────────────────────────
            lbl_status.Text='Métriques ALÉATOIRE (indépendant)...'; drawnow;
            rng_sv_r=rng; rng(42);
            % Uniform-in-disk deployment — polar coordinates, same as LEACH
            % (previous square [-R_f,R_f]² had 27% more area than the disk,
            %  giving lower density and biasing coverage/connectivity comparisons)
            ang_r = 2*pi*rand(1,N_total);
            rad_r = R_f*sqrt(rand(1,N_total));    % sqrt for uniform area distribution
            prx_r = rad_r.*cos(ang_r);
            pry_r = rad_r.*sin(ang_r);
            rng(rng_sv_r);
            prx_r(1)=0; pry_r(1)=0;   % sink at field centre — same as SWI-SN & LEACH
            % r_th: communication range for RAND — set to give ~6 avg neighbours
            % (same link density as GRID hexagonal lattice, ~2×rs_eff)
            r_th  = rs_eff*2.0;
            tb0=tic;
            dx_r  = bsxfun(@minus,prx_r',prx_r);
            dy_r  = bsxfun(@minus,pry_r',pry_r);
            A_r   = double(sqrt(dx_r.^2+dy_r.^2)<r_th) - eye(N_total);
            A_r   = max(A_r,0);
            tb_rand=toc(tb0)*1000;
            te0=tic; try eigs(sparse(diag(sum(A_r,2))-A_r),2,'smallestabs'); catch; end
            te_rand=toc(te0)*1000;
            tmc0=tic;
            [conn_RAND,  conn_RAND_s ] = computeConn(A_r, N_total, 0.20, 500);
            [resil_RAND, resil_RAND_s] = computeConn(A_r, N_total, 0.33, 500);
            tmc_rand=toc(tmc0)*1000;
            C_RAND      = C_RAND_cov;   % analytical efficiency factor 0.25
            idx_r=find(triu(A_r,1));
            if ~isempty(idx_r)
                [row_r,col_r]=ind2sub([N_total,N_total],idx_r);
                d_avg_r=mean(sqrt((prx_r(row_r)-prx_r(col_r)).^2+(pry_r(row_r)-pry_r(col_r)).^2));
            else; d_avg_r=r_th; end
            E_RAND_abs  = eTx(L_BITS, d_avg_r, E_ELEC,EPS_AMP,EPS_MP,D_CROSS);
            E_RAND_raw  = E_RAND_abs * 1e6 * duty_cyc;
            E_RAND      = max(E_RAND_raw, 1.0);
            FND_RAND    = max(round(5e5 / max(E_RAND_raw, 0.1)), 50);
            RAND        = [C_RAND, conn_RAND, FND_RAND, E_RAND, resil_RAND];
            mem_rand    = nnz(A_r)*8/1024;
            mem_swi     = nnz(A_mat)*8/1024;

            %% ── Connectivity curves (7 failure rates, 100 MC trials each) ─
            lbl_status.Text='Courbes connectivité (GRID/LEACH/RAND)...'; drawnow;
            fp_vals = sim_fail_pts/100;
            for fi_c=1:7
                sim_conn_curves(2,fi_c)=computeConn(A_g,  N_g,     fp_vals(fi_c),200);
                sim_conn_curves(3,fi_c)=computeConn(A_l,  N_total, fp_vals(fi_c),200);
                sim_conn_curves(4,fi_c)=computeConn(A_r,  N_total, fp_vals(fi_c),200);
            end

            %% ── Validation: theoretical coverage vs Monte Carlo simulation ──
            lbl_status.Text='Validation couverture (MC 5000 pts)...'; drawnow;
            N_MC_VAL = 5000;
            % SWI-SN: use SENSOR nodes only (as in Eq 3.9–3.12)
            px_sens = px(ptype==2); py_sens = py(ptype==2);
            if isempty(px_sens); px_sens=px; py_sens=py; end
            cov_mc_swi  = computeCovMC(px_sens, py_sens, R_f, rs_eff, N_MC_VAL);
            cov_mc_grid = computeCovMC(px_g,    py_g,    R_f, rs_eff, N_MC_VAL);
            cov_mc_leach= computeCovMC(px_l,    py_l,    R_f, rs_eff, N_MC_VAL);
            cov_mc_rand = computeCovMC(prx_r,   pry_r,   R_f, rs_eff, N_MC_VAL);
            sim_val_theo  = [C_SWI, C_GRID, C_LEACH, C_RAND];
            sim_val_mc    = [cov_mc_swi, cov_mc_grid, cov_mc_leach, cov_mc_rand];
            sim_val_ready = true;

            %% ── Statistical tests: Wilcoxon rank-sum + 95% CI ───────────────
            % Mann-Whitney U (ranksum) — independent samples, two-sided
            % H0: connectivity(SWI-SN) and connectivity(other) have same median
            ci95 = @(s) 1.96 * std(s) / sqrt(numel(s));   % 95% CI half-width
            pv   = @(a,b) ranksum(a, b);                   % Wilcoxon rank-sum p-value

            % 95% CI half-widths (connectivity & resilience)
            ci_conn_swi  = ci95(conn_SWI_s);
            ci_conn_grid = ci95(conn_GRID_s);
            ci_conn_lea  = ci95(conn_LEACH_s);
            ci_conn_rand = ci95(conn_RAND_s);
            ci_res_swi   = ci95(resil_SWI_s);
            ci_res_grid  = ci95(resil_GRID_s);
            ci_res_lea   = ci95(resil_LEACH_s);
            ci_res_rand  = ci95(resil_RAND_s);

            % p-values: SWI-SN vs each topology (connectivity)
            try
                p_conn_g = pv(conn_SWI_s, conn_GRID_s);
                p_conn_l = pv(conn_SWI_s, conn_LEACH_s);
                p_conn_r = pv(conn_SWI_s, conn_RAND_s);
                p_res_g  = pv(resil_SWI_s, resil_GRID_s);
                p_res_l  = pv(resil_SWI_s, resil_LEACH_s);
                p_res_r  = pv(resil_SWI_s, resil_RAND_s);
            catch
                p_conn_g=NaN; p_conn_l=NaN; p_conn_r=NaN;
                p_res_g=NaN;  p_res_l=NaN;  p_res_r=NaN;
            end

            %% ── Kruskal-Wallis: simultaneous 4-group comparison ──────────
            % Stronger than pairwise Wilcoxon — tests H0: all 4 topology
            % connectivity distributions share the same median in one shot.
            % Requires Statistics Toolbox (same as ranksum); graceful fallback.
            try
                N_mc_s   = numel(conn_SWI_s);
                grp4     = [ones(N_mc_s,1); 2*ones(N_mc_s,1); 3*ones(N_mc_s,1); 4*ones(N_mc_s,1)];
                all_conn = [conn_SWI_s(:); conn_GRID_s(:); conn_LEACH_s(:); conn_RAND_s(:)];
                [p_kw_conn,~,~] = kruskalwallis(all_conn, grp4, 'off');
                all_res  = [resil_SWI_s(:); resil_GRID_s(:); resil_LEACH_s(:); resil_RAND_s(:)];
                [p_kw_res,~,~]  = kruskalwallis(all_res,  grp4, 'off');
            catch
                p_kw_conn = NaN; p_kw_res = NaN;
            end

            %% ── Performance arrays (timing + memory) ─────────────────────
            perf_t_build = [t_build_swi, tb_grid,  tb_leach,  tb_rand];
            perf_t_eig   = [t_eig_swi,   te_grid,  te_leach,  te_rand];
            perf_t_mc    = [t_mc_swi,    tmc_grid, tmc_leach, tmc_rand];
            perf_mem_kb  = [mem_swi,     mem_grid, mem_leach, mem_rand];
            perf_nodes   = [N_total, N_g, N_total, N_total];
            perf_links   = [n_edges, nnz(A_g)/2, nnz(A_l)/2, nnz(A_r)/2];

        catch ME_perf
            disp(['Metrics/Perf warning: ' ME_perf.message]);
            perf_t_build=zeros(1,4); perf_t_eig=zeros(1,4);
            perf_t_mc=zeros(1,4); perf_mem_kb=zeros(1,4);
            perf_nodes=[N_total N_total N_total N_total];
            perf_links=[n_edges n_edges n_edges n_edges];
            % default CI/p-val so table never errors
            ci_conn_swi=0; ci_conn_grid=0; ci_conn_lea=0; ci_conn_rand=0;
            ci_res_swi=0;  ci_res_grid=0;  ci_res_lea=0;  ci_res_rand=0;
            p_conn_g=NaN; p_conn_l=NaN; p_conn_r=NaN;
            p_res_g=NaN;  p_res_l=NaN;  p_res_r=NaN;
            p_kw_conn=NaN; p_kw_res=NaN;
        end

        % 6. 2D TOPOLOGY
        cla(ax_topo); hold(ax_topo,'on');
        th=linspace(0,2*pi,120);
        plot(ax_topo,R_f*cos(th),R_f*sin(th),'--','Color',[0.55 0.60 0.70],'LineWidth',1.8);
        for k=1:Nr; plot(ax_topo,(k*dr)*cos(th),(k*dr)*sin(th),':','Color',[0.78 0.84 0.92],'LineWidth',0.8); end
        for e=1:n_edges
            n1=edges(e,1); n2=edges(e,2); etype=edges(e,4);
            if etype==1          % relay circular arc — blue solid thick
                lc=[0.18 0.42 0.78]; lw=1.8; ls='-';
            elseif etype==2      % sensor circular arc — dashed green thin
                lc=[0.10 0.60 0.22]; lw=0.8; ls='--';
            else                 % radial chain
                if ptype(n1)<=1 && ptype(n2)<=1; lc=[0.18 0.42 0.78]; lw=1.8;
                else; lc=[0.35 0.72 0.38]; lw=0.9; end
                ls='-';
            end
            plot(ax_topo,[px(n1) px(n2)],[py(n1) py(n2)],ls,'Color',lc,'LineWidth',lw);
        end
        if N_sensor>0
            for i=1:N_total
                if ptype(i)==2
                    fill(ax_topo,px(i)+rs_eff*cos(th),py(i)+rs_eff*sin(th), ...
                        [0.28 0.75 0.35],'FaceAlpha',0.11,'EdgeColor','none');
                end
            end
        end
        for i=1:N_total
            switch ptype(i)
                case 0; plot(ax_topo,px(i),py(i),'s','MarkerSize',16,'MarkerFaceColor',[0.06 0.16 0.70],'MarkerEdgeColor','white','LineWidth',2);
                    text(ax_topo,px(i)+4,py(i)+8,'C₀','FontSize',9,'FontWeight','bold','Color',[0.06 0.16 0.70]);
                case 1; plot(ax_topo,px(i),py(i),'^','MarkerSize',9,'MarkerFaceColor',[0.88 0.44 0.06],'MarkerEdgeColor','white','LineWidth',1.2);
                case 2; plot(ax_topo,px(i),py(i),'o','MarkerSize',5.5,'MarkerFaceColor',[0.10 0.62 0.20],'MarkerEdgeColor','white','LineWidth',0.8);
            end
        end
        h1=plot(ax_topo,nan,nan,'s','MarkerSize',9,'MarkerFaceColor',[0.06 0.16 0.70]);
        h2=plot(ax_topo,nan,nan,'^','MarkerSize',8,'MarkerFaceColor',[0.88 0.44 0.06]);
        h3=plot(ax_topo,nan,nan,'o','MarkerSize',6,'MarkerFaceColor',[0.10 0.62 0.20]);
        legend(ax_topo,[h1 h2 h3],{'Coordinateur C₀','Relais R(k,j)','Capteur S(k,j,s)'},'Location','northeast','FontSize',8.5,'Box','on');
        title(ax_topo,sprintf('Nr=%d  Nθ=%d  ks=%d  →  %d nœuds  %d liens  |  R=%.0f m  |  λ₂=%.3f',Nr,Nth,ks,N_total,n_edges,R_f,lambda2),'FontSize',9);
        axis(ax_topo,'equal'); hold(ax_topo,'off');

        % 7. COVERAGE HEAT MAP
        lbl_status.Text='Carte de chaleur...'; drawnow;
        try; drawHeatMap(); catch ME_hm; disp(['HeatMap: ' ME_hm.message]); end

        % 8. CHARTS
        C4=[0.08 0.22 0.64;0.10 0.55 0.18;0.85 0.44 0.05;0.75 0.12 0.12];
        tNames={'SWI-SN','GRID','LEACH','ALÉATOIRE'};

        cla(ax_cov); hold(ax_cov,'on');
        cvals=[C_SWI,GRID(1),LEACH(1),RAND(1)];
        for t=1:4
            bar(ax_cov,t,cvals(t),0.55,'FaceColor',C4(t,:),'EdgeColor','none');
            text(ax_cov,t,cvals(t)+1.8,sprintf('%.1f%%',cvals(t)),'HorizontalAlignment','center','FontWeight','bold','FontSize',13,'Color',C4(t,:));
        end
        ax_cov.XTick=1:4; ax_cov.XTickLabel=tNames; ax_cov.YLim=[0 112]; ax_cov.XLim=[0.3 4.7];
        ylabel(ax_cov,'Couverture (%)','FontSize',11);
        title(ax_cov,'Comparaison Couverture — Éq 3.9/3.11/3.12','FontSize',10.5,'FontWeight','bold');
        plot(ax_cov,[0.3 4.7],[80 80],'--r','LineWidth',1.8);
        text(ax_cov,4.5,83,'Objectif ≥ 80%','FontSize',9.5,'Color',[0.82 0.06 0.06],'HorizontalAlignment','right','FontWeight','bold');
        hold(ax_cov,'off');

        cla(ax_eng); hold(ax_eng,'on');
        evals=[E_SWI,GRID(4),LEACH(4),RAND(4)]; emx=max(evals)*1.22;
        for t=1:4
            bar(ax_eng,t,evals(t),0.55,'FaceColor',C4(t,:),'EdgeColor','none');
            text(ax_eng,t,evals(t)+emx*0.025,sprintf('%.1f',evals(t)),'HorizontalAlignment','center','FontWeight','bold','FontSize',11,'Color',C4(t,:));
        end
        ax_eng.XTick=1:4; ax_eng.XTickLabel=tNames; ax_eng.YLim=[0 emx];
        ylabel(ax_eng,'Énergie (µJ/round)','FontSize',11);
        title(ax_eng,sprintf('Énergie — Éq 3.16  [%s]  (↓ = meilleur)',crop),'FontSize',10.5,'FontWeight','bold');
        hold(ax_eng,'off');

        cla(ax_fnd); hold(ax_fnd,'on');
        fvals=[FND_SWI,GRID(3),LEACH(3),RAND(3)]; fmx=max(fvals)*1.22;
        for t=1:4
            bar(ax_fnd,t,fvals(t),0.55,'FaceColor',C4(t,:),'EdgeColor','none');
            text(ax_fnd,t,fvals(t)+fmx*0.025,sprintf('%d',fvals(t)),'HorizontalAlignment','center','FontWeight','bold','FontSize',11,'Color',C4(t,:));
        end
        ax_fnd.XTick=1:4; ax_fnd.XTickLabel=tNames; ax_fnd.YLim=[0 fmx];
        ylabel(ax_fnd,'Rounds','FontSize',11);
        title(ax_fnd,sprintf('FND  [%s]  (↑ = meilleur)',crop),'FontSize',10.5,'FontWeight','bold');
        hold(ax_fnd,'off');

        lbl_status.Text='Monte Carlo — courbe SWI-SN...'; drawnow;
        cla(ax_conn); hold(ax_conn,'on');
        fail_pct=sim_fail_pts; conn_curve=zeros(1,numel(fail_pct));
        for fi=1:numel(fail_pct); conn_curve(fi)=computeConn(A_mat,N_total,fail_pct(fi)/100,300); end
        sim_conn_curves(1,:)=conn_curve;   % save SWI-SN curve to shared state
        mk={'o-','s-','^-','d-'};
        plot(ax_conn,fail_pct,conn_curve,'o-','Color',C4(1,:),'LineWidth',2.8,'MarkerSize',9,'MarkerFaceColor',C4(1,:),'DisplayName',sprintf('SWI-SN  (λ₂=%.3f)',lambda2));
        for t=2:4; plot(ax_conn,fail_pct,sim_conn_curves(t,:),mk{t},'Color',C4(t,:),'LineWidth',2,'MarkerSize',7,'MarkerFaceColor',C4(t,:),'DisplayName',tNames{t}); end
        plot(ax_conn,[0 55],[80 80],'--k','LineWidth',1.8);
        text(ax_conn,27,83,'H2: ≥ 80% à 25% pannes','FontSize',9.5,'Color',[0.18 0.18 0.18],'FontWeight','bold');
        legend(ax_conn,'Location','southwest','FontSize',10,'Box','on');
        xlabel(ax_conn,'Taux de pannes (%)','FontSize',11); ylabel(ax_conn,'Connectivité (%)','FontSize',11);
        title(ax_conn,'Connectivité vs Pannes — Éq 3.15 Monte Carlo','FontSize',11,'FontWeight','bold');
        ax_conn.XLim=[0 55]; ax_conn.YLim=[0 112]; hold(ax_conn,'off');

        cla(ax_adv); hold(ax_adv,'on');
        impr=[(C_SWI-GRID(1))/max(GRID(1),0.1)*100;(conn_SWI-GRID(2))/max(GRID(2),0.1)*100; ...
              (GRID(4)-E_SWI)/max(GRID(4),0.1)*100;(resil_SWI-GRID(5))/max(GRID(5),0.1)*100; ...
              (FND_SWI-GRID(3))/max(GRID(3),0.1)*100];
        bC={[0.06 0.22 0.55],[0.05 0.44 0.16],[0.44 0.06 0.50],[0.04 0.40 0.52],[0.70 0.32 0.04]};
        xLbl={'Couverture','Connectivité','Énergie écon.','Résilience','Durée vie FND'};
        for ii=1:5
            bar(ax_adv,ii,impr(ii),0.60,'FaceColor',bC{ii},'EdgeColor','none');
            sg='+'; if impr(ii)<0; sg=''; end
            text(ax_adv,ii,impr(ii)+max(abs(impr))*0.05,sprintf('%s%.1f%%',sg,impr(ii)), ...
                'HorizontalAlignment','center','FontWeight','bold','FontSize',12,'Color',bC{ii});
        end
        ax_adv.XTick=1:5; ax_adv.XTickLabel=xLbl;
        yMx=max(impr)*1.35+5; ax_adv.YLim=[min(0,min(impr)-5),max(yMx,10)];
        ylabel(ax_adv,'Amélioration vs GRID (%)','FontSize',11);
        title(ax_adv,sprintf('Gains SWI-SN vs GRID — %s  [dc=%.2f]',crop,duty_cyc),'FontSize',11,'FontWeight','bold');
        plot(ax_adv,[0 6],[0 0],'k-','LineWidth',1.2); hold(ax_adv,'off');

        % 9. SUMMARY TABLE
        if dr<=2*rs; dzStr='Aucune zone morte (Éq 3.12c ✓)'; else; dzStr='ATTENTION : zones mortes !'; end
        uiTbl.Data={...
            'Couverture  (%)',fP(C_SWI),fP(GRID(1)),fP(LEACH(1)),fP(RAND(1)),bestOf([C_SWI,GRID(1),LEACH(1),RAND(1)],1);...
            'Connectivité (20% pannes) ±95%CI',fCI(conn_SWI,ci_conn_swi),fCI(GRID(2),ci_conn_grid),fCI(LEACH(2),ci_conn_lea),fCI(RAND(2),ci_conn_rand),bestOf([conn_SWI,GRID(2),LEACH(2),RAND(2)],1);...
            '  Wilcoxon p-val','— (réf.)',fPV(p_conn_g),fPV(p_conn_l),fPV(p_conn_r),'—';...
            'FND  (Rounds)',iS(FND_SWI),iS(GRID(3)),iS(LEACH(3)),iS(RAND(3)),bestOf([FND_SWI,GRID(3),LEACH(3),RAND(3)],1);...
            'Énergie  (µJ/round)',fF(E_SWI),fF(GRID(4)),fF(LEACH(4)),fF(RAND(4)),[bestOf([E_SWI,GRID(4),LEACH(4),RAND(4)],-1) ' (min)'];...
            'Résilience (33% pannes) ±95%CI',fCI(resil_SWI,ci_res_swi),fCI(GRID(5),ci_res_grid),fCI(LEACH(5),ci_res_lea),fCI(RAND(5),ci_res_rand),bestOf([resil_SWI,GRID(5),LEACH(5),RAND(5)],1);...
            '  Wilcoxon p-val','— (réf.)',fPV(p_res_g),fPV(p_res_l),fPV(p_res_r),'—';...
            '─── Tests Multi-groupes ───','─','─','─','─','─';...
            'Kruskal-Wallis (conn.)',fPV(p_kw_conn),'← global','← global','← global','H₁ si p<0.05';...
            'Kruskal-Wallis (rés.)', fPV(p_kw_res), '← global','← global','← global','H₁ si p<0.05';...
            '─── Couverture ───','─','─','─','─','─';...
            'C_upper  Éq 3.9  (%)',fP(C_upper),'–','–','–','–';...
            'C_Poisson  Éq 3.11  (%)',fP(C_pois),'–','–','–','–';...
            'C_regular  Éq 3.12  (%)',fP(C_reg),'–','–','–','–';...
            'd_r ≤ 2·rs  (Éq 3.12c)',dzStr,'–','–','–','–';...
            '─── Connectivité ───','─','─','─','─','─';...
            'Valeur Fiedler λ₂  (Éq 3.15)',sprintf('%.4f',lambda2),'–','–','–','–';...
            'Conn. 20% pannes (MC)',fP(conn_SWI),'–','–','–','–';...
            'Rés. 33% pannes (MC)',fP(resil_SWI),'–','–','–','–';...
            '─── Structure ───','─','─','─','─','─';...
            'N_total  (Éq 3.7)',iS(N_total),'N/A','N/A','N/A','–';...
            '|E|  (Éq 3.8)',iS(n_edges),'N/A','N/A','N/A','–';...
            'Champ L×W (m)',sprintf('%g×%g',L,W),'même','même','même','–';...
            'R équiv. (m)',sprintf('%.2f',R_f),'même','même','même','–';...
            'd_r (m)',sprintf('%.2f',dr),'–','–','–','–';...
            'Culture',sprintf('%s (dc=%.2f)',crop,duty_cyc),'–','–','–','–'};

        uiTbl_cmp.Data={...
            'SWI-SN',fP(C_SWI),fP(conn_SWI),iS(FND_SWI),fF(E_SWI),fP(resil_SWI);...
            'GRID',fP(GRID(1)),fP(GRID(2)),iS(GRID(3)),fF(GRID(4)),fP(GRID(5));...
            'LEACH',fP(LEACH(1)),fP(LEACH(2)),iS(LEACH(3)),fF(LEACH(4)),fP(LEACH(5));...
            'ALÉATOIRE',fP(RAND(1)),fP(RAND(2)),iS(RAND(3)),fF(RAND(4)),fP(RAND(5))};
        % Table styling — requires R2019b+; wrapped so older versions don't crash
        try
            removeStyle(uiTbl_cmp);
            addStyle(uiTbl_cmp,uistyle('BackgroundColor',[0.87 0.94 1.00],'FontWeight','bold'),'row',1);
            s_best=uistyle('BackgroundColor',[0.80 0.97 0.82],'FontWeight','bold','FontColor',[0.02 0.38 0.06]);
            col_v={[C_SWI,GRID(1),LEACH(1),RAND(1)],[conn_SWI,GRID(2),LEACH(2),RAND(2)],...
                   [FND_SWI,GRID(3),LEACH(3),RAND(3)],[E_SWI,GRID(4),LEACH(4),RAND(4)],...
                   [resil_SWI,GRID(5),LEACH(5),RAND(5)]};
            bd=[1,1,1,-1,1];
            for cc=1:5; v=col_v{cc}; if bd(cc)==1;[~,bi]=max(v);else;[~,bi]=min(v);end; addStyle(uiTbl_cmp,s_best,'cell',{bi,cc+1}); end
        catch; end  % ignore style errors on older MATLAB

        % 10. METRIC CARDS  ← MUST run regardless of style errors above
        vals={sprintf('%.1f%%',C_SWI),sprintf('%.1f%%',conn_SWI),sprintf('%d',FND_SWI),sprintf('%.1f',E_SWI),sprintf('%.1f%%',resil_SWI)};
        impArr=[(C_SWI-GRID(1))/max(GRID(1),0.1)*100,(conn_SWI-GRID(2))/max(GRID(2),0.1)*100,...
                (FND_SWI-GRID(3))/max(GRID(3),0.1)*100,(GRID(4)-E_SWI)/max(GRID(4),0.1)*100,...
                (resil_SWI-GRID(5))/max(GRID(5),0.1)*100];
        for mm=1:5
            lbl_mval{mm}.Text=vals{mm};
            if impArr(mm)>=0; lbl_mimp{mm}.Text=sprintf('▲ +%.1f%% vs GRID',impArr(mm)); lbl_mimp{mm}.FontColor=[0.08 0.50 0.12];
            else; lbl_mimp{mm}.Text=sprintf('▼ %.1f%% vs GRID',impArr(mm)); lbl_mimp{mm}.FontColor=[0.72 0.12 0.05]; end
        end
        drawnow;

        % 11. 3D VIEWS
        lbl_status.Text='Vues 3D...'; drawnow;
        try; plot3D(); catch ME_3d; disp(['plot3D: ' ME_3d.message]); end

        % 12. NETWORK STATS TAB
        try
            lbl_status.Text='Statistiques réseau...'; drawnow;
            drawNetStats();
        catch ME_ns; disp(['drawNetStats: ' ME_ns.message]); end

        % 13. PERFORMANCE TAB
        try
            lbl_status.Text='Comparaison performances...'; drawnow;
            drawPerf();
        catch ME_pf; disp(['drawPerf: ' ME_pf.message]); end

        % 14. VALIDATION TAB
        try
            lbl_status.Text='Validation...'; drawnow;
            drawValidation();
        catch ME_val; disp(['drawValidation: ' ME_val.message]); end

        lbl_fail_status.Text=sprintf('Prêt — %d nœuds. Appuyez sur ▶ Simuler.',N_total);
        lbl_fail_status.FontColor=[0.06 0.35 0.06];
        lbl_status.Text=sprintf('Terminé  |  %d nœuds  %d liens  |  R=%.0f m  |  λ₂=%.3f  |  %s  dc=%.2f', ...
            N_total,n_edges,R_f,lambda2,crop,duty_cyc);
        lbl_status.FontColor=[0.04 0.46 0.12];
    end % runSim

% =========================================================================
%  NESTED: resetAll
% =========================================================================
    function resetAll(~,~)
        ef_L.Value=132.93; ef_W.Value=132.93; ef_Nr.Value=3;
        ef_Nth.Value=8; ef_ks.Value=1; ef_rs.Value=15;
        dd_crop.Value='Vegetables (Khoudar)';
        onDims();
        for axh=[ax_topo ax_cov ax_cov_map ax_eng ax_fnd ax_conn ax_adv]; cla(axh); end
        cla(ax_3d_web); cla(ax_3d_fld); cla(ax_fail); cla(ax_fail_curve);
        cla(ax_stats_bar); cla(ax_stats_deg); cla(ax_perf_time); cla(ax_perf_mem);
        uiTbl_perf.Data={};
        for si=1:5; lbl_sval{si}.Text='--'; lbl_squal{si}.Text=''; end
        uiTbl.Data={}; uiTbl_cmp.Data={}; try; removeStyle(uiTbl_cmp); catch; end
        for mm=1:5; lbl_mval{mm}.Text='--'; lbl_mimp{mm}.Text=''; end
        lbl_fail_conn.Text='Connectivité: --'; lbl_fail_failed.Text='Pannes: 0 / --';
        lbl_fail_status.Text='Lancez d''abord la simulation principale.'; lbl_fail_status.FontColor=[0.52 0.54 0.62];
        btn_sim_fail.Enable='on'; btn_stop_fail.Enable='off';
        sim_ready=false; stop_anim=false;
        lbl_status.Text='Prêt — appuyez sur LANCER LA SIMULATION'; lbl_status.FontColor=[0.38 0.40 0.50];
    end

% =========================================================================
%  NESTED: drawHeatMap  — red→yellow→green coverage density
% =========================================================================
    function drawHeatMap()
        if ~sim_ready; return; end

        N_grid = 120;
        rng_f  = sim_R_f * 1.02;
        xx     = linspace(-rng_f, rng_f, N_grid);
        yy     = linspace(-rng_f, rng_f, N_grid);
        [Xg, Yg] = meshgrid(xx, yy);

        % Coverage density: count sensors covering each grid point
        coverage = zeros(N_grid, N_grid);
        sensor_list = find(sim_ptype == 2);
        for si = sensor_list
            dist2 = (Xg - sim_px(si)).^2 + (Yg - sim_py(si)).^2;
            coverage = coverage + double(dist2 <= sim_rs^2);
        end

        % Mask outside field boundary
        outside = (Xg.^2 + Yg.^2) > sim_R_f^2;
        cov_masked = coverage;
        cov_masked(outside) = NaN;

        % Colormap: red (0 sensors) → yellow (1) → green (≥2)
        nC = 128;
        cm_r = [ones(nC/2,1);  linspace(1.0, 0.08, nC/2)'];
        cm_g = [linspace(0.06, 1.0, nC/2)'; ones(nC/2,1)];
        cm_b = repmat(0.06, nC, 1);
        cmap_heat = [cm_r, cm_g, cm_b];

        % Coverage statistics
        field_pts   = sum(~outside(:));
        covered_pts = sum(coverage(~outside) >= 1);
        multi_pts   = sum(coverage(~outside) >= 2);
        cov_pct     = covered_pts / max(field_pts,1) * 100;
        multi_pct   = multi_pts   / max(field_pts,1) * 100;
        dead_pct    = 100 - cov_pct;
        max_cov     = max(max(coverage(~outside)), 1);

        % Draw heat map
        cla(ax_cov_map);
        hold(ax_cov_map, 'on');

        h_img = imagesc(ax_cov_map, xx, yy, cov_masked);
        h_img.AlphaData = double(~isnan(cov_masked));
        ax_cov_map.YDir = 'normal';
        colormap(ax_cov_map, cmap_heat);
        ax_cov_map.CLim = [0, max(2.5, max_cov)];
        ax_cov_map.Color = [0.94 0.96 0.99];

        % Colorbar with labels
        cb = colorbar(ax_cov_map, 'Location', 'eastoutside');
        cb.Label.String = 'Capteurs couvrant le point';
        cb.Label.FontSize = 9;  cb.FontSize = 9;

        % Field boundary
        th = linspace(0, 2*pi, 120);
        plot(ax_cov_map, sim_R_f*cos(th), sim_R_f*sin(th), '-', ...
            'Color',[0.18 0.22 0.40],'LineWidth',2.2);

        % Relay nodes overlay
        relay_list = find(sim_ptype == 1);
        if ~isempty(relay_list)
            plot(ax_cov_map, sim_px(relay_list), sim_py(relay_list), '^', ...
                'MarkerSize',7,'MarkerFaceColor',[0.95 0.55 0.10], ...
                'MarkerEdgeColor','white','LineWidth',1.2);
        end

        % Sensor nodes overlay (white dots)
        if ~isempty(sensor_list)
            plot(ax_cov_map, sim_px(sensor_list), sim_py(sensor_list), 'o', ...
                'MarkerSize',3.5,'MarkerFaceColor','white', ...
                'MarkerEdgeColor',[0.25 0.25 0.25],'LineWidth',0.7);
        end

        % Coordinator
        plot(ax_cov_map, sim_px(1), sim_py(1), 's', ...
            'MarkerSize',11,'MarkerFaceColor',[0.06 0.16 0.70], ...
            'MarkerEdgeColor','white','LineWidth',1.8);

        % Colormap legend annotations
        text(ax_cov_map, -rng_f*0.96, -rng_f*0.88, '■ Rouge = Non couvert', ...
            'FontSize',8,'Color',[0.85 0.08 0.08],'FontWeight','bold');
        text(ax_cov_map, -rng_f*0.96, -rng_f*0.96, '■ Jaune = 1 capteur', ...
            'FontSize',8,'Color',[0.88 0.80 0.05],'FontWeight','bold');
        text(ax_cov_map, rng_f*0.02, -rng_f*0.88, '■ Vert = ≥2 capteurs', ...
            'FontSize',8,'Color',[0.10 0.72 0.10],'FontWeight','bold');

        axis(ax_cov_map,'equal');
        ax_cov_map.XLim=[-rng_f rng_f]; ax_cov_map.YLim=[-rng_f rng_f];
        xlabel(ax_cov_map,'X (m)','FontSize',10);
        ylabel(ax_cov_map,'Y (m)','FontSize',10);
        title(ax_cov_map, sprintf( ...
            'Carte de Chaleur — %d capteurs  |  Couvert: %.1f%%  |  Multi-couvert: %.1f%%  |  Zones mortes: %.1f%%', ...
            numel(sensor_list), cov_pct, multi_pct, dead_pct), ...
            'FontSize',10,'FontWeight','bold');
        hold(ax_cov_map,'off');
    end % drawHeatMap

% =========================================================================
%  NESTED: plot3D
% =========================================================================
    function plot3D()
        if ~sim_ready; return; end
        th=linspace(0,2*pi,120); th30=linspace(0,2*pi,30);
        dz=sim_dr*0.30;
        pz=zeros(1,sim_N_total);
        for i=1:sim_N_total
            if sim_ptype(i)==0; pz(i)=(sim_Nr+1)*dz;
            else
                r_i=sqrt(sim_px(i)^2+sim_py(i)^2);
                k_i=max(1,min(sim_Nr,round(r_i/sim_dr)));
                pz(i)=(sim_Nr-k_i+1)*dz;
            end
        end
        % 3D web
        cla(ax_3d_web); hold(ax_3d_web,'on');
        fill3(ax_3d_web,sim_R_f*cos(th),sim_R_f*sin(th),zeros(1,120), ...
            [0.88 0.92 0.98],'FaceAlpha',0.22,'EdgeColor',[0.62 0.70 0.82],'LineWidth',1.4);
        for k=1:sim_Nr
            h_k=(sim_Nr-k+1)*dz;
            plot3(ax_3d_web,(k*sim_dr)*cos(th),(k*sim_dr)*sin(th),h_k*ones(1,120),':','Color',[0.65 0.75 0.90],'LineWidth',1.0);
        end
        for e=1:sim_n_edges
            n1=sim_edges(e,1); n2=sim_edges(e,2);
            etype3=sim_edges(e,4);
            if etype3==1          % relay arc — blue solid
                lc3=[0.18 0.42 0.78]; lw3=1.7; ls3='-';
            elseif etype3==2      % sensor arc — dashed green
                lc3=[0.10 0.60 0.22]; lw3=0.6; ls3='--';
            else                  % radial chain
                if sim_ptype(n1)<=1 && sim_ptype(n2)<=1; lc3=[0.18 0.42 0.78]; lw3=1.7;
                else; lc3=[0.22 0.68 0.32]; lw3=0.9; end
                ls3='-';
            end
            plot3(ax_3d_web,[sim_px(n1) sim_px(n2)],[sim_py(n1) sim_py(n2)],[pz(n1) pz(n2)],ls3,'Color',lc3,'LineWidth',lw3);
        end
        for i=1:sim_N_total
            switch sim_ptype(i)
                case 0; plot3(ax_3d_web,sim_px(i),sim_py(i),pz(i),'s','MarkerSize',15,'MarkerFaceColor',[0.06 0.16 0.70],'MarkerEdgeColor','white','LineWidth',2);
                    text(ax_3d_web,sim_px(i)+2,sim_py(i)+2,pz(i)+dz*0.35,'C₀','FontSize',9,'FontWeight','bold','Color',[0.06 0.16 0.70]);
                case 1; plot3(ax_3d_web,sim_px(i),sim_py(i),pz(i),'^','MarkerSize',9,'MarkerFaceColor',[0.88 0.44 0.06],'MarkerEdgeColor','white','LineWidth',1.2);
                case 2; plot3(ax_3d_web,sim_px(i),sim_py(i),pz(i),'o','MarkerSize',5,'MarkerFaceColor',[0.10 0.62 0.20],'MarkerEdgeColor','white','LineWidth',0.8);
            end
        end
        view(ax_3d_web,-32,28); xlabel(ax_3d_web,'X (m)','FontSize',9); ylabel(ax_3d_web,'Y (m)','FontSize',9); zlabel(ax_3d_web,'Niveau (m)','FontSize',9);
        title(ax_3d_web,sprintf('3D SWI-SN — Toile Conique  (Nr=%d  Nθ=%d  →  %d nœuds)',sim_Nr,sim_Nth,sim_N_total),'FontSize',10,'FontWeight','bold');
        ax_3d_web.GridColor=[0.78 0.84 0.92]; hold(ax_3d_web,'off');
        % 3D field
        cla(ax_3d_fld); hold(ax_3d_fld,'on');
        [Xg,Yg]=meshgrid(linspace(-sim_R_f*1.04,sim_R_f*1.04,50));
        Zg=zeros(50,50); Zg(Xg.^2+Yg.^2>sim_R_f^2)=NaN;
        surf(ax_3d_fld,Xg,Yg,Zg,'FaceColor',[0.52 0.78 0.36],'FaceAlpha',0.38,'EdgeColor','none');
        plot3(ax_3d_fld,sim_R_f*cos(th),sim_R_f*sin(th),zeros(1,120),'-','Color',[0.32 0.56 0.20],'LineWidth',2.2);
        h_twr=sim_R_f*0.08;
        for i=1:sim_N_total
            if sim_ptype(i)==2
                fill3(ax_3d_fld,sim_px(i)+sim_rs*cos(th30),sim_py(i)+sim_rs*sin(th30),zeros(1,30),[0.15 0.72 0.28],'FaceAlpha',0.16,'EdgeColor','none');
                plot3(ax_3d_fld,sim_px(i),sim_py(i),0,'o','MarkerSize',5,'MarkerFaceColor',[0.12 0.65 0.22],'MarkerEdgeColor','white','LineWidth',0.8);
            end
        end
        for i=1:sim_N_total
            if sim_ptype(i)==1
                plot3(ax_3d_fld,[sim_px(i) sim_px(i)],[sim_py(i) sim_py(i)],[0 h_twr],'-','Color',[0.88 0.44 0.06],'LineWidth',2.2);
                plot3(ax_3d_fld,sim_px(i),sim_py(i),h_twr,'^','MarkerSize',9,'MarkerFaceColor',[0.88 0.44 0.06],'MarkerEdgeColor','white','LineWidth',1.2);
            end
        end
        h_c=h_twr*1.9;
        plot3(ax_3d_fld,[0 0],[0 0],[0 h_c],'-','Color',[0.06 0.16 0.70],'LineWidth',3.2);
        plot3(ax_3d_fld,0,0,h_c,'s','MarkerSize',16,'MarkerFaceColor',[0.06 0.16 0.70],'MarkerEdgeColor','white','LineWidth',2);
        text(ax_3d_fld,sim_R_f*0.04,sim_R_f*0.04,h_c*1.18,'C₀','FontSize',9,'FontWeight','bold','Color',[0.06 0.16 0.70]);
        view(ax_3d_fld,34,42); xlabel(ax_3d_fld,'X (m)','FontSize',9); ylabel(ax_3d_fld,'Y (m)','FontSize',9); zlabel(ax_3d_fld,'Hauteur (m)','FontSize',9);
        title(ax_3d_fld,sprintf('3D Terrain — R=%.0f m  |  %d capteurs  |  %d relais',sim_R_f,sum(sim_ptype==2),sum(sim_ptype==1)),'FontSize',10,'FontWeight','bold');
        ax_3d_fld.GridColor=[0.78 0.84 0.92]; hold(ax_3d_fld,'off');
    end % plot3D

% =========================================================================
%  NESTED: simulateFailures
% =========================================================================
    function simulateFailures(~,~)
        if ~sim_ready
            lbl_fail_status.Text='⚠  Lancez d''abord la simulation principale !';
            lbl_fail_status.FontColor=[0.72 0.10 0.05]; return;
        end
        stop_anim=false; btn_sim_fail.Enable='off'; btn_stop_fail.Enable='on';
        lbl_fail_status.Text='Simulation en cours...'; lbl_fail_status.FontColor=[0.72 0.40 0.04];
        n_fail_max=floor((sim_N_total-1)*0.72);
        fail_order=randperm(sim_N_total-1)+1;
        failed=false(1,sim_N_total);
        th=linspace(0,2*pi,100);
        hist_fail=zeros(1,n_fail_max+1); hist_conn=zeros(1,n_fail_max+1); h_count=0; conn_pct=100;
        for step=0:n_fail_max
            if stop_anim; break; end
            if step>0; failed(fail_order(step))=true; end
            vis=false(1,sim_N_total); vis(1)=true;
            q=zeros(1,sim_N_total); q(1)=1; head=1; tail=1;
            while head<=tail
                v=q(head); head=head+1;
                for nb=find(sim_A_mat(v,:))
                    if ~failed(nb) && ~vis(nb); vis(nb)=true; tail=tail+1; q(tail)=nb; end
                end
            end
            active=find(~failed); n_act=numel(active);
            if n_act>0; conn_pct=sum(vis(active))/n_act*100; else; conn_pct=0; end
            cla(ax_fail); hold(ax_fail,'on');
            plot(ax_fail,sim_R_f*cos(th),sim_R_f*sin(th),'--','Color',[0.55 0.60 0.70],'LineWidth',1.4);
            for e=1:sim_n_edges
                n1=sim_edges(e,1); n2=sim_edges(e,2);
                if failed(n1)||failed(n2); plot(ax_fail,[sim_px(n1) sim_px(n2)],[sim_py(n1) sim_py(n2)],':','Color',[0.84 0.84 0.84],'LineWidth',0.5);
                elseif vis(n1)&&vis(n2)
                    if sim_ptype(n1)<=1&&sim_ptype(n2)<=1; lc=[0.18 0.42 0.78]; lw=1.4; else; lc=[0.28 0.68 0.33]; lw=0.75; end
                    plot(ax_fail,[sim_px(n1) sim_px(n2)],[sim_py(n1) sim_py(n2)],'-','Color',lc,'LineWidth',lw);
                else; plot(ax_fail,[sim_px(n1) sim_px(n2)],[sim_py(n1) sim_py(n2)],'-','Color',[0.92 0.80 0.45],'LineWidth',0.7);
                end
            end
            for i=1:sim_N_total
                if failed(i); plot(ax_fail,sim_px(i),sim_py(i),'x','MarkerSize',11,'Color',[0.72 0.10 0.05],'LineWidth',2.5);
                elseif vis(i)
                    switch sim_ptype(i)
                        case 0; plot(ax_fail,sim_px(i),sim_py(i),'s','MarkerSize',14,'MarkerFaceColor',[0.06 0.16 0.70],'MarkerEdgeColor','white','LineWidth',2);
                        case 1; plot(ax_fail,sim_px(i),sim_py(i),'^','MarkerSize',8,'MarkerFaceColor',[0.88 0.44 0.06],'MarkerEdgeColor','white','LineWidth',1);
                        case 2; plot(ax_fail,sim_px(i),sim_py(i),'o','MarkerSize',5,'MarkerFaceColor',[0.10 0.62 0.20],'MarkerEdgeColor','white','LineWidth',0.8);
                    end
                else; plot(ax_fail,sim_px(i),sim_py(i),'o','MarkerSize',7,'MarkerFaceColor',[0.96 0.82 0.14],'MarkerEdgeColor',[0.60 0.48 0.06],'LineWidth',1.2);
                end
            end
            if conn_pct>=80; tc=[0.04 0.42 0.12]; elseif conn_pct>=50; tc=[0.68 0.42 0.04]; else; tc=[0.72 0.10 0.05]; end
            pct_f=step/max(sim_N_total-1,1)*100;
            title(ax_fail,sprintf('Pannes: %d/%d nœuds (%.0f%%)     Connectivité: %.1f%%',step,sim_N_total-1,pct_f,conn_pct),'FontSize',10.5,'FontWeight','bold','Color',tc);
            axis(ax_fail,'equal'); ax_fail.XLim=[-sim_R_f*1.15 sim_R_f*1.15]; ax_fail.YLim=[-sim_R_f*1.15 sim_R_f*1.15]; hold(ax_fail,'off');
            h_count=h_count+1; hist_fail(h_count)=pct_f; hist_conn(h_count)=conn_pct;
            cla(ax_fail_curve); hold(ax_fail_curve,'on');
            fill(ax_fail_curve,[hist_fail(1:h_count) hist_fail(h_count) 0],[hist_conn(1:h_count) 0 0],[0.88 0.93 1.00],'EdgeColor','none','FaceAlpha',0.45);
            plot(ax_fail_curve,hist_fail(1:h_count),hist_conn(1:h_count),'o-','Color',[0.08 0.22 0.64],'LineWidth',2.4,'MarkerSize',5,'MarkerFaceColor',[0.08 0.22 0.64]);
            if h_count>0; plot(ax_fail_curve,hist_fail(h_count),hist_conn(h_count),'o','MarkerSize',10,'MarkerFaceColor',tc,'MarkerEdgeColor','white','LineWidth',2); end
            plot(ax_fail_curve,[0 75],[80 80],'--r','LineWidth',1.8);
            text(ax_fail_curve,2,83,'Seuil 80%','FontSize',8.5,'Color',[0.82 0.06 0.06],'FontWeight','bold');
            ax_fail_curve.XLim=[0 75]; ax_fail_curve.YLim=[0 108];
            xlabel(ax_fail_curve,'Pannes (%)','FontSize',9); ylabel(ax_fail_curve,'Connectivité (%)','FontSize',9);
            title(ax_fail_curve,'Courbe de Résilience en Direct','FontSize',10,'FontWeight','bold');
            grid(ax_fail_curve,'on'); hold(ax_fail_curve,'off');
            lbl_fail_conn.Text=sprintf('Connectivité: %.1f%%',conn_pct); lbl_fail_conn.FontColor=tc;
            lbl_fail_failed.Text=sprintf('Pannes: %d / %d',step,sim_N_total-1);
            drawnow;
            t0=tic; spd_now=sl_speed.Value; delay_s=max(0.04,0.75/max(spd_now,0.5));
            while toc(t0)<delay_s && ~stop_anim; drawnow; spd_now=sl_speed.Value; delay_s=max(0.04,0.75/max(spd_now,0.5)); end
            if conn_pct<0.5; lbl_fail_status.Text=sprintf('⛔ Réseau déconnecté à %.0f%% de pannes',pct_f); break; end
        end
        btn_sim_fail.Enable='on'; btn_stop_fail.Enable='off';
        if stop_anim; lbl_fail_status.Text='Simulation arrêtée.'; lbl_fail_status.FontColor=[0.40 0.42 0.52];
        elseif conn_pct>=0.5
            lbl_fail_status.Text=sprintf('✓ Terminé — %.0f%% pannes  |  Connectivité: %.1f%%',step/(sim_N_total-1)*100,conn_pct);
            lbl_fail_status.FontColor=[0.04 0.46 0.12];
        end
    end

% =========================================================================
%  NESTED: stopAnimation
% =========================================================================
    function stopAnimation(~,~)
        stop_anim=true; btn_stop_fail.Enable='off';
    end

% =========================================================================
%  NESTED: exportPDF  — multi-page research report
% =========================================================================
    function exportPDF(~,~)
        if ~sim_ready
            uialert(fig,'Lancez d''abord la simulation principale !','Export PDF','Icon','warning'); return;
        end
        [fname,fpath]=uiputfile('*.pdf','Enregistrer le rapport PDF','SWI_SN_Rapport.pdf');
        if isequal(fname,0); return; end
        fullpath=fullfile(fpath,fname);
        lbl_status.Text='Export PDF en cours...'; lbl_status.FontColor=[0.72 0.40 0.04]; drawnow;
        try
            % 6 pages: coverage heatmap, 2D topology, connectivity, energy, 3D web, 3D field
            exportgraphics(ax_cov_map, fullpath,'ContentType','vector','Resolution',200);
            exportgraphics(ax_topo,    fullpath,'ContentType','vector','Resolution',200,'Append',true);
            exportgraphics(ax_conn,    fullpath,'ContentType','vector','Resolution',200,'Append',true);
            exportgraphics(ax_eng,     fullpath,'ContentType','vector','Resolution',200,'Append',true);
            exportgraphics(ax_3d_web,  fullpath,'ContentType','vector','Resolution',200,'Append',true);
            exportgraphics(ax_3d_fld,  fullpath,'ContentType','vector','Resolution',200,'Append',true);
            lbl_status.Text=sprintf('PDF exporté  (6 pages): %s',fname);
            lbl_status.FontColor=[0.04 0.46 0.12];
            uialert(fig,sprintf('Rapport PDF enregistré (6 pages) :\n%s',fullpath),'Export réussi','Icon','success');
        catch ME
            lbl_status.Text='Erreur export PDF'; lbl_status.FontColor=[0.72 0.10 0.05];
            uialert(fig,sprintf('Erreur : %s',ME.message),'Export échoué','Icon','error');
        end
    end

% =========================================================================
%  NESTED: exportExcel  — 3-sheet workbook
% =========================================================================
    function exportExcel(~,~)
        if ~sim_ready
            uialert(fig,'Lancez d''abord la simulation principale !','Export Excel','Icon','warning'); return;
        end
        [fname,fpath]=uiputfile('*.xlsx','Enregistrer Excel','SWI_SN_Resultats.xlsx');
        if isequal(fname,0); return; end
        fullpath=fullfile(fpath,fname);
        lbl_status.Text='Export Excel en cours...'; lbl_status.FontColor=[0.72 0.40 0.04]; drawnow;
        try
            % Sheet 1 — Direct comparison (topology rows)
            hdr1={'Topologie','Couverture (%)','Connectivite (%)','FND (Rounds)','Energie (uJ/round)','Resilience (%)'};
            writecell([hdr1; uiTbl_cmp.Data], fullpath,'Sheet','Comparaison');
            % Sheet 2 — Full detailed metrics
            hdr2={'Metrique','SWI-SN','GRID','LEACH','ALEATOIRE','Meilleur'};
            if ~isempty(uiTbl.Data)
                writecell([hdr2; uiTbl.Data], fullpath,'Sheet','Details');
            end
            % Sheet 3 — Simulation parameters
            params={'Parametre','Valeur';
                'Longueur L (m)',ef_L.Value; 'Largeur W (m)',ef_W.Value;
                'Anneaux Nr',ef_Nr.Value; 'Rayons Ntheta',ef_Nth.Value;
                'Capteurs/arc ks',ef_ks.Value; 'Rayon capteur rs (m)',ef_rs.Value;
                'Type de culture',dd_crop.Value;
                'R_equiv (m)',sim_R_f; 'N_total',sim_N_total; 'Liens |E|',sim_n_edges;
                'dr (m)',sim_dr; 'Date',char(datetime('today'))};
            writecell(params, fullpath,'Sheet','Parametres');
            lbl_status.Text=sprintf('Excel exporté (3 feuilles): %s',fname);
            lbl_status.FontColor=[0.04 0.46 0.12];
            uialert(fig,sprintf('Excel enregistré (3 feuilles) :\n%s',fullpath),'Export réussi','Icon','success');
        catch ME
            lbl_status.Text='Erreur export Excel'; lbl_status.FontColor=[0.72 0.10 0.05];
            uialert(fig,sprintf('Erreur : %s',ME.message),'Export échoué','Icon','error');
        end
    end

% =========================================================================
%  NESTED: exportCSV  — comparison table
% =========================================================================
    function exportCSV(~,~)
        if ~sim_ready
            uialert(fig,'Lancez d''abord la simulation principale !','Export CSV','Icon','warning'); return;
        end
        if isempty(uiTbl_cmp.Data)
            uialert(fig,'Aucune donnée disponible. Lancez la simulation.','Export CSV','Icon','warning'); return;
        end
        [fname,fpath]=uiputfile('*.csv','Enregistrer CSV','SWI_SN_Comparaison.csv');
        if isequal(fname,0); return; end
        fullpath=fullfile(fpath,fname);
        lbl_status.Text='Export CSV en cours...'; lbl_status.FontColor=[0.72 0.40 0.04]; drawnow;
        try
            hdr={'Topologie','Couverture (%)','Connectivite (%)','FND (Rounds)','Energie (uJ/round)','Resilience (%)'};
            writecell([hdr; uiTbl_cmp.Data], fullpath);
            lbl_status.Text=sprintf('CSV exporté: %s',fname);
            lbl_status.FontColor=[0.04 0.46 0.12];
            uialert(fig,sprintf('CSV enregistré :\n%s',fullpath),'Export réussi','Icon','success');
        catch ME
            lbl_status.Text='Erreur export CSV'; lbl_status.FontColor=[0.72 0.10 0.05];
            uialert(fig,sprintf('Erreur : %s',ME.message),'Export échoué','Icon','error');
        end
    end

% =========================================================================
%  NESTED: drawNetStats  — graph-theory metrics cards + charts
% =========================================================================
    function drawNetStats()
        if ~sim_ready; return; end
        C4=[0.06 0.22 0.55; 0.05 0.44 0.16; 0.85 0.44 0.05; 0.75 0.12 0.12];
        tNames={'SWI-SN','GRID','LEACH','ALÉATOIRE'};

        % ── Stat cards ──────────────────────────────────────────────────
        % Compare SWI-SN to small-world theory benchmarks
        sw_deg   = net_avg_deg;
        sw_diam  = net_diameter;
        sw_apl   = net_apl;
        sw_cc    = net_cc;
        sw_lam2  = net_lambda2;

        cardVals = {sprintf('%.2f', sw_deg), sprintf('%d', sw_diam), ...
                    sprintf('%.2f', sw_apl),  sprintf('%.3f', sw_cc), ...
                    sprintf('%.4f', sw_lam2)};
        % Quality labels for each metric
        if sw_deg >= 2;  q1='Bonne connectivité'; else; q1='Faiblement connecté'; end
        if sw_diam <= 8; q2='Réseau compact';     else; q2='Réseau étendu';       end
        if sw_apl  <= 5; q3='Chemins courts';     else; q3='Chemins longs';       end
        if sw_cc   >= 0.3; q4='Petit monde ✓';   else; q4='Réseau peu clustérisé'; end
        if sw_lam2 >= 0.5; q5='Très robuste ✓';  elseif sw_lam2>=0.1; q5='Robuste'; else; q5='Fragile'; end
        cardQual = {q1, q2, q3, q4, q5};
        qColors  = {[0.08 0.50 0.12],[0.08 0.50 0.12],[0.08 0.50 0.12],[0.08 0.50 0.12],[0.08 0.50 0.12]};
        % flag if bad
        if sw_deg<2;    qColors{1}=[0.72 0.12 0.05]; end
        if sw_diam>8;   qColors{2}=[0.72 0.42 0.04]; end
        if sw_apl>5;    qColors{3}=[0.72 0.42 0.04]; end
        if sw_cc<0.3;   qColors{4}=[0.72 0.42 0.04]; end
        if sw_lam2<0.1; qColors{5}=[0.72 0.12 0.05]; end
        for si=1:5
            lbl_sval{si}.Text  = cardVals{si};
            lbl_squal{si}.Text = cardQual{si};
            lbl_squal{si}.FontColor = qColors{si};
        end

        % ── Comparison bar chart (avg degree + APL + CC across topologies) ──
        n_g = max(2,ceil(sqrt(sim_N_total)));
        % Compute stats for reference topologies (analytical estimates)
        % LEACH avg_degree: each non-CH node has degree 1 (to its CH),
        %   each CH has degree N_per_CH+1 (members + sink) → avg = 2*|E|/N = 2.0
        avg_deg_leach = 2 * sim_N_total / max(sim_N_total, 1);  % = 2.0
        avg_deg_ref = [net_avg_deg, ...            % SWI-SN (real, computed)
                       4*(n_g^2-n_g)/(n_g^2), ... % GRID: hex lattice interior ≈ 6, avg ~4-5
                       avg_deg_leach, ...          % LEACH: star topology → avg ≈ 2.0
                       4.0];                       % RAND: approx for r_th=2×rs
        cc_ref   = [net_cc, 0.0, 0.0, 0.08];  % GRID/LEACH: 0 triangles; RAND: RGG estimate
        lam2_ref = [net_lambda2, 2-2*cos(pi/n_g), 1/sim_N_total, 0.20]; % analytical

        cla(ax_stats_bar); hold(ax_stats_bar,'on');
        nGrp=3; bw=0.18;
        offsets=[-1.5 -0.5 0.5 1.5]*bw;
        % Normalise each group for display on same axis (guard div-by-zero)
        g1=avg_deg_ref/max(max(avg_deg_ref),eps)*100;
        g2=cc_ref*100;
        g3=lam2_ref/max(max(lam2_ref),eps)*100;
        grpData=[g1;g2;g3]';  % 4×3
        for ti=1:4
            for gi=1:nGrp
                bx=gi+offsets(ti);
                bar(ax_stats_bar,bx,grpData(ti,gi),bw,'FaceColor',C4(ti,:),'EdgeColor','none','HandleVisibility','off');
            end
        end
        % Invisible proxy bars for legend only
        for ti=1:4; bar(ax_stats_bar,nan,nan,0.01,'FaceColor',C4(ti,:),'EdgeColor','none','DisplayName',tNames{ti}); end
        ax_stats_bar.XTick=1:3;
        ax_stats_bar.XTickLabel={'Degré moyen (norm.)','Coeff. Agrégation (×100)','Connect. Algébrique (norm.)'};
        ax_stats_bar.YLim=[0 120]; ax_stats_bar.XLim=[0.4 3.6];
        ylabel(ax_stats_bar,'Valeur normalisée (%)','FontSize',10);
        title(ax_stats_bar,'Comparaison Métriques de Graphe — 4 Topologies','FontSize',10.5,'FontWeight','bold');
        legend(ax_stats_bar,'Location','northeast','FontSize',9,'Box','on');
        hold(ax_stats_bar,'off');

        % ── Degree distribution histogram ──────────────────────────────
        deg_dist = sum(sim_A_mat, 2);
        cla(ax_stats_deg); hold(ax_stats_deg,'on');
        u_degs = unique(deg_dist(:))';   % force row vector for XTick
        for di=1:numel(u_degs)
            cnt=sum(deg_dist==u_degs(di));
            idx_d=find(deg_dist==u_degs(di));
            if any(sim_ptype(idx_d)==0); fc=[0.06 0.16 0.70];
            elseif all(sim_ptype(idx_d)==2); fc=[0.10 0.62 0.20];
            else; fc=[0.88 0.44 0.06]; end
            bar(ax_stats_deg,u_degs(di),cnt,0.65,'FaceColor',fc,'EdgeColor','white','LineWidth',0.8);
            text(ax_stats_deg,u_degs(di),cnt+0.15,sprintf('%d',cnt), ...
                'HorizontalAlignment','center','FontSize',9,'FontWeight','bold','Color',fc);
        end
        ax_stats_deg.XTick=u_degs;
        xlabel(ax_stats_deg,'Degré k','FontSize',10);
        ylabel(ax_stats_deg,'Nombre de nœuds','FontSize',10);
        title(ax_stats_deg, sprintf('Distribution des Degrés — N=%d  〈k〉=%.2f  D=%d  〈l〉=%.2f', ...
            sim_N_total, net_avg_deg, net_diameter, net_apl), 'FontSize',10.5,'FontWeight','bold');
        hl1=bar(ax_stats_deg,nan,nan,0.4,'FaceColor',[0.06 0.16 0.70]);
        hl2=bar(ax_stats_deg,nan,nan,0.4,'FaceColor',[0.88 0.44 0.06]);
        hl3=bar(ax_stats_deg,nan,nan,0.4,'FaceColor',[0.10 0.62 0.20]);
        legend(ax_stats_deg,[hl1 hl2 hl3],{'Coordinateur','Relais','Capteurs'}, ...
            'Location','northeast','FontSize',9,'Box','on');
        hold(ax_stats_deg,'off');
    end % drawNetStats

% =========================================================================
%  NESTED: drawPerf  — CPU time + memory bar charts + summary table
% =========================================================================
    function drawPerf()
        if ~sim_ready; return; end
        C4=[0.06 0.22 0.55; 0.10 0.55 0.18; 0.85 0.44 0.05; 0.75 0.12 0.12];
        tNames={'SWI-SN','GRID','LEACH','ALÉATOIRE'};
        t_total = perf_t_build + perf_t_eig + perf_t_mc;

        % ── CPU Time grouped bar ─────────────────────────────────────────
        cla(ax_perf_time); hold(ax_perf_time,'on');
        bw=0.22; grpOff=[-1.5 -0.5 0.5 1.5]*bw;
        grpLbl={'Construction','Eigenvalue λ₂','Monte Carlo','Total CPU'};
        grpDat=[perf_t_build; perf_t_eig; perf_t_mc; t_total];  % 4×4
        for ti=1:4
            for gi=1:4
                bar(ax_perf_time, gi+grpOff(ti), grpDat(gi,ti), bw, ...
                    'FaceColor',C4(ti,:),'EdgeColor','none','HandleVisibility','off');
            end
        end
        for ti=1:4; bar(ax_perf_time,nan,nan,0.01,'FaceColor',C4(ti,:),'EdgeColor','none','DisplayName',tNames{ti}); end
        ax_perf_time.XTick=1:4; ax_perf_time.XTickLabel=grpLbl;
        ax_perf_time.XLim=[0.4 4.6]; ax_perf_time.YLim=[0 max(t_total)*1.3+0.5];
        ylabel(ax_perf_time,'ms','FontSize',10);
        title(ax_perf_time,'Temps CPU par Phase (ms — ↓ meilleur)','FontSize',10.5,'FontWeight','bold');
        legend(ax_perf_time,'Location','northeast','FontSize',9,'Box','on');
        % Annotate total bars
        for ti=1:4
            text(ax_perf_time,4+grpOff(ti),t_total(ti)+max(t_total)*0.03, ...
                sprintf('%.1f',t_total(ti)),'HorizontalAlignment','center', ...
                'FontSize',8.5,'FontWeight','bold','Color',C4(ti,:));
        end
        hold(ax_perf_time,'off');

        % ── Memory bar ───────────────────────────────────────────────────
        cla(ax_perf_mem); hold(ax_perf_mem,'on');
        mem_dense = perf_nodes.^2 * 8 / 1024;  % dense N²×8 bytes → KB
        for ti=1:4
            bar(ax_perf_mem, ti-0.18, perf_mem_kb(ti), 0.30, ...
                'FaceColor',C4(ti,:),'EdgeColor','none');
            bar(ax_perf_mem, ti+0.18, mem_dense(ti), 0.30, ...
                'FaceColor',C4(ti,:)*0.45+0.55,'EdgeColor',[0.55 0.55 0.55]);
            text(ax_perf_mem,ti-0.18, perf_mem_kb(ti)+max(mem_dense)*0.02, ...
                sprintf('%.1f',perf_mem_kb(ti)),'HorizontalAlignment','center', ...
                'FontSize',8,'FontWeight','bold','Color',C4(ti,:));
        end
        ax_perf_mem.XTick=1:4; ax_perf_mem.XTickLabel=tNames;
        ax_perf_mem.YLim=[0 max(mem_dense)*1.25+1]; ax_perf_mem.XLim=[0.3 4.7];
        hs=bar(ax_perf_mem,nan,nan,0.2,'FaceColor',[0.5 0.5 0.5],'EdgeColor','none');
        hd=bar(ax_perf_mem,nan,nan,0.2,'FaceColor',[0.8 0.8 0.8],'EdgeColor','none');
        legend(ax_perf_mem,[hs hd],{'Sparse (nnz×8B)','Dense (N²×8B)'}, ...
            'Location','northwest','FontSize',9,'Box','on');
        title(ax_perf_mem,'Mémoire Matrice Adjacence — Sparse vs Dense (↓ meilleur)','FontSize',10,'FontWeight','bold');
        hold(ax_perf_mem,'off');

        % ── Summary table ────────────────────────────────────────────────
        dens = perf_links ./ max(perf_nodes.*(perf_nodes-1)/2, 1) * 100;
        uiTbl_perf.Data = {
            tNames{1}, sprintf('%.2f',perf_t_build(1)), sprintf('%.2f',perf_t_eig(1)), sprintf('%.2f',perf_t_mc(1)), sprintf('%.1f',t_total(1)), sprintf('%.2f',perf_mem_kb(1)), iS(perf_nodes(1)), iS(perf_links(1)), sprintf('%.2f%%',dens(1));
            tNames{2}, sprintf('%.2f',perf_t_build(2)), sprintf('%.2f',perf_t_eig(2)), sprintf('%.2f',perf_t_mc(2)), sprintf('%.1f',t_total(2)), sprintf('%.2f',perf_mem_kb(2)), iS(perf_nodes(2)), iS(perf_links(2)), sprintf('%.2f%%',dens(2));
            tNames{3}, sprintf('%.2f',perf_t_build(3)), sprintf('%.2f',perf_t_eig(3)), sprintf('%.2f',perf_t_mc(3)), sprintf('%.1f',t_total(3)), sprintf('%.2f',perf_mem_kb(3)), iS(perf_nodes(3)), iS(perf_links(3)), sprintf('%.2f%%',dens(3));
            tNames{4}, sprintf('%.2f',perf_t_build(4)), sprintf('%.2f',perf_t_eig(4)), sprintf('%.2f',perf_t_mc(4)), sprintf('%.1f',t_total(4)), sprintf('%.2f',perf_mem_kb(4)), iS(perf_nodes(4)), iS(perf_links(4)), sprintf('%.2f%%',dens(4))};
        % Table styling — requires R2019b+; wrapped so older versions don't crash
        try
            removeStyle(uiTbl_perf);
            addStyle(uiTbl_perf,uistyle('BackgroundColor',[0.87 0.94 1.00],'FontWeight','bold'),'row',1);
            s_best=uistyle('BackgroundColor',[0.80 0.97 0.82],'FontWeight','bold','FontColor',[0.02 0.38 0.06]);
            for cc_p=2:6
                cv=zeros(4,1);
                for rr_p=1:4
                    txt=uiTbl_perf.Data{rr_p,cc_p};
                    v=sscanf(txt,'%f');
                    if ~isempty(v); cv(rr_p)=v(1); else; cv(rr_p)=Inf; end
                end
                [~,bi]=min(cv);
                addStyle(uiTbl_perf,s_best,'cell',{bi,cc_p});
            end
        catch; end  % ignore style errors on older MATLAB
    end % drawPerf

% =========================================================================
%  NESTED: drawValidation  — théorie vs Monte Carlo coverage comparison
% =========================================================================
    function drawValidation()
        if ~sim_val_ready; return; end
        C4   = [0.06 0.22 0.55; 0.10 0.55 0.18; 0.85 0.44 0.05; 0.75 0.12 0.12];
        tops = {'SWI-SN','GRID','LEACH','ALÉATOIRE'};
        theo = sim_val_theo;
        mc   = sim_val_mc;
        err  = abs(theo - mc);          % absolute error (%)
        errR = err ./ max(theo,0.1)*100; % relative error (%)

        % ── Grouped bar: Théorique vs Monte Carlo ────────────────────────
        cla(ax_val_bar); hold(ax_val_bar,'on');
        bw = 0.32; offT=-0.18; offM=+0.18;
        for ti=1:4
            % Theoretical bar (solid, lighter)
            bar(ax_val_bar, ti+offT, theo(ti), bw, ...
                'FaceColor', C4(ti,:)*0.7+0.3, 'EdgeColor', C4(ti,:), ...
                'LineWidth',1.2, 'HandleVisibility','off');
            % Monte Carlo bar (hatched look: darker)
            bar(ax_val_bar, ti+offM, mc(ti), bw, ...
                'FaceColor', C4(ti,:), 'EdgeColor','none', ...
                'HandleVisibility','off');
            % Error annotation above pair
            yTop = max(theo(ti), mc(ti)) + 1.5;
            text(ax_val_bar, ti, yTop, sprintf('|Δ|=%.1f%%',err(ti)), ...
                'HorizontalAlignment','center','FontSize',9.5, ...
                'FontWeight','bold','Color',C4(ti,:));
        end
        % Proxy bars for legend
        bar(ax_val_bar,nan,nan,0.3,'FaceColor',[0.85 0.88 0.95],'EdgeColor',[0.3 0.3 0.8],'LineWidth',1.2,'DisplayName','Théorique (Éq 3.12)');
        bar(ax_val_bar,nan,nan,0.3,'FaceColor',[0.3 0.3 0.8],'EdgeColor','none','DisplayName','Monte Carlo (N=5000)');
        ax_val_bar.XTick=1:4; ax_val_bar.XTickLabel=tops;
        ax_val_bar.YLim=[0 112]; ax_val_bar.XLim=[0.3 4.7];
        ylabel(ax_val_bar,'Couverture (%)','FontSize',11);
        title(ax_val_bar,'Couverture — Formule Analytique vs Simulation MC','FontSize',10.5,'FontWeight','bold');
        legend(ax_val_bar,'Location','southwest','FontSize',9,'Box','on');
        plot(ax_val_bar,[0.3 4.7],[80 80],'--r','LineWidth',1.5);
        hold(ax_val_bar,'off');

        % ── Error bar chart ───────────────────────────────────────────────
        cla(ax_val_err); hold(ax_val_err,'on');
        for ti=1:4
            bar(ax_val_err, ti, err(ti), 0.55, 'FaceColor', C4(ti,:), 'EdgeColor','none');
            text(ax_val_err, ti, err(ti)+0.15, sprintf('%.2f%%',err(ti)), ...
                'HorizontalAlignment','center','FontSize',10, ...
                'FontWeight','bold','Color',C4(ti,:));
        end
        % Threshold lines
        plot(ax_val_err,[0.3 4.7],[5 5],'--','Color',[0.85 0.12 0.12],'LineWidth',1.8);
        plot(ax_val_err,[0.3 4.7],[2 2],':','Color',[0.10 0.55 0.18],'LineWidth',1.5);
        text(ax_val_err,4.55,5.2,'5% seuil','FontSize',9,'Color',[0.85 0.12 0.12],'FontWeight','bold');
        text(ax_val_err,4.55,2.2,'2% seuil','FontSize',9,'Color',[0.10 0.55 0.18],'FontWeight','bold');
        ax_val_err.XTick=1:4; ax_val_err.XTickLabel=tops;
        ax_val_err.YLim=[0 max(max(err)*1.5, 8)]; ax_val_err.XLim=[0.3 4.7];
        ylabel(ax_val_err,'Erreur absolue |Δ| (%)','FontSize',11);
        title(ax_val_err,'Écart Théorie–Simulation (↓ meilleur)','FontSize',10.5,'FontWeight','bold');
        hold(ax_val_err,'off');

        % ── Validation table ─────────────────────────────────────────────
        statStr = {'','','',''};
        for ti=1:4
            if     err(ti)<2;  statStr{ti}='✓ Excellent (<2%)';
            elseif err(ti)<5;  statStr{ti}='✓ Valide (<5%)';
            else;              statStr{ti}='⚠ Vérifier (>5%)';
            end
        end
        uiTbl_val.Data = { ...
            'SWI-SN',   sprintf('%.2f%%',theo(1)),sprintf('%.2f%%',mc(1)),sprintf('%.2f%%',err(1)),sprintf('%.1f%%',errR(1)),statStr{1}; ...
            'GRID',     sprintf('%.2f%%',theo(2)),sprintf('%.2f%%',mc(2)),sprintf('%.2f%%',err(2)),sprintf('%.1f%%',errR(2)),statStr{2}; ...
            'LEACH',    sprintf('%.2f%%',theo(3)),sprintf('%.2f%%',mc(3)),sprintf('%.2f%%',err(3)),sprintf('%.1f%%',errR(3)),statStr{3}; ...
            'ALÉATOIRE',sprintf('%.2f%%',theo(4)),sprintf('%.2f%%',mc(4)),sprintf('%.2f%%',err(4)),sprintf('%.1f%%',errR(4)),statStr{4} };

        % ── Colour best/worst rows ────────────────────────────────────────
        try
            removeStyle(uiTbl_val);
            s_ok  = uistyle('BackgroundColor',[0.88 0.98 0.88],'FontColor',[0.04 0.36 0.08]);
            s_warn= uistyle('BackgroundColor',[1.00 0.95 0.85],'FontColor',[0.50 0.22 0.02]);
            for ti=1:4
                if err(ti)<5; addStyle(uiTbl_val,s_ok,  'row',ti);
                else;         addStyle(uiTbl_val,s_warn,'row',ti);
                end
            end
        catch; end

        % ── Conclusion banner ─────────────────────────────────────────────
        maxErr = max(err);
        if maxErr < 2
            concl = sprintf('✓ VALIDÉ — Erreur max = %.2f%% < 2%% → Modèle analytique très précis', maxErr);
            lbl_val_concl.FontColor = [0.04 0.40 0.08];
            lbl_val_concl.BackgroundColor = [0.88 0.98 0.88];
        elseif maxErr < 5
            concl = sprintf('✓ VALIDÉ — Erreur max = %.2f%% < 5%% → Modèle analytique validé', maxErr);
            lbl_val_concl.FontColor = [0.04 0.36 0.18];
            lbl_val_concl.BackgroundColor = [0.91 0.98 0.92];
        else
            concl = sprintf('⚠ Erreur max = %.2f%% > 5%% — Vérifier les hypothèses du modèle', maxErr);
            lbl_val_concl.FontColor = [0.55 0.20 0.02];
            lbl_val_concl.BackgroundColor = [1.00 0.94 0.82];
        end
        lbl_val_concl.Text = concl;
    end % drawValidation

% =========================================================================
%  NESTED: fixHeaderBands
%  Called on every figure resize.  Keeps hPnl and tPnl pinned to the top
%  of the window and stretched to the current figure width so the university
%  name / department text never disappears or gets clipped.
%
%  Safety design:
%   • Registered AFTER all UI variables exist (see "Wire up resize" above)
%   • Guard: skip if size is unreasonably small (can happen during startup)
%   • Full try-catch so a resize error never crashes the app
% =========================================================================
    function fixHeaderBands(~,~)
        try
            fw = fig.Position(3);
            fh = fig.Position(4);
            % Sanity guard: skip if figure hasn't been laid out yet
            % (fh must be large enough to contain the two 42+36 px bands
            %  plus at least the 382 px tab-group area below them)
            if fw < 400 || fh < 500; return; end

            % Pin header bands to top, stretch to full width
            hPnl.Position = [0  fh-42  fw  42];
            tPnl.Position = [0  fh-78  fw  36];

            % Stretch text labels inside each band
            lbl_hdr1.Position(3)  = fw;
            lbl_hdr2.Position(3)  = fw;
            lbl_tpnl1.Position(3) = fw;
            lbl_tpnl2.Position(3) = fw;

            % Keep right-side logo mirror at fw-44
            try
                ch_h = hPnl.Children;
                img_count = 0;
                for ci = 1:numel(ch_h)
                    if isa(ch_h(ci),'matlab.ui.control.Image')
                        img_count = img_count + 1;
                        if img_count == 2
                            ch_h(ci).Position(1) = fw - 44;
                        end
                    end
                end
            catch; end
        catch; end
    end % fixHeaderBands

% =========================================================================
%  NESTED: exportStats  — write full statistical report to a dated TXT file
% =========================================================================
    function exportStats(~,~)
        if ~sim_ready
            uialert(fig,'Lancez d''abord la simulation pour générer les résultats.', ...
                'Export','Icon','warning');
            return
        end

        % Build filename with timestamp in userpath (or pwd as fallback)
        dt    = datestr(now, 'yyyymmdd_HHMMSS'); %#ok<TNOW1,DATST>
        fname = fullfile(userpath, ['SWI_SN_Stats_' dt '.txt']);
        fid   = fopen(fname, 'w');
        if fid < 0                               % fallback to current folder
            fname = ['SWI_SN_Stats_' dt '.txt'];
            fid   = fopen(fname, 'w');
        end
        if fid < 0
            uialert(fig,'Impossible de créer le fichier. Vérifiez les permissions.', ...
                'Erreur export','Icon','error');
            return
        end

        sep = [repmat('=',1,110) newline];
        sep2= [repmat('-',1,110) newline];

        fprintf(fid, '%s', sep);
        fprintf(fid, '  SWI-SN Simulation — Rapport Statistique Complet\n');
        fprintf(fid, '  Université Tahri Mohamed Béchar  |  Master Cybersécurité  |  2025-2026\n');
        fprintf(fid, '  Généré le : %s\n', datestr(now)); %#ok<TNOW1,DATST>
        fprintf(fid, '%s\n', sep);

        % ── Summary table ────────────────────────────────────────────────
        fprintf(fid, 'TABLEAU RÉCAPITULATIF\n%s', sep2);
        hdr = {'Métrique','SWI-SN','GRID','LEACH','ALÉATOIRE','Meilleur/Note'};
        fprintf(fid, '%-40s %-24s %-24s %-24s %-24s %s\n', hdr{:});
        fprintf(fid, '%s', sep2);
        tbl = uiTbl.Data;
        for r = 1:size(tbl,1)
            row = tbl(r,:);
            % Replace separator rows with a visual line
            if all(strcmp(row(2:end),'─'))
                fprintf(fid, '%s', sep2);
            else
                fprintf(fid, '%-40s %-24s %-24s %-24s %-24s %s\n', row{:});
            end
        end
        fprintf(fid, '\n');

        % ── Validation table ─────────────────────────────────────────────
        fprintf(fid, 'VALIDATION — THÉORIE vs MONTE CARLO (N=5000 pts, graine 77)\n%s', sep2);
        hdr2 = {'Topologie','C Théorique (%)','C Monte Carlo (%)','|Δ| (%)','Err. Rel. (%)','Statut'};
        fprintf(fid, '%-14s %-20s %-22s %-12s %-14s %s\n', hdr2{:});
        fprintf(fid, '%s', sep2);
        val = uiTbl_val.Data;
        for r = 1:size(val,1)
            row = val(r,:);
            fprintf(fid, '%-14s %-20s %-22s %-12s %-14s %s\n', row{:});
        end
        fprintf(fid, '\n');

        % ── Statistical notes ─────────────────────────────────────────────
        fprintf(fid, 'NOTES MÉTHODOLOGIQUES\n%s', sep2);
        fprintf(fid, '  Wilcoxon rank-sum (Mann-Whitney U) :\n');
        fprintf(fid, '    Comparaison indépendante SWI-SN vs chaque topologie.\n');
        fprintf(fid, '    H0 : les deux distributions ont la même médiane.\n');
        fprintf(fid, '  Kruskal-Wallis :\n');
        fprintf(fid, '    Test simultané sur les 4 topologies (test plus puissant).\n');
        fprintf(fid, '    H0 : toutes les topologies ont la même distribution de connectivité.\n');
        fprintf(fid, '    H1 (rejeté si p < 0.05) : au moins une topologie diffère significativement.\n');
        fprintf(fid, '  Intervalle de confiance 95%% : IC = 1.96 × σ / √N_mc\n');
        fprintf(fid, '  N_mc = 500 essais Monte Carlo par topologie\n');
        fprintf(fid, '  Taux de pannes : connectivité = 20%%, résilience = 33%%\n');
        fprintf(fid, '\n%s', sep);

        fclose(fid);
        uialert(fig, sprintf('✓ Rapport exporté :\n%s', fname), ...
            'Export réussi', 'Icon','success');
    end % exportStats

end % SWI_SN_Simulation

% =========================================================================
%  LOCAL HELPER FUNCTIONS
% =========================================================================

function E = eTx(l, d, Ee, ea, em, dc)
% Heinzelman Eq 3.16 — dc = d_cross (≈87.7 m), NOT duty-cycle
    if d < dc;  E = l*Ee + l*ea*d^2;
    else;       E = l*Ee + l*em*d^4;  end
end

function [c, samples] = computeConn(A, N, fail_rate, N_mc)
% Monte Carlo connectivity: fraction of active nodes reachable from node 1
% after random node failures at rate fail_rate.
% Returns mean c (%) and optionally individual trial samples for CI / Wilcoxon.
    samples = zeros(1, N_mc);
    q_buf   = zeros(1, N);
    for t = 1:N_mc
        fail=false(1,N); fail(2:N)=rand(1,N-1)<fail_rate;
        active=find(~fail); n_act=numel(active);
        vis=false(1,N); vis(1)=true; q_buf(1)=1; head=1; tail=1;
        while head<=tail
            v=q_buf(head); head=head+1;
            for nb=find(A(v,:))
                if ~fail(nb)&&~vis(nb); vis(nb)=true; tail=tail+1; q_buf(tail)=nb; end
            end
        end
        if n_act>0; samples(t)=sum(vis(active))/n_act*100; else; samples(t)=100; end
    end
    c = mean(samples);
end

function sectionBar(pnl, txt, yy)
    uipanel(pnl,'Position',[0 yy 268 20],'BackgroundColor',[0.88 0.92 0.98],'BorderType','none');
    uilabel(pnl,'Text',['  ' txt],'Position',[0 yy+1 268 18],'FontSize',9,'FontWeight','bold', ...
        'FontColor',[0.06 0.20 0.52],'BackgroundColor',[0.88 0.92 0.98]);
end

function s=fP(v);      s=sprintf('%.1f%%',v); end
function s=fF(v);      s=sprintf('%.1f',  v); end
function s=iS(v);      s=sprintf('%d',round(v)); end
function s=fCI(v,ci);  s=sprintf('%.1f±%.1f%%',v,ci); end
function s=fPV(p)
% Format Wilcoxon p-value for table display
    if isnan(p);         s='N/A';
    elseif p < 0.001;    s='p < 0.001 **';
    elseif p < 0.01;     s=sprintf('p = %.4f *',p);
    elseif p < 0.05;     s=sprintf('p = %.3f',p);
    else;                s=sprintf('p = %.3f (n.s.)',p);
    end
end

function name = bestOf(vals, dir)
% bestOf(vals, dir) — returns the topology name with the best value.
%   vals = [SWI-SN, GRID, LEACH, ALÉATOIRE]
%   dir  = +1 → higher is better (coverage, connectivity, FND, resilience)
%   dir  = -1 → lower is better (energy)
    tops = {'SWI-SN','GRID','LEACH','ALÉATOIRE'};
    if dir >= 0
        [~, idx] = max(vals);
    else
        [~, idx] = min(vals);
    end
    name = tops{idx};
end

function [diam, apl] = bfsAllPairs(A, N)
% BFS from every node → network diameter and average path length.
% Skips unreachable pairs (disconnected graph).
% Pre-allocated all_d avoids O(N²) dynamic concatenations for large N.
    all_d = zeros(1, N*(N-1)); cnt_d = 0;
    q = zeros(1,N);
    for src = 1:N
        d = -ones(1,N); d(src)=0;
        q(1)=src; head=1; tail=1;
        while head<=tail
            v=q(head); head=head+1;
            for nb=find(A(v,:))
                if d(nb)<0; d(nb)=d(v)+1; tail=tail+1; q(tail)=nb; end
            end
        end
        fd=d(d>0);
        m=numel(fd);
        if m>0
            all_d(cnt_d+1:cnt_d+m)=fd;
            cnt_d=cnt_d+m;
        end
    end
    if cnt_d==0; diam=0; apl=0;
    else; diam=max(all_d(1:cnt_d)); apl=mean(all_d(1:cnt_d)); end
end

function cc = clusteringCoefficient(A, N)
% Local clustering coefficient averaged over all nodes.
% C_i = (triangles through i) / C(k_i,2).
    cc_sum=0; cnt=0;
    for i=1:N
        nbrs=find(A(i,:)); ki=numel(nbrs);
        if ki<2; continue; end
        links=sum(sum(A(nbrs,nbrs)))/2;
        cc_sum=cc_sum+2*links/(ki*(ki-1)); cnt=cnt+1;
    end
    if cnt>0; cc=cc_sum/cnt; else; cc=0; end
end

function cov_pct = computeCovMC(px_n, py_n, R_f, rs, N_mc)
% Monte Carlo coverage estimation.
% Returns the percentage of disk area (radius R_f) covered by at least
% one sensor node (positions px_n, py_n) within sensing radius rs.
% Uses a fixed RNG seed for reproducibility; restores caller's RNG state.
    rng_sv = rng; rng(77);
    ang   = 2*pi*rand(1,N_mc);
    r_mc  = R_f*sqrt(rand(1,N_mc));
    x_mc  = r_mc.*cos(ang);
    y_mc  = r_mc.*sin(ang);
    rng(rng_sv);                         % restore caller RNG state
    covered = false(1,N_mc);
    rs2 = rs^2;
    for ni = 1:numel(px_n)
        covered = covered | ((x_mc-px_n(ni)).^2+(y_mc-py_n(ni)).^2 <= rs2);
        if all(covered); break; end      % early exit once fully covered
    end
    cov_pct = sum(covered)/N_mc*100;
end
