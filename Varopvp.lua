--[[ VARO PVP HUB v2.0 - NO KEY (FULL) ]]
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UserInputService=game:GetService("UserInputService")
local Lighting=game:GetService("Lighting")
local Workspace=game:GetService("Workspace")
local StarterGui=game:GetService("StarterGui")
local TweenService=game:GetService("TweenService")
local CoreGui=game:GetService("CoreGui")
local LP=Players.LocalPlayer
local Cam=Workspace.CurrentCamera

local S={
    ESP=false, ESPBox=true, ESPName=true, ESPDist=true, ESPHealth=true,
    ESPColor=Color3.fromRGB(255,255,255),
    Fullbright=false, NoFog=false, FOV=false, FOVVal=90,
    Crosshair=false,
    SilentAim=false, SAFOV=120, SAChance=100,
    Aimbot=false, AimbotSmooth=0.5,
    Speed=false, SpeedVal=16,
    Jump=false, JumpVal=50,
    Fly=false, FlySpeed=50,
    Noclip=false,
    AntiAFK=false,
}

local Conn, ESPObj = {}, {}
local function addC(c) table.insert(Conn,c); return c end
local function notify(t,x) pcall(function() StarterGui:SetCore("SendNotification",{Title=t,Text=x,Duration=3}) end) end
local function cleanup()
    for _,c in pairs(Conn) do pcall(function() c:Disconnect() end) end
    Conn={}
    for _,o in pairs(ESPObj) do pcall(function() o.BB:Destroy() end) end
    ESPObj={}
end

local DeltaAPI={
    FireHover=function(p) pcall(function() if Delta and Delta.FireHover then Delta.FireHover(p) end end) end,
    FireClick=function(p) pcall(function() if Delta and Delta.FireClick then Delta.FireClick(p) end end) end,
    FireTouch=function(p,d) pcall(function() if Delta and Delta.FireTouch then Delta.FireTouch(p,d) end end) end,
}

local SG=Instance.new("ScreenGui")
SG.Name="VaroPvPHub"; SG.ResetOnSpawn=false; SG.ZIndexBehavior=Enum.ZIndexBehavior.Sibling; SG.Parent=CoreGui

local MF=Instance.new("Frame")
MF.Size=UDim2.new(0,520,0,400); MF.Position=UDim2.new(0.5,-260,0.5,-200)
MF.BackgroundColor3=Color3.fromRGB(0,0,0); MF.BorderSizePixel=0; MF.Active=true; MF.Draggable=true; MF.Parent=SG
Instance.new("UICorner",MF).CornerRadius=UDim.new(0,12)
local ms=Instance.new("UIStroke",MF); ms.Color=Color3.fromRGB(40,40,40); ms.Thickness=1.5

local HD=Instance.new("Frame")
HD.Size=UDim2.new(1,0,0,50); HD.BackgroundColor3=Color3.fromRGB(10,10,10); HD.BorderSizePixel=0; HD.Parent=MF
Instance.new("UICorner",HD).CornerRadius=UDim.new(0,12)

local LF=Instance.new("Frame"); LF.Size=UDim2.new(0,80,0,28); LF.Position=UDim2.new(0,14,0.5,-14); LF.BackgroundTransparency=1; LF.Parent=HD
local LI=Instance.new("Frame"); LI.Size=UDim2.new(0,24,0,24); LI.Position=UDim2.new(0,0,0,2); LI.BackgroundColor3=Color3.fromRGB(255,255,255); LI.BorderSizePixel=0; LI.Parent=LF
Instance.new("UICorner",LI).CornerRadius=UDim.new(0,4)
local LL=Instance.new("TextLabel"); LL.Size=UDim2.new(1,0,1,0); LL.BackgroundTransparency=1; LL.Text="Δ"; LL.TextColor3=Color3.fromRGB(0,0,0); LL.Font=Enum.Font.GothamBold; LL.TextSize=18; LL.Parent=LI
local LT=Instance.new("TextLabel"); LT.Size=UDim2.new(0,52,1,0); LT.Position=UDim2.new(0,28,0,0); LT.BackgroundTransparency=1; LT.Text="DELTA"; LT.TextColor3=Color3.fromRGB(255,255,255); LT.Font=Enum.Font.GothamBold; LT.TextSize=14; LT.TextXAlignment=Enum.TextXAlignment.Left; LT.Parent=LF

local GL=Instance.new("TextLabel"); GL.Size=UDim2.new(0,180,0,20); GL.Position=UDim2.new(0.5,-90,0,8); GL.BackgroundTransparency=1; GL.Text="⚔️ VARO PVP"; GL.TextColor3=Color3.fromRGB(255,255,255); GL.Font=Enum.Font.GothamBold; GL.TextSize=13; GL.TextXAlignment=Enum.TextXAlignment.Center; GL.Parent=HD
local GTL=Instance.new("TextLabel"); GTL.Size=UDim2.new(0,180,0,16); GTL.Position=UDim2.new(0.5,-90,0,26); GTL.BackgroundTransparency=1; GTL.Text="v2.0 | No Key | Delta"; GTL.TextColor3=Color3.fromRGB(120,120,120); GTL.Font=Enum.Font.Gotham; GTL.TextSize=9; GTL.TextXAlignment=Enum.TextXAlignment.Center; GTL.Parent=HD

local CB=Instance.new("TextButton"); CB.Size=UDim2.new(0,30,0,30); CB.Position=UDim2.new(1,-38,0.5,-15); CB.BackgroundColor3=Color3.fromRGB(30,30,30); CB.BorderSizePixel=0; CB.Text="×"; CB.TextColor3=Color3.fromRGB(255,255,255); CB.TextSize=18; CB.Font=Enum.Font.GothamBold; CB.Parent=HD
Instance.new("UICorner",CB).CornerRadius=UDim.new(0,6)
CB.MouseButton1Click:Connect(function() SG.Enabled=false end)

local TB=Instance.new("Frame"); TB.Size=UDim2.new(0,105,1,-70); TB.Position=UDim2.new(0,0,0,50); TB.BackgroundColor3=Color3.fromRGB(5,5,5); TB.BorderSizePixel=0; TB.Parent=MF
local TL=Instance.new("UIListLayout"); TL.Padding=UDim.new(0,4); TL.HorizontalAlignment=Enum.HorizontalAlignment.Center; TL.SortOrder=Enum.SortOrder.LayoutOrder; TL.Parent=TB
local TP=Instance.new("UIPadding"); TP.PaddingTop=UDim.new(0,8); TP.Parent=TB

local CA=Instance.new("Frame"); CA.Size=UDim2.new(1,-105,1,-70); CA.Position=UDim2.new(0,105,0,50); CA.BackgroundColor3=Color3.fromRGB(0,0,0); CA.BorderSizePixel=0; CA.Parent=MF
local CS=Instance.new("ScrollingFrame"); CS.Size=UDim2.new(1,-10,1,-10); CS.Position=UDim2.new(0,5,0,5); CS.BackgroundTransparency=1; CS.BorderSizePixel=0; CS.ScrollBarThickness=4; CS.ScrollBarImageColor3=Color3.fromRGB(255,255,255); CS.CanvasSize=UDim2.new(0,0,0,0); CS.AutomaticCanvasSize=Enum.AutomaticSize.Y; CS.Parent=CA
local CL=Instance.new("UIListLayout"); CL.Padding=UDim.new(0,6); CL.SortOrder=Enum.SortOrder.LayoutOrder; CL.Parent=CS
local CP=Instance.new("UIPadding"); CP.PaddingLeft=UDim.new(0,5); CP.PaddingTop=UDim.new(0,5); CP.Parent=CS

local SB=Instance.new("Frame"); SB.Size=UDim2.new(1,0,0,20); SB.Position=UDim2.new(0,0,1,-20); SB.BackgroundColor3=Color3.fromRGB(10,10,10); SB.BorderSizePixel=0; SB.Parent=MF
local ST=Instance.new("TextLabel"); ST.Size=UDim2.new(1,-10,1,0); ST.Position=UDim2.new(0,5,0,0); ST.BackgroundTransparency=1; ST.Text="Varo PvP Hub v2.0 | No Key | Delta"; ST.TextColor3=Color3.fromRGB(150,150,150); ST.Font=Enum.Font.Gotham; ST.TextSize=10; ST.TextXAlignment=Enum.TextXAlignment.Left; ST.Parent=SB

local Tabs={}
local function createTab(n)
    local t=Instance.new("TextButton"); t.Size=UDim2.new(1,-16,0,32); t.BackgroundColor3=Color3.fromRGB(20,20,20); t.BorderSizePixel=0; t.Text=n; t.TextColor3=Color3.fromRGB(200,200,200); t.Font=Enum.Font.GothamMedium; t.TextSize=11; t.Parent=TB
    Instance.new("UICorner",t).CornerRadius=UDim.new(0,6)
    local p=Instance.new("Frame"); p.Size=UDim2.new(1,0,1,0); p.BackgroundTransparency=1; p.Visible=false; p.Parent=CS
    local l=Instance.new("UIListLayout"); l.Padding=UDim.new(0,6); l.SortOrder=Enum.SortOrder.LayoutOrder; l.Parent=p
    Tabs[n]={Tab=t,Page=p}
    t.MouseButton1Click:Connect(function()
        for _,d in pairs(Tabs) do d.Page.Visible=false; d.Tab.BackgroundColor3=Color3.fromRGB(20,20,20); d.Tab.TextColor3=Color3.fromRGB(200,200,200) end
        p.Visible=true; t.BackgroundColor3=Color3.fromRGB(255,255,255); t.TextColor3=Color3.fromRGB(0,0,0)
    end)
    return t,p
end

local function createToggle(p,n,def,cb)
    local f=Instance.new("Frame"); f.Size=UDim2.new(1,-10,0,38); f.BackgroundColor3=Color3.fromRGB(15,15,15); f.BorderSizePixel=0; f.Parent=p
    Instance.new("UICorner",f).CornerRadius=UDim.new(0,6)
    local l=Instance.new("TextLabel"); l.Size=UDim2.new(1,-70,1,0); l.Position=UDim2.new(0,10,0,0); l.BackgroundTransparency=1; l.Text=n; l.TextColor3=Color3.fromRGB(255,255,255); l.Font=Enum.Font.Gotham; l.TextSize=12; l.TextXAlignment=Enum.TextXAlignment.Left; l.Parent=f
    local t=Instance.new("TextButton"); t.Size=UDim2.new(0,42,0,20); t.Position=UDim2.new(1,-52,0.5,-10); t.BackgroundColor3=def and Color3.fromRGB(255,255,255) or Color3.fromRGB(40,40,40); t.BorderSizePixel=0; t.Text=""; t.Parent=f
    Instance.new("UICorner",t).CornerRadius=UDim.new(0,10)
    local k=Instance.new("Frame"); k.Size=UDim2.new(0,16,0,16); k.Position=def and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8); k.BackgroundColor3=def and Color3.fromRGB(0,0,0) or Color3.fromRGB(255,255,255); k.BorderSizePixel=0; k.Parent=t
    Instance.new("UICorner",k).CornerRadius=UDim.new(0,8)
    local st=def
    local function up()
        TweenService:Create(t,TweenInfo.new(0.2),{BackgroundColor3=st and Color3.fromRGB(255,255,255) or Color3.fromRGB(40,40,40)}):Play()
        TweenService:Create(k,TweenInfo.new(0.2),{Position=st and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8),BackgroundColor3=st and Color3.fromRGB(0,0,0) or Color3.fromRGB(255,255,255)}):Play()
    end
    local function toggleFunc() st=not st; up(); cb(st) end
    t.MouseButton1Click:Connect(toggleFunc)
    t.InputBegan:Connect(function(inp) if inp.UserInputType==Enum.UserInputType.Touch then toggleFunc() end end)
end

local function createSlider(p,n,mn,mx,def,cb)
    local f=Instance.new("Frame"); f.Size=UDim2.new(1,-10,0,52); f.BackgroundColor3=Color3.fromRGB(15,15,15); f.BorderSizePixel=0; f.Parent=p
    Instance.new("UICorner",f).CornerRadius=UDim.new(0,6)
    local l=Instance.new("TextLabel"); l.Size=UDim2.new(1,-20,0,18); l.Position=UDim2.new(0,10,0,5); l.BackgroundTransparency=1; l.Text=n..": "..tostring(def); l.TextColor3=Color3.fromRGB(255,255,255); l.Font=Enum.Font.Gotham; l.TextSize=11; l.TextXAlignment=Enum.TextXAlignment.Left; l.Parent=f
    local tr=Instance.new("Frame"); tr.Size=UDim2.new(1,-20,0,5); tr.Position=UDim2.new(0,10,0,32); tr.BackgroundColor3=Color3.fromRGB(40,40,40); tr.BorderSizePixel=0; tr.Parent=f
    Instance.new("UICorner",tr).CornerRadius=UDim.new(0,3)
    local fl=Instance.new("Frame"); fl.Size=UDim2.new((def-mn)/(mx-mn),0,1,0); fl.BackgroundColor3=Color3.fromRGB(255,255,255); fl.BorderSizePixel=0; fl.Parent=tr
    Instance.new("UICorner",fl).CornerRadius=UDim.new(0,3)
    local dr=false
    local function updateSlider(posX)
        local pos=math.clamp((posX-tr.AbsolutePosition.X)/tr.AbsoluteSize.X,0,1)
        local v=math.floor(mn+(mx-mn)*pos)
        fl.Size=UDim2.new(pos,0,1,0); l.Text=n..": "..tostring(v); cb(v)
    end
    tr.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dr=true; updateSlider(i.Position.X) end end)
    UserInputService.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dr=false end end)
    UserInputService.InputChanged:Connect(function(i)
        if dr and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then updateSlider(i.Position.X) end
    end)
end

local function createBtn(p,n,cb)
    local b=Instance.new("TextButton"); b.Size=UDim2.new(1,-10,0,32); b.BackgroundColor3=Color3.fromRGB(20,20,20); b.BorderSizePixel=0; b.Text=n; b.TextColor3=Color3.fromRGB(255,255,255); b.Font=Enum.Font.GothamMedium; b.TextSize=11; b.Parent=p
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
    b.MouseButton1Click:Connect(cb)
end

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
