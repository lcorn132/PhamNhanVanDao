--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local config = require(ReplicatedStorage.Cultivation.RealmConfig)
local progression = require(ReplicatedStorage.Cultivation.Progression)
local ProfileStore = require(script.Vendor.ProfileStore)
local store = ProfileStore.New("PhamNhanVanDao_Prototype_v1", {
	Floor = 1,
	XP = 0,
	Remainder = 0,
})
if RunService:IsStudio() then
	store = store.Mock
end

local courtyard = Instance.new("Model")
courtyard.Name = "Sân thiền thử"

local function part(name: string, size: Vector3, position: Vector3, color: Color3, material: Enum.Material): Part
	local block = Instance.new("Part")
	block.Name = name
	block.Size = size
	block.Position = position
	block.Color = color
	block.Material = material
	block.Anchored = true
	block.Parent = courtyard
	return block
end

local stone = Color3.fromRGB(68, 82, 87)
local jade = Color3.fromRGB(52, 151, 121)
part("Nền sân", Vector3.new(56, 2, 42), Vector3.new(0, -1, 0), stone, Enum.Material.Slate)
for _, x in {-24, 24} do
	for _, z in {-17, 17} do
		part("Cột đá", Vector3.new(2, 7, 2), Vector3.new(x, 3.5, z), stone, Enum.Material.Slate)
		part("Đèn", Vector3.new(2.4, 1, 2.4), Vector3.new(x, 7.5, z), jade, Enum.Material.Neon)
	end
end

local spawn = Instance.new("SpawnLocation")
spawn.Name = "Điểm xuất hiện"
spawn.Size = Vector3.new(5, 1, 5)
spawn.Position = Vector3.new(0, 0.5, 12)
spawn.Anchored = true
spawn.Neutral = true
spawn.Parent = courtyard

type Spot = {Part: BasePart, Tier: number, Prompt: ProximityPrompt}
local spots: {Spot} = {}
for index, position in {Vector3.new(-11, 0.3, 0), Vector3.new(11, 0.3, 0)} do
	local tier = index - 1
	local pad = part("Bệ thiền cấp " .. tier, Vector3.new(0.6, 8, 8), position,
		if tier == 1 then jade else stone, Enum.Material.SmoothPlastic)
	pad.Shape = Enum.PartType.Cylinder
	pad.Orientation = Vector3.new(0, 0, 90)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = "Bệ thiền cấp " .. tier
	prompt.ActionText = "Ngồi / dừng thiền"
	prompt.MaxActivationDistance = 6
	prompt.RequiresLineOfSight = false
	prompt.Parent = pad
	table.insert(spots, {Part = pad, Tier = tier, Prompt = prompt})
end
courtyard.Parent = workspace

type Session = {
	Profile: any,
	LastMs: number,
	Spot: Spot?,
	Origin: Vector3?,
	Humanoid: Humanoid?,
}
local sessions: {[Player]: Session} = {}

local function nowMs(): number
	return math.floor(workspace:GetServerTimeNow() * 1000)
end

local function getCharacter(player: Player): (BasePart?, Humanoid?)
	local character = player.Character
	if character == nil then
		return nil, nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if root == nil or not root:IsA("BasePart") or humanoid == nil or humanoid.Health <= 0 then
		return nil, nil
	end
	return root, humanoid
end

local function stopMeditating(session: Session)
	local humanoid = session.Humanoid
	if humanoid and humanoid.Parent and humanoid.Health > 0 then
		humanoid.Sit = false
	end
	session.Spot = nil
	session.Origin = nil
	session.Humanoid = nil
end

local function settle(player: Player, session: Session, at: number)
	local elapsed = math.max(0, at - session.LastMs)
	session.LastMs = at
	local bonus = 0
	local spot = session.Spot
	if spot then
		local root, humanoid = getCharacter(player)
		local origin = session.Origin
		if root and humanoid and humanoid == session.Humanoid and humanoid.Sit and origin
			and (root.Position - spot.Part.Position).Magnitude <= 6
			and (root.Position - origin).Magnitude <= 2.5 then
			bonus = config.LocationBonus[spot.Tier]
		else
			stopMeditating(session)
		end
	end
	progression.accrue(session.Profile.Data, config.Floors, elapsed,
		progression.multiplier(bonus, 0, 0, 0, 0, false))
end

local function updateHUD(player: Player, session: Session)
	local data = session.Profile.Data
	player:SetAttribute("CultivationFloor", data.Floor)
	player:SetAttribute("CultivationXP", data.XP)
	player:SetAttribute("CultivationTarget", config.Floors[data.Floor].XP)
	player:SetAttribute("CultivationMultiplier", session.Spot and 100 + config.LocationBonus[session.Spot.Tier] or 100)
end

for _, spot in spots do
	spot.Prompt.Triggered:Connect(function(player)
		local session = sessions[player]
		local root, humanoid = getCharacter(player)
		if session == nil or root == nil or humanoid == nil
			or (root.Position - spot.Part.Position).Magnitude > 6 then
			return
		end

		local previous = session.Spot
		settle(player, session, nowMs())
		stopMeditating(session)
		if previous ~= spot then
			humanoid.Sit = true
			session.Humanoid = humanoid
			session.Origin = root.Position
			session.Spot = spot
		end
		updateHUD(player, session)
	end)
end

local function playerAdded(player: Player)
	local profile = store:StartSessionAsync(tostring(player.UserId), {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})
	if profile == nil then
		if player.Parent == Players then
			player:Kick("Không thể tải tiến trình. Hãy vào lại.")
		end
		return
	end
	if player.Parent ~= Players then
		profile:EndSession()
		return
	end

	profile:Reconcile()
	local session: Session = {Profile = profile, LastMs = nowMs()}
	sessions[player] = session
	profile.OnSessionEnd:Connect(function()
		if sessions[player] == session then
			sessions[player] = nil
			if player.Parent == Players then
				player:Kick("Phiên tu luyện đã kết thúc. Hãy vào lại.")
			end
		end
	end)
	updateHUD(player, session)
end

Players.PlayerAdded:Connect(playerAdded)
Players.PlayerRemoving:Connect(function(player)
	local session = sessions[player]
	if session then
		settle(player, session, nowMs())
		sessions[player] = nil
		session.Profile:EndSession()
	end
end)
for _, player in Players:GetPlayers() do
	task.spawn(playerAdded, player)
end

while task.wait(0.25) do
	local at = nowMs()
	for player, session in sessions do
		settle(player, session, at)
		updateHUD(player, session)
	end
end
