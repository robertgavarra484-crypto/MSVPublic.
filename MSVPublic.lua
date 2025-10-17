-- Compressed MSVPublic.lua
local Players, VirtualUser = game:GetService("Players"), game:GetService("VirtualUser")
Players.LocalPlayer.Idled:Connect(function() VirtualUser:Button2Down(Vector2.new(0,0),workspace.CurrentCamera.CFrame); task.wait(1); VirtualUser:Button2Up(Vector2.new(0,0),workspace.CurrentCamera.CFrame); print("Anti-AFK: Prevented kick") end)
print("Anti-AFK ativado!")
local library = loadstring(game:HttpGet("https://raw.githubusercontent.com/memejames/elerium-v2-ui-library/main/Library", true))()
local window = library:AddWindow("MSV PUBLIC SCRIPT",{main_color = Color3.fromRGB(0,0,255), min_size = Vector2.new(700,600), can_resize = true})
local AutoFarm = window:AddTab("Farm Op")
getgenv()._AutoRepFarmEnabled = false
AutoFarm:AddSwitch("Strength Op (Use it if your minimum ping is 250 ms)", function(s) getgenv()._AutoRepFarmEnabled = s; warn("[Auto Rep Farm] Estado cambiado a:", s and "ON" or "OFF") end)
local ReplicatedStorage, Stats, LocalPlayer = game:GetService("ReplicatedStorage"), game:GetService("Stats"), Players.LocalPlayer
local PET_NAME, ROCK_NAME, PROTEIN_EGG_NAME = "Swift Samurai","Rock5M","ProteinEgg"
local PROTEIN_EGG_INTERVAL, REPS_PER_CYCLE, REP_DELAY, ROCK_INTERVAL = 30*60,10,0.01,5
local MAX_PING, MIN_PING = 450,250
local HumanoidRootPart, lastProteinEggTime, lastRockTime
local function getPing() local ok,p=pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end) return ok and p or 999 end
local function updateCharacterRefs() local c=LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait() HumanoidRootPart=c:WaitForChild("HumanoidRootPart",5) end
local function equipPet() local pf=LocalPlayer:FindFirstChild("petsFolder") if pf and pf:FindFirstChild("Unique") then for _,pet in pairs(pf.Unique:GetChildren()) do if pet.Name==PET_NAME then ReplicatedStorage.rEvents.equipPetEvent:FireServer("equipPet",pet); break end end end end
local function eatProteinEgg() if LocalPlayer:FindFirstChild("Backpack") then for _,i in pairs(LocalPlayer.Backpack:GetChildren()) do if i.Name==PROTEIN_EGG_NAME then ReplicatedStorage.rEvents.eatEvent:FireServer("eat",i); break end end end end
local function hitRock() local rock=workspace:FindFirstChild(ROCK_NAME) if rock and HumanoidRootPart then HumanoidRootPart.CFrame=rock.CFrame*CFrame.new(0,0,-5); ReplicatedStorage.rEvents.hitEvent:FireServer("hit",rock) end end
task.spawn(function()
    updateCharacterRefs(); equipPet(); lastProteinEggTime=tick(); lastRockTime=tick()
    local paused=false
    while true do
        if getgenv()._AutoRepFarmEnabled then
            local ping = getPing()
            if ping>MAX_PING and not paused then warn("[Auto Rep Farm] Ping alto ("..math.floor(ping).."ms), pausando farmeo..."); paused=true end
            if ping<=MIN_PING and paused then warn("[Auto Rep Farm] Ping bajo ("..math.floor(ping).."ms), reanudando farmeo..."); paused=false end
            if not paused then
                if LocalPlayer:FindFirstChild("muscleEvent") then for i=1,REPS_PER_CYCLE do LocalPlayer.muscleEvent:FireServer("rep") end end
                if tick()-lastProteinEggTime>=PROTEIN_EGG_INTERVAL then eatProteinEgg(); lastProteinEggTime=tick() end
                if tick()-lastRockTime>=ROCK_INTERVAL then hitRock(); lastRockTime=tick() end
            end
        end
        task.wait(REP_DELAY)
    end
end)
getgenv()._AutoRepFarmEnabled = false
AutoFarm:AddSwitch("Strength Op (Use it if your minimum ping is less than 150 ms)", function(s) getgenv()._AutoRepFarmEnabled = s; warn("[Auto Rep Farm] Estado cambiado a:", s and "ON" or "OFF") end)
-- auto eat egg
local autoEatEnabled = false
local function autoEat() local p = Players.LocalPlayer; local bp = p:WaitForChild("Backpack"); local egg=bp:FindFirstChild("Protein Egg") if egg then egg.Parent = p.Character or p.CharacterAdded:Wait(); pcall(function() egg:Activate() end) end end
task.spawn(function() while true do if autoEatEnabled then autoEat(); task.wait(1800) else task.wait(1) end end end)
AutoFarm:AddSwitch("Auto Eat Egg 30 Minuts", function(s) autoEatEnabled = s end)
-- spin wheel
AutoFarm:AddSwitch("Spin Fortune Wheel", function(s)
    _G.AutoSpinWheel = s
    if s then spawn(function() while _G.AutoSpinWheel and task.wait(0.1) do
        ReplicatedStorage.rEvents.openFortuneWheelRemote:InvokeServer("openFortuneWheel", ReplicatedStorage.fortuneWheelChances["Fortune Wheel"])
    end end) end
end)
AutoFarm:AddSwitch("Hide All Frames", function(b)
    local rs = ReplicatedStorage for _,o in pairs(rs:GetChildren()) do if o.Name:match("Frame$") then o.Visible = not b end end
end)
AutoFarm:AddButton("Anti Lag", function()
    for _,v in pairs(game:GetDescendants()) do if v:IsA("ParticleEmitter") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then v.Enabled=false end end
    local l=game:GetService("Lighting"); l.GlobalShadows=false; l.FogEnd=9e9; l.Brightness=0
    settings().Rendering.QualityLevel=1
    for _,v in pairs(game:GetDescendants()) do
        if v:IsA("Decal") or v:IsA("Texture") then v.Transparency=1
        elseif v:IsA("BasePart") and not v:IsA("MeshPart") then v.Material=Enum.Material.SmoothPlastic; if not (v.Parent:FindFirstChild("Humanoid") or v.Parent.Parent:FindFirstChild("Humanoid")) then v.Reflectance=0 end
        end
    end
    for _,v in pairs(l:GetChildren()) do if v:IsA("BlurEffect") or v:IsA("SunRaysEffect") or v:IsA("ColorCorrectionEffect") or v:IsA("BloomEffect") or v:IsA("DepthOfFieldEffect") then v.Enabled=false end end
    game:GetService("StarterGui"):SetCore("SendNotification",{Title="anti lag activado",Text="Full optimization applied!",Duration=5})
end)
AutoFarm:AddButton("Full Optimization", function()
    local p=Players.LocalPlayer; local pg=p:WaitForChild("PlayerGui"); local l=game:GetService("Lighting")
    for _,g in pairs(pg:GetChildren()) do if g:IsA("ScreenGui") then g:Destroy() end end
    local function dark()
        for _,v in pairs(l:GetChildren()) do if v:IsA("Sky") then v:Destroy() end end
        local s=Instance.new("Sky"); s.Name="DarkSky"; s.SkyboxBk="rbxassetid://0"; s.SkyboxDn="rbxassetid://0"; s.SkyboxFt="rbxassetid://0"; s.SkyboxLf="rbxassetid://0"; s.SkyboxRt="rbxassetid://0"; s.SkyboxUp="rbxassetid://0"; s.Parent=l
        l.Brightness=0; l.ClockTime=0; l.TimeOfDay="00:00:00"; l.OutdoorAmbient=Color3.new(0,0,0); l.Ambient=Color3.new(0,0,0); l.FogColor=Color3.new(0,0,0); l.FogEnd=100
        task.spawn(function() while true do task.wait(5) if not l:FindFirstChild("DarkSky") then s:Clone().Parent=l end l.Brightness=0; l.ClockTime=0; l.OutdoorAmbient=Color3.new(0,0,0); l.Ambient=Color3.new(0,0,0); l.FogColor=Color3.new(0,0,0); l.FogEnd=100 end end)
    end
    local function remP() for _,o in pairs(workspace:GetDescendants()) do if o:IsA("ParticleEmitter") then o:Destroy() end end end
    local function remL() for _,o in pairs(workspace:GetDescendants()) do if o:IsA("PointLight") or o:IsA("SpotLight") or o:IsA("SurfaceLight") then o:Destroy() end end end
    remP(); remL(); dark()
end)
AutoFarm:AddButton("Equip Swift Samurai", function()
    local p=Players.LocalPlayer; local rs=ReplicatedStorage
    local pf = p:FindFirstChild("petsFolder"); if not pf then return end
    for _,f in pairs(pf:GetChildren()) do if f:IsA("Folder") then for _,pet in pairs(f:GetChildren()) do rs.rEvents.equipPetEvent:FireServer("unequipPet",pet) end end end
    task.wait(0.1)
    local eq=0; local m=8
    for _,f in pairs(pf:GetChildren()) do if f:IsA("Folder") then for _,pet in pairs(f:GetChildren()) do if pet.Name==PET_NAME then rs.rEvents.equipPetEvent:FireServer("equipPet",pet); eq=eq+1; if eq>=m then return end end end end end
    print("Se equiparon "..eq.." Swift Samurai")
end)
AutoFarm:AddButton("Jungle Squat", function() local p=Players.LocalPlayer local c=p.Character or p.CharacterAdded:Wait() local hr=c:WaitForChild("HumanoidRootPart") hr.CFrame=CFrame.new(-8371.4336,6.7981,2858.8853); task.wait(0.2) local vim=game:GetService("VirtualInputManager") vim:SendKeyEvent(true,Enum.KeyCode.E,false,game); task.wait(0.05); vim:SendKeyEvent(false,Enum.KeyCode.E,false,game) end)
AutoFarm:AddButton("Jungle lift", function() local p=Players.LocalPlayer local c=p.Character or p.CharacterAdded:Wait() local hr=c:WaitForChild("HumanoidRootPart") hr.CFrame=CFrame.new(-8652.8672,29.2667,2089.2617); task.wait(0.2) local vim=game:GetService("VirtualInputManager") vim:SendKeyEvent(true,Enum.KeyCode.E,false,game); task.wait(0.05); vim:SendKeyEvent(false,Enum.KeyCode.E,false,game) end)
AutoFarm:AddLabel("Rebiths Gained").TextSize = 23
local fs = AutoFarm:AddFolder("Fast Rebirths Functions")
local rs = LocalPlayer:WaitForChild("leaderstats"); local reb = rs:WaitForChild("Rebirths")
local t0 = tick(); local initial = reb.Value
task.spawn(function() while true do local e=tick()-t0; local d=math.floor(e/86400); local h=math.floor((e%86400)/3600); local m=math.floor((e%3600)/60); local s=math.floor(e%60); fs:AddLabel("").Text = string.format("%dd %dh %dm %ds",d,h,m,s); task.wait(1) end end)
local function upd() local c=reb.Value; fs:AddLabel("").Text = "Rebirths: "..c; fs:AddLabel("").Text = "Rebirths Gained: "..(c-initial) end
reb.Changed:Connect(upd); upd()
getgenv().AutoFarming = false
local FarmPet, RebirthPet = "Swift Samurai","Tribal Overlord"
local function equipByName(n) local pf=LocalPlayer:FindFirstChild("petsFolder") if not pf then return end for _,f in pairs(pf:GetChildren()) do if f:IsA("Folder") then for _,pet in pairs(f:GetChildren()) do if pet.Name==n then ReplicatedStorage.rEvents.equipPetEvent:FireServer("equipPet",pet) end end end end end
local function unequipAll() local pf=LocalPlayer:FindFirstChild("petsFolder") if not pf then return end for _,f in pairs(pf:GetChildren()) do if f:IsA("Folder") then for _,pet in pairs(f:GetChildren()) do ReplicatedStorage.rEvents.equipPetEvent:FireServer("unequipPet",pet) end end end task.wait(0.1) end
local function getGolden() local ult=LocalPlayer:FindFirstChild("ultimatesFolder") if ult and ult:FindFirstChild("Golden Rebirth") then return ult["Golden Rebirth"].Value end return 0 end
local function neededStr() local rb = LocalPlayer.leaderstats.Rebirths.Value; local base = 10000 + (5000*rb); local g = getGolden() if g>=1 and g<=5 then base = base * (1 - g*0.1) end return math.floor(base) end
fs:AddSwitch("Fast Rebirth", function(s)
    getgenv().AutoFarming = s
    if s then
        warn("⚡ AutoFarming ACTIVADO")
        task.spawn(function()
            while getgenv().AutoFarming do
                local req = neededStr()
                print("Necesario para renacer:", req)
                unequipAll(); equipByName(FarmPet)
                while LocalPlayer.leaderstats.Strength.Value < req and getgenv().AutoFarming do
                    for _=1,10 do LocalPlayer.muscleEvent:FireServer("rep") end
                    task.wait(0.5)
                end
                if not getgenv().AutoFarming then break end
                unequipAll(); equipByName(RebirthPet)
                ReplicatedStorage.rEvents.rebirthEvent:InvokeServer("rebirth")
                task.wait(1)
            end
        end)
    end
end)
