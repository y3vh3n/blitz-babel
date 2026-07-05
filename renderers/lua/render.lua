local function tier(v)
    if v < 20 then return 128,128,128
    elseif v < 35 then return 200,60,60
    elseif v < 50 then return 220,140,40
    elseif v < 65 then return 220,210,60
    elseif v < 80 then return 110,200,90
    elseif v < 92 then return 70,190,210
    else return 190,90,220 end
end

local vals = {tonumber(arg[1]), tonumber(arg[2]), tonumber(arg[3]), tonumber(arg[4])}
local xs = {20,80,140,200}

print("P3\n240 120\n255")
for y=0,119 do
    for x=0,239 do
        local r,g,b = 13,17,23
        for i=1,4 do
            local h = math.floor(vals[i]/100*90 + 0.5)
            if x>=xs[i] and x<xs[i]+30 and y>=110-h and y<110 then
                r,g,b = tier(vals[i])
            end
        end
        print(r.." "..g.." "..b)
    end
end
