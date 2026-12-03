function [CA10, CA50, CA90, xb, Q_total] = burnAngles(CA_deg, aHR)
% Crank angles where 10, 50 and 90 % of the heat has been released, the burn fraction xb (0 to 1)
% and the total heat Q_total [J], counted from the lowest point before combustion to the peak.
CA = CA_deg(:);
aHR = aHR(:);

[Q_max, iMax] = max(aHR);
[Q_min, iMin] = min(aHR(1:iMax));       % start of combustion (after the evaporation dip)
Q_total = Q_max - Q_min;

xb = (aHR - Q_min) / Q_total;
xb(1:iMin) = 0;
xb = min(cummax(max(xb, 0)), 1);

CA10 = crossing(CA, xb, 0.10);
CA50 = crossing(CA, xb, 0.50);
CA90 = crossing(CA, xb, 0.90);
end


function CA_x = crossing(CA, xb, level)
% Crank angle where the burn fraction first reaches the given level,
% interpolated between the two neighbouring points.
i = find(xb >= level, 1);
if isempty(i) || i == 1
    CA_x = NaN;
    return
end
CA_x = interp1(xb([i-1 i]), CA([i-1 i]), level);
end
