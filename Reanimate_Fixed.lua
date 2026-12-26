--- yo bro little bit Fix idk if work or not
--- if doesn't work Try Method = 0 or Method = 2 in the settings, idk

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")

local Brand = {
	Title = "Reanimator",
	Link = "discord.gg/empgqd5qpq",
	Owner = "DuaKNo",
	Text = "By DuaKNo",
	Duration = 4,
}

local function announce()
	local userId = 0
	pcall(function()
		userId = Players:GetUserIdFromNameAsync(Brand.Owner)
	end)

	local iconUrl = ""
	if userId ~= 0 then
		iconUrl = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", userId)
	end

	local copyHandler = Instance.new("BindableFunction")
	copyHandler.OnInvoke = function(answer)
		if answer == "Copy link" and setclipboard then
			pcall(setclipboard, Brand.Link)
		end
	end

	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = Brand.Title,
			Text = Brand.Text,
			Icon = iconUrl,
			Duration = Brand.Duration,
			Button1 = "Copy link",
			Callback = copyHandler,
		})
	end)
end

task.spawn(announce)

local runOk, runErr = pcall(function()

local Settings = {
	NoclipEverything = false,
	MaxSimRadius = false,
	StripRagdoll = true,
	UseAnimateScript = true,
	MuteCharScripts = true,
	HatCollisions = false,
	LimbPhysicsState = true,
	CarryTools = false,
	HatLock = true,
	BodyLock = true,
	SnapDistance = 2,
	HideHealthBar = true,
	RemoveOldHumanoid = false,
	RemoveOldHead = false,
	RespawnDelay = math.max(Players.RespawnTime, 1) + 0.5,
	Method = 3,
	AlignMode = 2,
}

local player = Players.LocalPlayer
local stepSignal = RunService.Stepped
local beatSignal = RunService.Heartbeat
local frameSignal = RunService.RenderStepped
local zeroVector = Vector3.zero
local huge = math.huge
local forceLockUntil = 0

local char = player.Character
if not char then
	local waited = 0
	while not player.Character and waited < 10 do
		task.wait(0.25)
		waited += 0.25
	end
	char = player.Character
end
if char and not char:FindFirstChildOfClass("Humanoid") then
	char:WaitForChild("Humanoid", 5)
end

if not (char and char.Parent) then
	return
end


do
	local waited = 0
	while waited < 10 do
		local loaded = true
		pcall(function()
			loaded = player:HasAppearanceLoaded()
		end)
		if loaded then
			break
		end
		task.wait(0.25)
		waited += 0.25
	end
	if char and char.Parent then
		for _, acc in pairs(char:GetChildren()) do
			if acc:IsA("Accessory") then
				acc:WaitForChild("Handle", 5)
			end
		end
	end
	if not (char and char.Parent) then
		char = player.Character
	end
	if not (char and char.Parent) then
		return
	end
end

char.Destroying:Connect(function()
	char = nil
end)

local function findChildOf(parent, childName, className)
	if typeof(parent) ~= "Instance" then
		return nil
	end
	for _, child in pairs(parent:GetChildren()) do
		if child.Name == childName and child:IsA(className) then
			return child
		end
	end
	return nil
end

local function defaultNetless(velocity)
	if velocity.Magnitude > 1 then
		return velocity.Unit * 25.05
	end
	return Vector3.new(0, 0.05, 0)
end

local netlessFn = defaultNetless
if type(getNetlessVelocity) == "function" then
	netlessFn = getNetlessVelocity
end

local function makeAttachment(part, label)
	local att = Instance.new("Attachment", part)
	att.Orientation = zeroVector
	att.Position = zeroVector
	att.Name = label .. part.Name
	return att
end

local function makePositionAlign(host, from, to, label, rigid)
	local pos = Instance.new("AlignPosition", host)
	pos.ApplyAtCenterOfMass = false
	pos.MaxForce = huge
	pos.MaxVelocity = huge
	pos.ReactionForceEnabled = false
	pos.Responsiveness = 200
	pos.Attachment1 = to
	pos.Attachment0 = from
	pos.Name = label
	pos.RigidityEnabled = rigid
	return pos
end

local function bindParts(source, target)
	source.CustomPhysicalProperties = PhysicalProperties.new(0, 0, 0, 0, 0)

	local fromAtt = makeAttachment(source, "att0_")
	local toAtt = makeAttachment(target, "att1_")

	local mode = Settings.AlignMode

	if mode == 1 or mode == 2 then
		makePositionAlign(fromAtt, fromAtt, toAtt, "AlignPositionRtrue", true)
	end

	if mode == 2 or mode == 3 then
		makePositionAlign(fromAtt, fromAtt, toAtt, "AlignPositionRfalse", false)
	end

	local rot = Instance.new("AlignOrientation", fromAtt)
	rot.MaxAngularVelocity = huge
	rot.MaxTorque = huge
	rot.PrimaryAxisOnly = false
	rot.ReactionTorqueEnabled = false
	rot.Responsiveness = 200
	rot.Attachment1 = toAtt
	rot.Attachment0 = fromAtt
	rot.RigidityEnabled = false

	local isHat = source.Parent and source.Parent:IsA("Accessory")
	local savedVelocity = zeroVector
	local stepLink = stepSignal:Connect(function()
		if source then
			source.Velocity = savedVelocity
			if isHat then
				source.AssemblyAngularVelocity = zeroVector
			end
		end
	end)
	local beatLink = beatSignal:Connect(function()
		if source then
			savedVelocity = source.Velocity
			if isHat and savedVelocity.Magnitude > 50 then
				savedVelocity = savedVelocity.Unit * 50
			end
			source.Velocity = netlessFn(savedVelocity)
			if isHat then
				source.AssemblyAngularVelocity = zeroVector
			end
		end
	end)

	local lockLinks = {}
	local function shouldLockNow()
		if os.clock() < forceLockUntil then
			return true
		end
		if isHat then
			return Settings.HatLock
		end
		return Settings.BodyLock
	end

	local function lock()
		if source and source.Parent and target and target.Parent then
			if shouldLockNow() then
				source.CFrame = target.CFrame
				if isHat then
					source.AssemblyAngularVelocity = zeroVector
				end
			end
		else
			for _, link in pairs(lockLinks) do
				link:Disconnect()
			end
		end
	end
	table.insert(lockLinks, stepSignal:Connect(lock))
	table.insert(lockLinks, beatSignal:Connect(lock))
	table.insert(lockLinks, frameSignal:Connect(lock))

	table.insert(lockLinks, beatSignal:Connect(function()
		if source and source.Parent and target and target.Parent then
			if (source.Position - target.Position).Magnitude > Settings.SnapDistance then
				source.CFrame = target.CFrame
				source.AssemblyLinearVelocity = zeroVector
				source.AssemblyAngularVelocity = zeroVector
			end
		end
	end))

	source.Destroying:Connect(function()
		source = nil
		stepLink:Disconnect()
		beatLink:Disconnect()
		for _, link in pairs(lockLinks) do
			link:Disconnect()
		end
	end)
end

local function requestRespawn()
	local camFrame = Workspace.CurrentCamera.CFrame
	local current = player.Character
	player.Character = nil
	player.Character = current
	local link = nil
	link = Workspace.CurrentCamera.Changed:Connect(function(property)
		if property ~= "Parent" and property ~= "CFrame" then
			return
		end
		Workspace.CurrentCamera.CFrame = camFrame
		link:Disconnect()
	end)
end

local method = Settings.Method
local removeHumanoid = method == 4 or method == 5
local snapJoints = method == 0 or method == 4
local blockRespawn = method == 0 or method == 2 or method == 3

local hatCollide = Settings.HatCollisions and method == 0
local carryTools = Settings.CarryTools and findChildOf(player, "Backpack", "Backpack")
local useAnimate = Settings.UseAnimateScript
local loadDelay = Settings.RespawnDelay

local env = getfenv()
local setHidden = env.sethiddenproperty or env.set_hidden_property or env.set_hidden_prop or env.sethiddenprop
local setSimRadius = env.setsimulationradius or env.set_simulation_radius or env.set_sim_radius or env.setsimradius or env.set_simulation_rad or env.setsimulationrad
local isOwner = env.isnetworkowner

local SIM_RADIUS = 1000000000

local function applySimulation()
	if setHidden then
		pcall(setHidden, player, "SimulationRadius", SIM_RADIUS)
		pcall(setHidden, player, "MaximumSimulationRadius", SIM_RADIUS)
	elseif setSimRadius then
		pcall(setSimRadius, SIM_RADIUS)
	end
end

local function keepSimulationRadius()
	if not (setHidden or setSimRadius) then
		return
	end
	applySimulation()
	local stepLink = nil
	local beatLink = nil
	local function tick()
		if char then
			applySimulation()
		else
			stepLink:Disconnect()
			beatLink:Disconnect()
		end
	end
	stepLink = stepSignal:Connect(tick)
	beatLink = beatSignal:Connect(tick)
end

keepSimulationRadius()

local ragdollStripper = Settings.StripRagdoll and function(inst)
	if inst:IsA("HingeConstraint") or inst:IsA("BallSocketConstraint") then
		inst.Parent = nil
	end
end

if ragdollStripper then
	for _, inst in pairs(char:GetDescendants()) do
		ragdollStripper(inst)
	end
	char.DescendantAdded:Connect(ragdollStripper)
end

if blockRespawn then
	requestRespawn()
end

if method == 0 then
	task.wait(loadDelay)
	if not char then
		return
	end
end

if Settings.MuteCharScripts then
	for _, child in pairs(char:GetChildren()) do
		if child:IsA("LocalScript") then
			child.Disabled = true
		end
	end
elseif useAnimate then
	local animateScript = findChildOf(char, "Animate", "LocalScript")
	if animateScript and not animateScript.Disabled then
		animateScript.Disabled = true
	else
		useAnimate = false
	end
end

if carryTools then
	for _, item in pairs(carryTools:GetChildren()) do
		if item:IsA("Tool") then
			item.Parent = char
		end
	end
end

pcall(function()
	settings().Physics.AllowSleep = false
	settings().Physics.PhysicsEnvironmentalThrottle = Enum.EnviromentalPhysicsThrottle.Disabled
end)

local existingScripts = {}
for _, inst in pairs(char:GetDescendants()) do
	if inst.ClassName == "Script" then
		table.insert(existingScripts, inst)
	end
end

local markerNames = {}
for index, inst in pairs(char:GetDescendants()) do
	if inst:IsA("BasePart") then
		local candidate = tostring(index)
		local taken = true
		while taken do
			taken = false
			for _, old in pairs(existingScripts) do
				if old.Name == candidate then
					taken = true
				end
			end
			if taken then
				candidate = candidate .. "_"
			end
		end
		table.insert(markerNames, candidate)
		Instance.new("Script", inst).Name = candidate
	end
end

char.Archivable = true
local realHumanoid = char:FindFirstChildOfClass("Humanoid")
if realHumanoid then
	for _, track in pairs(realHumanoid:GetPlayingAnimationTracks()) do
		track:Stop()
	end
end
local copy = char:Clone()
copy.Name = player.Name
if realHumanoid and Settings.LimbPhysicsState then
	realHumanoid:ChangeState(Enum.HumanoidStateType.Physics)
	if removeHumanoid then
		task.wait(1.6)
	end
end
if realHumanoid and realHumanoid.Parent and removeHumanoid then
	realHumanoid:Destroy()
end

if not char then
	return
end

local headPart = findChildOf(char, "Head", "BasePart")
local torsoPart = findChildOf(char, "Torso", "BasePart") or findChildOf(char, "UpperTorso", "BasePart")
local rootPart = findChildOf(char, "HumanoidRootPart", "BasePart")

if hatCollide and char:FindFirstChildOfClass("Accessory") then
	local anchorItem = char:FindFirstChildOfClass("BodyColors") or findChildOf(char, "Health", "Script")
	if not (torsoPart and rootPart and anchorItem) then
		return
	end
	torsoPart:Destroy()
	rootPart:Destroy()
	if setHidden then
		for _, child in pairs(char:GetChildren()) do
			if child:IsA("Accessory") then
				setHidden(child, "BackendAccoutrementState", 0)
			end
		end
	end
	anchorItem:Destroy()
end

for _, inst in pairs(copy:GetDescendants()) do
	if inst:IsA("BasePart") then
		inst.Transparency = 1
		inst.Anchored = false
	end
end

local holder = Instance.new("Model", char)
holder.Name = holder.ClassName

holder.Destroying:Connect(function()
	holder = nil
end)

local function isHatJoint(joint)
	local handle = joint.Parent
	return handle ~= nil
		and handle:IsA("BasePart")
		and handle.Parent ~= nil
		and handle.Parent:IsA("Accessory")
end

local function waitForHatOwnership(timeout)
	if not isOwner then
		task.wait(1.5)
		return
	end
	local started = os.clock()
	while holder and os.clock() - started < timeout do
		local ready = true
		for _, acc in pairs(holder:GetChildren()) do
			if acc:IsA("Accessory") then
				local handle = acc:FindFirstChild("Handle")
				if handle and handle:IsA("BasePart") then
					local ok, owned = pcall(isOwner, handle)
					if ok and not owned then
						ready = false
						break
					end
				end
			end
		end
		if ready then
			return
		end
		task.wait(0.1)
	end
end

local function breakJointsKeepHats()
	if not holder then
		return
	end
	for _, inst in pairs(holder:GetDescendants()) do
		if inst:IsA("JointInstance") and not isHatJoint(inst) then
			inst:Destroy()
		end
	end
end


local function hideOldHealthBar()
	if not holder then
		return
	end

	for _, acc in pairs(holder:GetChildren()) do
		if acc:IsA("Accessory") then
			local handle = acc:FindFirstChild("Handle")
			if handle then
				for _, inst in pairs(handle:GetChildren()) do
					if inst:IsA("JointInstance") then
						inst:Destroy()
					end
				end
				handle.CanCollide = false
			end
		end
	end
	task.wait()

	if Settings.RemoveOldHead then
		local oldHead = findChildOf(holder, "Head", "BasePart")
		if oldHead then
			for _, att in pairs(oldHead:GetChildren()) do
				if att:IsA("JointInstance") then
					att:Destroy()
				end
			end
			oldHead:Destroy()
		end
	end

	if Settings.RemoveOldHumanoid then
		local old = holder:FindFirstChildOfClass("Humanoid")
		if old then
			old:Destroy()
		end
	end
end

for _, child in pairs(char:GetChildren()) do
	if child ~= holder then
		if carryTools and child:IsA("Tool") then
			for _, piece in pairs(child:GetDescendants()) do
				if piece and piece.Parent and piece:IsA("BasePart") then
					local hold = Instance.new("BodyVelocity", piece)
					hold.Velocity = zeroVector
					hold.MaxForce = Vector3.new(1000, 1000, 1000)
					hold.P = 1250
					hold.Name = "bv_" .. child.Name
				end
			end
		end
		child.Parent = holder
	end
end

if snapJoints then
	breakJointsKeepHats()
else
	if headPart and torsoPart then
		for _, joint in pairs(holder:GetDescendants()) do
			if joint:IsA("Weld") or joint:IsA("Snap") or joint:IsA("Glue") or joint:IsA("Motor") or joint:IsA("Motor6D") then
				local keep = false
				if joint.Part0 == torsoPart and joint.Part1 == headPart then
					keep = true
				end
				if joint.Part0 == headPart and joint.Part1 == torsoPart then
					keep = true
				end
				if isHatJoint(joint) then
					keep = true
				end
				if not keep then
					joint:Destroy()
				end
			end
		end
	end
	if method == 3 then
		task.spawn(function()
			task.wait(loadDelay)
			if holder then
				waitForHatOwnership(6)
			end
			if holder then
				forceLockUntil = os.clock() + 3
				holder:BreakJoints()
			end
			task.wait(0.5)
			hideOldHealthBar()
		end)
	end
end

copy.Parent = char
for _, child in pairs(copy:GetChildren()) do
	child.Parent = char
end
copy:Destroy()

local noclipTarget = (Settings.NoclipEverything and char) or holder
local noclipLink = nil
local function disableCollisions()
	if noclipTarget then
		for _, inst in pairs(noclipTarget:GetDescendants()) do
			if inst:IsA("BasePart") then
				inst.CanCollide = false
			end
		end
	else
		noclipLink:Disconnect()
	end
end
noclipLink = stepSignal:Connect(disableCollisions)
disableCollisions()

for _, marker in pairs(holder:GetDescendants()) do
	if marker.ClassName == "Script" and table.find(markerNames, marker.Name) then
		local sourcePart = marker.Parent
		if sourcePart:IsA("BasePart") then
			for _, otherMarker in pairs(char:GetDescendants()) do
				if otherMarker.ClassName == "Script" and otherMarker.Name == marker.Name and not otherMarker:IsDescendantOf(holder) then
					local targetPart = otherMarker.Parent
					if targetPart.ClassName == sourcePart.ClassName and targetPart.Name == sourcePart.Name then
						bindParts(sourcePart, targetPart)
						break
					end
				end
			end
		end
	end
end

if method ~= 3 then
	task.spawn(function()
		waitForHatOwnership(6)
		if holder then
			forceLockUntil = os.clock() + 3
			for _, inst in pairs(holder:GetDescendants()) do
				if inst:IsA("JointInstance") and isHatJoint(inst) then
					inst:Destroy()
				end
			end
		end
		task.wait(0.5)
		hideOldHealthBar()
	end)
end

for _, inst in pairs(char:GetDescendants()) do
	if inst and inst.Parent then
		if inst.ClassName == "Script" then
			if table.find(markerNames, inst.Name) then
				inst:Destroy()
			end
		elseif not inst:IsDescendantOf(holder) then
			if inst:IsA("Decal") then
				inst.Transparency = 1
			elseif inst:IsA("ForceField") then
				inst.Visible = false
			elseif inst:IsA("Sound") then
				inst.Playing = false
			elseif inst:IsA("BillboardGui") or inst:IsA("SurfaceGui") or inst:IsA("ParticleEmitter") or inst:IsA("Fire") or inst:IsA("Smoke") or inst:IsA("Sparkles") then
				inst.Enabled = false
			end
		end
	end
end

if useAnimate then
	local animateScript = findChildOf(char, "Animate", "LocalScript")
	if animateScript then
		animateScript.Disabled = false
	end
end

if carryTools then
	for _, child in pairs(char:GetChildren()) do
		if child:IsA("Tool") then
			child.Parent = carryTools
		end
	end
end

local fakeHumanoid = holder:FindFirstChildOfClass("Humanoid")
if fakeHumanoid then
	fakeHumanoid.Destroying:Connect(function()
		fakeHumanoid = nil
	end)
end

local mainHumanoid = char:FindFirstChildOfClass("Humanoid")
if mainHumanoid then
	mainHumanoid.Destroying:Connect(function()
		mainHumanoid = nil
	end)
end

if Settings.HideHealthBar and char then
	local function hideBar(humanoid)
		if not humanoid then
			return
		end
		local function force()
			pcall(function()
				humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
			end)
		end
		force()
		humanoid:GetPropertyChangedSignal("HealthDisplayType"):Connect(force)
	end
	hideBar(fakeHumanoid)
	hideBar(mainHumanoid)

	local function hideBillboard(inst)
		if inst:IsA("BillboardGui") and string.find(string.lower(inst.Name), "health", 1, true) then
			inst.Enabled = false
		end
	end
	for _, inst in pairs(char:GetDescendants()) do
		hideBillboard(inst)
	end
	char.DescendantAdded:Connect(hideBillboard)
end

if mainHumanoid then
	Workspace.CurrentCamera.CameraSubject = mainHumanoid
	local subjectLink = nil
	local function resetSubject()
		subjectLink:Disconnect()
		if char and mainHumanoid then
			Workspace.CurrentCamera.CameraSubject = mainHumanoid
		end
	end
	subjectLink = frameSignal:Connect(resetSubject)
	if fakeHumanoid then
		fakeHumanoid:GetPropertyChangedSignal("Jump"):Connect(function()
			if mainHumanoid then
				mainHumanoid.Jump = fakeHumanoid.Jump
			end
		end)
	else
		requestRespawn()
	end
end

local resetSignal = Instance.new("BindableEvent", char)
resetSignal.Event:Connect(function()
	resetSignal:Destroy()
	pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", true)
	if removeHumanoid then
		char:BreakJoints()
		return
	end
	if holder then
		holder:BreakJoints()
	end
	if fakeHumanoid and fakeHumanoid.Health > 0 then
		fakeHumanoid.Health = 0
	end
	if blockRespawn then
		requestRespawn()
	end
end)
pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", resetSignal)

task.spawn(function()
	while char do
		if fakeHumanoid and mainHumanoid then
			mainHumanoid.Jump = fakeHumanoid.Jump
		end
		task.wait()
	end
	pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", true)
end)
end)

if not runOk then
	warn("Reanimator error: " .. tostring(runErr))
	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = "Reanimator",
			Text = "Error: " .. string.sub(tostring(runErr), 1, 90),
			Duration = 8,
		})
	end)
end
