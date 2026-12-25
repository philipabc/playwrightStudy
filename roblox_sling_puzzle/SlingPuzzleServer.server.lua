local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local MAX_SHOTS = 3
local MAX_POWER = 180
local MIN_POWER = 12
local MIN_SPEED = 42
local POWER_SPEED = 0.48
local MAX_SPEED = 128

local function getOrCreate(parent, className, name)
	local instance = parent:FindFirstChild(name)
	if instance and instance.ClassName == className then
		return instance
	end
	if instance then
		instance:Destroy()
	end

	instance = Instance.new(className)
	instance.Name = name
	instance.Parent = parent
	return instance
end

local remoteFolder = getOrCreate(ReplicatedStorage, "Folder", "SlingPuzzleRemotes")
local launchRemote = getOrCreate(remoteFolder, "RemoteEvent", "Launch")
local resetRemote = getOrCreate(remoteFolder, "RemoteEvent", "Reset")
local stateRemote = getOrCreate(remoteFolder, "RemoteEvent", "State")
local requestStateRemote = getOrCreate(remoteFolder, "RemoteEvent", "RequestState")

local oldScene = Workspace:FindFirstChild("SlingPuzzleScene")
if oldScene then
	oldScene:Destroy()
end

local scene = Instance.new("Folder")
scene.Name = "SlingPuzzleScene"
scene.Parent = Workspace

local projectileFolder = Instance.new("Folder")
projectileFolder.Name = "Projectiles"
projectileFolder.Parent = scene

local targetsFolder
local states = {}
local lastLaunchAt = {}

local function makePart(parent, name, size, position, color, material)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = material
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function addTarget(name, position, size, color, hits)
	local target = makePart(
		targetsFolder,
		name,
		size,
		position,
		color,
		Enum.Material.Wood
	)
	target.Anchored = false
	target:SetAttribute("IsSlingTarget", true)
	target:SetAttribute("HitsRemaining", hits)
	return target
end

local function buildTargets()
	targetsFolder = Instance.new("Folder")
	targetsFolder.Name = "Targets"
	targetsFolder.Parent = scene

	local wood = Color3.fromRGB(156, 105, 61)
	local teal = Color3.fromRGB(73, 179, 166)
	local targetSize = Vector3.new(4, 2, 2)

	addTarget("BaseLeft", Vector3.new(-4, 1, 34), targetSize, wood, 2)
	addTarget("BaseCenter", Vector3.new(0, 1, 34), targetSize, wood, 2)
	addTarget("BaseRight", Vector3.new(4, 1, 34), targetSize, wood, 2)
	addTarget("UpperLeft", Vector3.new(-2, 3, 34), targetSize, teal, 1)
	addTarget("UpperRight", Vector3.new(2, 3, 34), targetSize, teal, 1)
	addTarget("TopBlock", Vector3.new(0, 5, 34), targetSize, wood, 2)
end

local ground = makePart(
	scene,
	"Ground",
	Vector3.new(120, 2, 100),
	Vector3.new(0, -1, 35),
	Color3.fromRGB(101, 156, 92),
	Enum.Material.Grass
)
ground.Anchored = true

local platform = makePart(
	scene,
	"SlingshotPlatform",
	Vector3.new(8, 1, 8),
	Vector3.new(0, 0.5, 0),
	Color3.fromRGB(124, 84, 55),
	Enum.Material.Wood
)
platform.Anchored = true

for _, xOffset in ipairs({ -1.5, 1.5 }) do
	local post = makePart(
		scene,
		"SlingshotPost",
		Vector3.new(0.8, 5, 0.8),
		Vector3.new(xOffset, 3, 0.5),
		Color3.fromRGB(95, 62, 42),
		Enum.Material.Wood
	)
	post.Anchored = true
end

local anchor = makePart(
	scene,
	"SlingAnchor",
	Vector3.new(1, 1, 1),
	Vector3.new(0, 7, 0),
	Color3.fromRGB(255, 255, 255),
	Enum.Material.SmoothPlastic
)
anchor.Anchored = true
anchor.Transparency = 1
anchor.CanCollide = false
anchor.CanTouch = false
anchor.CanQuery = false

local function ensureState(player)
	local state = states[player.UserId]
	if not state then
		state = { score = 0, shots = 0 }
		states[player.UserId] = state
	end
	return state
end

local function countTargets()
	if not targetsFolder or not targetsFolder.Parent then
		return 0
	end
	return #targetsFolder:GetChildren()
end

local function publishState(player)
	local state = ensureState(player)
	stateRemote:FireClient(player, state.score, state.shots, MAX_SHOTS, countTargets())
end

local function resetStage()
	for _, projectile in ipairs(projectileFolder:GetChildren()) do
		projectile:Destroy()
	end

	if targetsFolder then
		targetsFolder:Destroy()
	end
	buildTargets()

	for _, player in ipairs(Players:GetPlayers()) do
		states[player.UserId] = { score = 0, shots = 0 }
		publishState(player)
	end
end

buildTargets()

Players.PlayerAdded:Connect(function(player)
	ensureState(player)
end)

Players.PlayerRemoving:Connect(function(player)
	states[player.UserId] = nil
	lastLaunchAt[player.UserId] = nil
end)

requestStateRemote.OnServerEvent:Connect(function(player)
	publishState(player)
end)

resetRemote.OnServerEvent:Connect(function()
	resetStage()
end)

launchRemote.OnServerEvent:Connect(function(player, aimDirection, power)
	if typeof(aimDirection) ~= "Vector3" or typeof(power) ~= "number" then
		return
	end
	if aimDirection.X ~= aimDirection.X
		or aimDirection.Y ~= aimDirection.Y
		or aimDirection.Z ~= aimDirection.Z
		or power ~= power
	then
		return
	end
	if math.abs(aimDirection.X) > 2
		or math.abs(aimDirection.Y) > 2
		or math.abs(aimDirection.Z) > 2
		or power < MIN_POWER
		or power > MAX_POWER
	then
		return
	end

	local now = os.clock()
	if lastLaunchAt[player.UserId] and now - lastLaunchAt[player.UserId] < 0.4 then
		return
	end

	local state = ensureState(player)
	if state.shots >= MAX_SHOTS then
		publishState(player)
		return
	end

	local currentAnchor = scene:FindFirstChild("SlingAnchor")
	if not currentAnchor then
		return
	end

	local directionMagnitude = aimDirection.Magnitude
	if directionMagnitude < 0.9 or directionMagnitude > 1.1 then
		return
	end

	lastLaunchAt[player.UserId] = now
	state.shots += 1
	publishState(player)

	local ball = Instance.new("Part")
	ball.Name = "SlingProjectile"
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.new(2.2, 2.2, 2.2)
	ball.Position = currentAnchor.Position + Vector3.new(0, 0, 2)
	ball.Color = Color3.fromRGB(255, 196, 74)
	ball.Material = Enum.Material.Neon
	ball.Anchored = false
	ball.CanCollide = true
	ball.CustomPhysicalProperties = PhysicalProperties.new(1.5, 0.35, 0.15)
	ball:SetAttribute("OwnerUserId", player.UserId)
	ball.Parent = projectileFolder
	ball:SetNetworkOwner(nil)

	local speed = math.clamp(MIN_SPEED + power * POWER_SPEED, MIN_SPEED, MAX_SPEED)
	ball.AssemblyLinearVelocity = aimDirection.Unit * speed
	Debris:AddItem(ball, 15)

	local hitTargets = {}
	ball.Touched:Connect(function(hit)
		if not hit:IsDescendantOf(targetsFolder) or hitTargets[hit] then
			return
		end
		if ball.AssemblyLinearVelocity.Magnitude < 8 then
			return
		end

		hitTargets[hit] = true
		local hitsRemaining = hit:GetAttribute("HitsRemaining")
		if typeof(hitsRemaining) ~= "number" then
			return
		end

		hitsRemaining -= 1
		if hitsRemaining <= 0 then
			hit:Destroy()
			local owner = Players:GetPlayerByUserId(player.UserId)
			if owner then
				local ownerState = ensureState(owner)
				ownerState.score += 100
				publishState(owner)
			end
		else
			hit:SetAttribute("HitsRemaining", hitsRemaining)
		end
	end)
end)
