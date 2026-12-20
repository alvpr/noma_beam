function study = reproduce(target)
%REPRODUCE Generate Figures 2-7 and Tables 1-4 of the IEEE Access paper.
% reproduce, reproduce(5), reproduce("tables"), or S = reproduce("all").
arguments
    target (1,1) string {mustBeMember(target,["all","tables","2","3","4","5","6","7"])} = "all"
end
out = fullfile(fileparts(mfilename('fullpath')),'results');
if ~isfolder(out), mkdir(out); end

% Section IV. All distances in wavelengths and powers in watts.
side = 12;
v = 0.63*((1:side)-(side+1)/2);
[x,y] = meshgrid(v);
c.tx = [x(:) y(:) zeros(numel(x),1)];
c.snr = 1e-3/1e-10;
c.cap = 3/numel(x);
c.amin = 100;
c.beta = [1e-3 1e-2 1e-1];
users = {[8 0 16; -40 0 72], [16 0 32; -12 0 40]};
study = cell(1,2);
for j = 1:2
    ids = {2:3,4:7};
    if ~any(target==["all","tables",string(ids{j})]), continue, end
    s = solveCase(c,users{j});
    study{j} = s;
    if any(target==["all","tables"])
        writeTables(s,j,out)
        save(fullfile(out,sprintf('Scenario%d.mat',j)),'c','s')
    end
    for id = ids{j}
        if target=="all" || target==string(id)
            drawFigure(id,s,c,out)
        end
    end
end
end

function s = solveCase(c,rx)
H = channel(c.tx,rx);
s.rx = rx;
s.H = H;
s.gMax = sum(abs(H).^2,2).';
s.gNB = abs(channel([0 0 0],rx)).'.^2;
s.amax = c.snr*s.gMax(1)-1;
for k=1:numel(c.beta)
    s.noma(k) = design(H,c,c.beta(k),"product");
end
s.prop = s.noma(2);
s.tdma = design(H,c,[],"TDMA");
s.bf1 = design(H,c,s.prop.beta,"BF1");
s.sumLow = design(H,c,s.prop.beta,"sum");
s.sumHigh = design(H,c,s.prop.beta,"sum",s.amax);
s.sum = s.sumLow;
if sum(s.sumHigh.rates)>sum(s.sumLow.rates), s.sum = s.sumHigh; end
% Use plane waves for design only. Evaluate in the physical NF channel.
s.ff = design(channel(c.tx,rx,true),c,s.prop.beta,"product");
s.gFF = abs(H*s.ff.w).'.^2;
s.points = [s.gNB;s.prop.g;s.gFF;s.gMax];
s.pointRates = rates(s.points,s.prop.a,s.prop.beta,c.snr);
end

function writeTables(s,j,out)
x = [s.prop s.sum s.bf1];
A = [[x.goal].' vertcat(x.rates) vertcat(x.g) [x.a].'];
T = array2table(A,'VariableNames',{'R','R1','R2','g1','g2','a_opt'}, ...
    'RowNames',{'Prop.','S. Max.','BF 1'});
x = [s.tdma s.noma];
B = [[x.goal];vertcat(x.rates).'];
U = array2table(B,'VariableNames',["TDMA" "NOMA_beta_"+string([s.noma.beta])], ...
    'RowNames',{'R','R1','R2'});
disp(T); disp(U)
writetable(T,fullfile(out,sprintf('Table%d.csv',j)),'WriteRowNames',true)
writetable(U,fullfile(out,sprintf('Table%d.csv',j+2)),'WriteRowNames',true)
end
