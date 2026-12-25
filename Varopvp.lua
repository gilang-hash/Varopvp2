local _,espP=createTab("ESP")
local _,visP=createTab("Visual")
local _,aimP=createTab("Aim")
local _,moveP=createTab("Move")
local _,miscP=createTab("Misc")

createToggle(espP,"ESP Player",false,function(v) S.ESP=v end)
createToggle(espP,"ESP Box",true,function(v) S.ESPBox=v end)
createToggle(espP,"ESP Name",true,function(v) S.ESPName=v end)
createToggle(espP,"ESP Distance",true,function(v) S.ESPDist=v end)
createToggle(espP,"ESP Health Bar",true,function(v) S.ESPHealth=v end)

createToggle(visP,"Fullbright",false,function(v)
    S.Fullbright=v
    Lighting.Ambient=v and Color3.fromRGB(255,255,255) or Color3.fromRGB(70,70,70)
    Lighting.OutdoorAmbient=v and Color3.fromRGB(255,255,255) or Color3.fromRGB(128,128,128)
    Lighting.Brightness=v and 2 or 1
end)
createToggle(visP,"No Fog",false,function(v) S.NoFog=v; Lighting.FogEnd=v and 100000 or 1000 end)
createToggle(visP,"FOV Changer",false,function(v) S.FOV=v; if not v and Cam then Cam.FieldOfView=70 end end)
createSlider(visP,"FOV Value",70,120,90,function(v) S.FOVVal=v; if S.FOV and Cam then Cam.FieldOfView=v end end)
createToggle(visP,"Crosshair",false,function(v) S.Crosshair=v end)

createToggle(aimP,"Silent Aim",false,function(v) S.SilentAim=v end)
createSlider(aimP,"Silent Aim FOV",10,360,120,function(v) S.SAFOV=v end)
createSlider(aimP,"Hit Chance (%)",0,100,100,function(v) S.SAChance=v end)
createToggle(aimP,"Aimbot",false,function(v) S.Aimbot=v end)
createSlider(aimP,"Aimbot Smooth",1,10,5,function(v) S.AimbotSmooth=v/10 end)

createToggle(moveP,"Speed Hack ⚠️",false,function(v)
    S.Speed=v
    if not v and LP.Character then local h=LP.Character:FindFirstChildOfClass("Humanoid"); if h then h.WalkSpeed=16 end end
end)
createSlider(moveP,"Speed Value",16,200,16,function(v) S.SpeedVal=v end)
createToggle(moveP,"Jump Power ⚠️",false,function(v)
    S.Jump=v
    if not v and LP.Character then local h=LP.Character:FindFirstChildOfClass("Humanoid"); if h then h.JumpPower=50 end end
end)
createSlider(moveP,"Jump Value",50,200,50,function(v) S.JumpVal=v end)
createToggle(moveP,"Fly ⚠️",false,function(v) S.Fly=v end)
createSlider(moveP,"Fly Speed",10,100,50,function(v) S.FlySpeed=v end)
createToggle(moveP,"Noclip ⚠️",false,function(v) S.Noclip=v end)

createToggle(miscP,"Anti AFK",false,function(v) S.AntiAFK=v end)
createBtn(miscP,"Reset Character",function() pcall(function() local h=LP.Character:FindFirstChildOfClass("Humanoid"); if h then h.Health=0 end end) end)
createBtn(miscP,"Destroy Script",function() cleanup(); SG:Destroy() end)

Tabs["ESP"].Tab.MouseButton1Click:Fire()

addC(RunService.RenderStepped:Connect(function()
    if S.ESP then
        for _,p in pairs(Players:GetPlayers()) do
            if p~=LP and p.Character then
                local hrp=p.Character:FindFirstChild("HumanoidRootPart")
                local hum=p.Character:FindFirstChildOfClass("Humanoid")
                if hrp and hum and hum.Health>0 then
                    if not ESPObj[p] then
                        local bb=Instance.new("BillboardGui")
                        bb.Size=UDim2.new(0,80,0,40); bb.AlwaysOnTop=true; bb.Adornee=hrp; bb.Parent=hrp
                        local nl=Instance.new("TextLabel"); nl.Size=UDim2.new(1,0,0.4,0); nl.BackgroundTransparency=1; nl.Text=p.Name; nl.TextColor3=S.ESPColor; nl.TextStrokeTransparency=0; nl.Font=Enum.Font.GothamBold; nl.TextSize=11; nl.Parent=bb
                        local dl=Instance.new("TextLabel"); dl.Size=UDim2.new(1,0,0.3,0); dl.Position=UDim2.new(0,0,0.4,0); dl.BackgroundTransparency=1; dl.TextColor3=Color3.fromRGB(200,200,200); dl.TextStrokeTransparency=0; dl.Font=Enum.Font.Gotham; dl.TextSize=9; dl.Parent=bb
                        ESPObj[p]={BB=bb, Name=nl, Dist=dl}
                    end
                    if ESPObj[p] then
                        if ESPObj[p].Name then ESPObj[p].Name.Visible=S.ESPName end
                        if ESPObj[p].Dist and S.ESPDist then
                            local d=(hrp.Position-Cam.CFrame.Position).Magnitude
                            ESPObj[p].Dist.Text=string.format("%.0f studs",d)
                        end
                    end
                end
            end
        end
        for pl,obj in pairs(ESPObj) do
            if not pl.Character or not pl.Character:FindFirstChild("HumanoidRootPart") then
                pcall(function() obj.BB:Destroy() end); ESPObj[pl]=nil
            end
        end
    elseif not S.ESP then
        for _,o in pairs(ESPObj) do pcall(function() o.BB:Destroy() end) end
        ESPObj={}
    end
end))

local Cross=nil
addC(RunService.RenderStepped:Connect(function()
    if S.Crosshair and not Cross then
        local cg=Instance.new("ScreenGui"); cg.Name="VaroCross"; cg.ResetOnSpawn=false; cg.Parent=CoreGui
        local c=Instance.new("Frame"); c.Size=UDim2.new(0,4,0,4); c.Position=UDim2.new(0.5,-2,0.5,-2); c.BackgroundColor3=Color3.fromRGB(255,255,255); c.BorderSizePixel=0; c.Parent=cg
        Instance.new("UICorner",c).CornerRadius=UDim.new(0,2)
        Cross=cg
    elseif not S.Crosshair and Cross then
        Cross:Destroy(); Cross=nil
    end
end))

addC(RunService.RenderStepped:Connect(function()
    if S.FOV and Cam then Cam.FieldOfView=S.FOVVal end
end))

local function getClosest()
    local c,sh=nil,S.SAFOV
    local ctr=Cam.ViewportSize/2
    for _,p in pairs(Players:GetPlayers()) do
        if p~=LP and p.Character then
            local hrp=p.Character:FindFirstChild("HumanoidRootPart")
            local hum=p.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health>0 then
                local sp,on=Cam:WorldToViewportPoint(hrp.Position)
                if on then
                    local d=(Vector2.new(sp.X,sp.Y)-ctr).Magnitude
                    if d<sh then sh=d; c=hrp end
                end
            end
        end
    end
    return c
end

addC(RunService.RenderStepped:Connect(function()
    if S.SilentAim then
        local t=getClosest()
        if t then
            local sp,on=Cam:WorldToViewportPoint(t.Position)
            if on and math.random(1,100)<=S.SAChance then
                DeltaAPI.FireHover(Vector2.new(sp.X,sp.Y))
            end
        end
    end
end))

addC(RunService.RenderStepped:Connect(function()
    if S.Aimbot then
        local t=getClosest()
        if t then
            local sp,on=Cam:WorldToViewportPoint(t.Position)
            if on then
                local target=Vector2.new(sp.X,sp.Y)
                local current=Vector2.new(Cam.ViewportSize.X/2,Cam.ViewportSize.Y/2)
                local new=current:Lerp(target,1-S.AimbotSmooth)
                DeltaAPI.FireHover(new)
            end
        end
    end
end))

addC(RunService.Heartbeat:Connect(function()
    if S.Speed and LP.Character then
        local h=LP.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed=S.SpeedVal end
    end
end))

addC(RunService.Heartbeat:Connect(function()
    if S.Jump and LP.Character then
        local h=LP.Character:FindFirstChildOfClass("Humanoid")
        if h then h.JumpPower=S.JumpVal end
    end
end))

addC(RunService.Stepped:Connect(function()
    if S.Noclip and LP.Character then
        for _,p in pairs(LP.Character:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide=false end
        end
    end
end))

local FlyBV=nil
addC(RunService.Heartbeat:Connect(function()
    if S.Fly and LP.Character then
        local hrp=LP.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            if not FlyBV then FlyBV=Instance.new("BodyVelocity"); FlyBV.MaxForce=Vector3.new(1e5,1e5,1e5); FlyBV.Velocity=Vector3.zero; FlyBV.Parent=hrp end
            local d=Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then d=d+Cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then d=d-Cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then d=d-Cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then d=d+Cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then d=d+Vector3.new(0,1,0) end
            FlyBV.Velocity=d*S.FlySpeed
        end
    else
        if FlyBV then FlyBV:Destroy(); FlyBV=nil end
    end
end))

addC(LP.Idled:Connect(function()
    if S.AntiAFK then
        pcall(function()
            local vu=game:GetService("VirtualUser")
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end)
    end
end))

notify("Varo PvP Hub","✅ Loaded v2.0 - No Key")
