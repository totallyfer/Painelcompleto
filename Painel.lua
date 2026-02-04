local _={}
local __=function(...)return string.char(...)end
local ___=table.concat

local g=game
local gs=g.GetService

local Players=gs(g,"Players")
local RunService=gs(g,"RunService")
local Workspace=gs(g,"Workspace")
local RS=gs(g,"ReplicatedStorage")

local FootId=___({114,98,120,97,115,115,101,116,105,100,58,47,47,56,57,55,52,54,57,51,56,54,50,51,50,48,55})
local JumpId=___({114,98,120,97,115,115,101,116,105,100,58,47,47,55,54,54,57,51,51,55,50,51,48,55,57,53,56})

-- sons
local function ApplySounds(c)
	local r=c:FindFirstChild("HumanoidRootPart")
	if not r then return end
	for _,s in ipairs(r:GetChildren()) do
		if s:IsA("Sound") then
			if s.Name=="Running" then
				s.SoundId=FootId
				s.Volume=0.3
			elseif s.Name=="Jumping" then
				s.SoundId=JumpId
				s.Volume=0.3
			end
		end
	end
end

for _,v in ipairs(Workspace:GetChildren()) do
	if v:IsA("Model") and v:FindFirstChild("HumanoidRootPart") then
		ApplySounds(v)
	end
end

Workspace.ChildAdded:Connect(function(c)
	task.wait(1)
	ApplySounds(c)
end)

-- GUI
local LP=Players.LocalPlayer
local Gui=Instance.new("ScreenGui",LP:WaitForChild("PlayerGui"))
Gui.Name="FTF_MASTER_GUI"
Gui.ResetOnSpawn=false

local ESP_ON=false
local Objects={}

local function AddESP(o,c)
	if o:FindFirstChild("ESP_HIGHLIGHT") then return end
	local h=Instance.new("Highlight")
	h.Name="ESP_HIGHLIGHT"
	h.FillColor=c
	h.OutlineColor=c
	h.FillTransparency=0.6
	h.OutlineTransparency=0.1
	h.Parent=o
	table.insert(Objects,o)
end

local function EnableESP()
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=LP and p.Character then
			AddESP(p.Character,Color3.fromRGB(255,0,0))
		end
	end
	for _,m in ipairs(Workspace:GetDescendants()) do
		if m:IsA("Model") then
			local n=m.Name:lower()
			if n:find("door") or n:find("exit") then
				AddESP(m,Color3.fromRGB(255,220,0))
			end
		end
	end
end

local function DisableESP()
	for _,o in ipairs(Objects) do
		if o:FindFirstChild("ESP_HIGHLIGHT") then
			o.ESP_HIGHLIGHT:Destroy()
		end
	end
	Objects={}
end

-- ===== PC PROGRESS =====
local function ProgressColor(p)
	if p>=1 then return Color3.fromRGB(0,255,0) end
	if p<0.5 then
		return Color3.fromRGB(255,255*p*2,255*p*2)
	else
		return Color3.fromRGB(255,255-((p-0.5)*2*255),0)
	end
end

local function SetupPC(pc)
	if pc:FindFirstChild("ProgressBar") then return end

	local g2=Instance.new("BillboardGui",pc)
	g2.Name="ProgressBar"
	g2.Size=UDim2.new(0,160,0,16)
	g2.StudsOffset=Vector3.new(0,2.6,0)
	g2.AlwaysOnTop=true
	g2.Enabled=ESP_ON

	local bg=Instance.new("Frame",g2)
	bg.Size=UDim2.new(1,0,1,0)
	bg.BackgroundColor3=Color3.fromRGB(0,0,0)

	local bar=Instance.new("Frame",bg)
	bar.Size=UDim2.new(0,0,1,0)

	local txt=Instance.new("TextLabel",bg)
	txt.Size=UDim2.new(1,0,1,0)
	txt.BackgroundTransparency=1
	txt.TextScaled=true
	txt.Font=Enum.Font.SciFi
	txt.TextColor3=Color3.new(1,1,1)

	local hl=Instance.new("Highlight",pc)
	hl.Name="ComputerHighlight"
	hl.Enabled=ESP_ON

	local save=0
	RunService.Heartbeat:Connect(function()
		if not ESP_ON then return end
		local hi=0
		for _,p in ipairs(pc:GetChildren()) do
			if p:IsA("BasePart") and p.Name:match("ComputerTrigger") then
				for _,t in ipairs(p:GetTouchingParts()) do
					local pl=Players:GetPlayerFromCharacter(t.Parent)
					if pl then
						local m=pl:FindFirstChild("TempPlayerStatsModule")
						if m and not m.Ragdoll.Value then
							hi=math.max(hi,m.ActionProgress.Value)
						end
					end
				end
			end
		end
		save=math.max(save,hi)
		bar.Size=UDim2.new(save,0,1,0)
		bar.BackgroundColor3=ProgressColor(save)
		if save>=1 then
			txt.Text="COMPLETED"
			hl.FillColor=Color3.fromRGB(0,255,0)
		else
			txt.Text=math.floor(save*100).."%"
		end
	end)
end

task.spawn(function()
	local last
	while true do
		local cur=tostring(RS.CurrentMap.Value)
		if cur~=last then
			last=cur
			local map=Workspace:FindFirstChild(cur)
			if map then
				for _,o in ipairs(map:GetChildren()) do
					if o.Name=="ComputerTable" then
						SetupPC(o)
					end
				end
			end
		end
		task.wait(1)
	end
end)

-- botão
local Btn=Instance.new("TextButton",Gui)
Btn.Size=UDim2.new(0,120,0,60)
Btn.Position=UDim2.new(0,10,0,10)
Btn.BackgroundColor3=Color3.fromRGB(25,25,25)
Btn.BorderSizePixel=0
Btn.Text="OFF"
Btn.TextScaled=true
Btn.Font=Enum.Font.GothamBold
Btn.TextColor3=Color3.fromRGB(255,80,80)

Btn.MouseButton1Click:Connect(function()
	ESP_ON=not ESP_ON
	if ESP_ON then
		Btn.Text="ON"
		Btn.TextColor3=Color3.fromRGB(80,255,80)
		EnableESP()
	else
		Btn.Text="OFF"
		Btn.TextColor3=Color3.fromRGB(255,80,80)
		DisableESP()
	end

	for _,d in ipairs(Workspace:GetDescendants()) do
		if d:IsA("BillboardGui") and d.Name=="ProgressBar" then
			d.Enabled=ESP_ON
		elseif d:IsA("Highlight") and d.Name=="ComputerHighlight" then
			d.Enabled=ESP_ON
		end
	end
end)

print("✔ SCRIPT OFUSCADO COM PC PROGRESS FUNCIONANDO")
