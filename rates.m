function R = rates(g,a,beta,snr)
%RATES Each row of g contains [g1 g2]. snr = pmax / noise power.
if isempty(a)                            % Equal slots, Eq. (14)
    R = 0.5*log2(1+snr*g);
else                                     % NOMA, Eqs. (5) and (10)
    p1 = snr/(1+a);
    p2 = a*p1;
    R = [log2(1+p1*g(:,1)./(1+beta^2*p2*g(:,1))), ...
         log2(1+p2*g(:,2)./(1+p1*g(:,2)))];
end
end
