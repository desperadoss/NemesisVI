-- Where a person is while the player isn't looking. It comes from their ID,
-- their posting and the GTA calendar, so nothing new is saved.
return function(C,venues)
    local L={}
    -- How close the player must be to run into someone, in metres.
    local REACH={work=600,regular=600,out=1500}
    local function mix(a,b) return math.floor((a*7919+b*104729+613)%99991) end
    -- Venues nearest to the posting, worked out once per site.
    local near={}
    local function local_(site)
        if near[site] then return near[site] end
        local p,list=C.sites[site],table.clone(venues)
        table.sort(list,function(a,b)
            return (a.x-p.x)^2+(a.y-p.y)^2<(b.x-p.x)^2+(b.y-p.y)^2
        end)
        near[site]=table.move(list,1,math.min(6,#list),1,{})
        return near[site]
    end
    -- Returns "home", "work", "regular" or "out", then the place.
    function L.where(uid,site,clock)
        local day,hour=math.floor(clock/86400)%7,math.floor(clock%86400/3600)
        local spots=local_(site)
        local regular=spots[mix(uid,1)%math.min(3,#spots)+1]
        local nightOwl=mix(uid,2)%4==0
        if hour<6 then
            if nightOwl and hour<3 then return "regular",regular end
            return "home"
        elseif hour<10 then
            if mix(uid,3)%3==0 then return "regular",regular end
            return "home"
        elseif hour<18 then
            return "work",C.sites[site]
        end
        -- Two nights a week belong to friends, further from the usual streets.
        local first=mix(uid,4)%7
        if day==first or day==(first+3)%7 then return "out",spots[mix(uid,5+day)%#spots+1] end
        -- Otherwise two evenings at the usual place for every one at home.
        if mix(uid,20+day)%3==0 then return "home" end
        return "regular",regular
    end
    function L.around(w,uid,site,x,y)
        local kind,p=L.where(uid,site,w.lastCalendar or w.world)
        if not p then return false end
        return (x-p.x)^2+(y-p.y)^2<=REACH[kind]^2
    end
    return L
end
