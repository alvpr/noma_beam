function sol = design(H,c,beta,method,start)
%DESIGN SQP for a common beam, with joint power allocation for NOMA.
N = size(H,2);
w0 = H(1,:)'/norm(H(1,:));
amax = c.snr*norm(H(1,:))^2-1;
if nargin<5, start = c.amin; end
assert(amax>=c.amin,'Infeasible power ratio interval.')
gain = @(w) abs(H*w).'.^2;
if method=="BF1"
    % Include both endpoints of the closed interval in the scalar search.
    fun = @(a) -prod(rates(gain(w0),a,beta,c.snr));
    candidates = [c.amin fminbnd(fun,c.amin,amax) amax];
    [~,k] = min(arrayfun(fun,candidates));
    a = candidates(k);
    w = w0;
    iterations = 0;
else
    % Use log(a) to scale the ratio across several orders of magnitude.
    x0 = [real(w0);imag(w0)];
    lb = -inf(2*N,1); ub = -lb;
    if method~="TDMA"
        x0(end+1) = log(start);
        lb(end+1) = log(c.amin);
        ub(end+1) = log(amax);
    end
    opts = optimoptions('fmincon','Algorithm','sqp','Display','off', ...
        'ConstraintTolerance',1e-9,'OptimalityTolerance',1e-7, ...
        'MaxFunctionEvaluations',100000,'SpecifyConstraintGradient',true);
    [x,~,flag,info] = fmincon(@objective,x0,[],[],[],[],lb,ub,@limits,opts);
    assert(flag>0,'SQP failed: %s',info.message)
    iterations = info.iterations;
    [w,a] = unpack(x);
end
assert(norm(w)^2<=1+1e-7 && max(abs(w).^2)<=c.cap+1e-7)
g = gain(w);
R = rates(g,a,beta,c.snr);
sol = struct('w',w,'a',a,'g',g,'rates',R,'goal',sqrt(prod(R)), ...
             'beta',beta,'iterations',iterations);

    function [beam,ratio] = unpack(z)
        beam = complex(z(1:N),z(N+1:2*N));
        ratio = exp(z(2*N+1:end));  % Empty for TDMA
    end

    function f = objective(z)
        [beam,ratio] = unpack(z);
        r = rates(gain(beam),ratio,beta,c.snr);
        if method=="sum"
            f = -sum(r);
        else
            f = -prod(r);           % Same maximizer as geometric mean
        end
    end

    function [ineq,eq,J,Jeq] = limits(z)
        p = z(1:N).^2 + z(N+1:2*N).^2;
        ineq = [sum(p)-1;p-c.cap];
        eq = [];
        if nargout>2
            J = zeros(numel(z),N+1);
            J(1:2*N,:) = 2*[z(1:2*N) [diag(z(1:N));diag(z(N+1:2*N))]];
            Jeq = [];
        end
    end
end
