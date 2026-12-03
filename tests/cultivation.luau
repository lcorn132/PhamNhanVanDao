local config = require("../src/shared/RealmConfig")
local progression = require("../src/shared/Progression")

local placeDays = {["Nhân Giới"] = 0, ["Linh Giới"] = 0, ["Tiên Giới"] = 0}
local count = 0
for realm, days in config.Days do
	local budget = 0
	for index = 1, 20 do
		local floor = config.Floors[(realm - 1) * 20 + index]
		assert(floor.XP > 0 and floor.XP % 1 == 0)
		assert(floor.RequiresBreakthrough == (index == 20))
		budget += floor.XP
		count += 1
	end
	local floor = config.Floors[realm * 20]
	assert(budget == days * 86_400 * floor.BaseRate)
	placeDays[floor.Place] += days
end
assert(count == 260 and #config.Days == 13)
assert(placeDays["Nhân Giới"] == 35 and placeDays["Linh Giới"] == 178 and placeDays["Tiên Giới"] == 442)
assert(config.Days[13] == 132)
print("PASS: 13 cảnh giới, 260 tầng, 35 / 178 / 442 ngày; ngân sách nguyên")

for tier, expected in {[0] = 110, [1] = 140, [2] = 180} do
	assert(progression.multiplier(config.LocationBonus[tier], 0, 0, 0, 0, false) == expected)
end
assert(progression.multiplier(0, 0, 0, 0, 0, false) == 100)
assert(progression.multiplier(80, 90, 90, 90, 50, false) == 450)
assert(progression.multiplier(100, 100, 100, 100, 100, true) == 500)
print("PASS: hệ số địa điểm, trần ×4,5 và ×5")

local frequent = {Floor = 1, XP = 0, Remainder = 0}
local single = table.clone(frequent)
for _ = 1, 100 do
	progression.accrue(frequent, config.Floors, 100, 110)
end
progression.accrue(single, config.Floors, 10_000, 110)
assert(frequent.XP == 11 and frequent.XP == single.XP and frequent.Remainder == single.Remainder)
progression.accrue(single, config.Floors, 500, 100)
progression.accrue(single, config.Floors, 500, 140)
assert(single.XP == 12 and single.Remainder == 20_000)
print("PASS: tu vi nguyên, phần dư và đổi hệ số giữa hai khoảng")

local nextFloor = {Floor = 1, XP = config.Floors[1].XP - 1, Remainder = 0}
progression.accrue(nextFloor, config.Floors, 2_000, 100)
assert(nextFloor.Floor == 2 and nextFloor.XP == 1)
for _, cap in {20, 260} do
	local progress = {Floor = cap, XP = config.Floors[cap].XP - 1, Remainder = 0}
	progression.accrue(progress, config.Floors, 10_000, 100)
	assert(progress.Floor == cap and progress.XP == config.Floors[cap].XP)
end
print("PASS: lên tầng thường và chặn tại tầng cần đột phá, gồm tầng 260")
