--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local config = require(ReplicatedStorage.Cultivation.RealmConfig)
local hud = Instance.new("ScreenGui")
hud.Name = "CultivationHUD"
hud.ResetOnSpawn = false
hud.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("TextLabel")
panel.Size = UDim2.fromOffset(275, 85)
panel.Position = UDim2.fromOffset(18, 18)
panel.BackgroundColor3 = Color3.fromRGB(20, 34, 35)
panel.TextColor3 = Color3.fromRGB(223, 243, 229)
panel.TextSize = 16
panel.Font = Enum.Font.GothamMedium
panel.Text = "Đang tải tiến trình…"
panel.Parent = hud
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = panel

local function refresh()
	local floorNumber = player:GetAttribute("CultivationFloor")
	local xp = player:GetAttribute("CultivationXP")
	local target = player:GetAttribute("CultivationTarget")
	local multiplier = player:GetAttribute("CultivationMultiplier")
	if type(floorNumber) ~= "number" or type(xp) ~= "number"
		or type(target) ~= "number" or type(multiplier) ~= "number" then
		return
	end
	local floor = config.Floors[floorNumber]
	panel.Text = string.format("%s · %s · Tầng %d\n%d / %d tu vi · ×%s",
		floor.Realm, floor.Phase, floorNumber, xp, target, string.format("%g", multiplier / 100):gsub("%.", ","))
end

for _, attribute in {"CultivationFloor", "CultivationXP", "CultivationTarget", "CultivationMultiplier"} do
	player:GetAttributeChangedSignal(attribute):Connect(refresh)
end
refresh()
