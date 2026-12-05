function cfg = make_config(name, varargin)
%MAKE_CONFIG  Relay configuration used in the paper's figures and tables.
%
%   cfg = MAKE_CONFIG(name) with name one of
%     'direct'      direct S-D hybrid link             M = 1, N = 1
%     '1hop_2'      one hop with two UAV relays        M = 1, N = 2
%     '2hop_2p1b'   two hops, two primary + one backup UAV per hop
%                                                      M = 2, N = 3
%     '3hop_1'      three hops, one UAV relay per hop  M = 3, N = 1
%     '3hop_4'      three hops, four UAV relays per hop M = 3, N = 4
%     '5hop_2'      five hops, two UAV relays per hop  M = 5, N = 2
%     '2hop_1'      single UAV relay, S-R-D            M = 2, N = 1
%   cfg = MAKE_CONFIG('custom', M, N, label) for any other M x N.
%
%   "M hops with N relays per hop" is modelled as N parallel paths of M
%   decode-and-forward hops each (Eq. 89-90). See README "Deviations".

switch name
    case 'direct',    M = 1; N = 1; lab = 'Direct Link';
    case '1hop_2',    M = 1; N = 2; lab = 'One Hop with Two UAV Relays';
    case '2hop_2p1b', M = 2; N = 3; lab = 'Two Hops, Two Primary + One Backup UAV per Hop';
    case '3hop_1',    M = 3; N = 1; lab = 'Three Hops with One UAV Relay Per Hop';
    case '3hop_4',    M = 3; N = 4; lab = 'Three Hops with Four UAV Relays Per Hop';
    case '5hop_2',    M = 5; N = 2; lab = 'Five Hops with Two UAV Relays Per Hop';
    case '2hop_1',    M = 2; N = 1; lab = 'Single UAV Relay (S-R-D)';
    case 'custom'
        M = varargin{1}; N = varargin{2};
        if numel(varargin) >= 3, lab = varargin{3}; else, lab = sprintf('%d hops x %d relays', M, N); end
    otherwise
        error('make_config:name', 'Unknown configuration "%s".', name);
end
cfg.name = name;
cfg.M = M;
cfg.N = N;
cfg.via_uav = ~strcmp(name, 'direct');   % a UAV is involved in every case but the direct link
cfg.label = lab;
end
