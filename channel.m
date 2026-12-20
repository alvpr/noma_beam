function H = channel(tx,rx,farField)
%CHANNEL Rows are receivers, columns are transmit elements. Units are lambda.
% Equations (7) and (8) for isotropic elements, array centre at the origin.
if nargin<3, farField = false; end
if farField
    r = vecnorm(rx,2,2);
    phaseDistance = r - (rx./r)*tx.';
else
    r = sqrt((rx(:,1)-tx(:,1).').^2 + (rx(:,2)-tx(:,2).').^2 ...
           + (rx(:,3)-tx(:,3).').^2);
    phaseDistance = r;
end
H = exp(-2i*pi*phaseDistance)./(4*pi*r);
end
