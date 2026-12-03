--!strict

local realmNames = {
	"Luyện Khí", "Trúc Cơ", "Kim Đan", "Nguyên Anh", "Hóa Thần",
	"Luyện Hư", "Hợp Thể", "Đại Thừa", "Độ Kiếp",
	"Chân Tiên", "Kim Tiên", "Thái Ất Kim Tiên", "Đại La Kim Tiên",
}
local realmDays = {1, 3, 6, 10, 15, 30, 39, 49, 60, 90, 103, 117, 132}
local phaseNames = {"Sơ", "Trung", "Hậu", "Viên Mãn"}
local floorsPerRealm = 20
local floors = {}

for realm, name in ipairs(realmNames) do
	-- PROPOSED for the prototype: realm index as TV/s and even floor budgets.
	local baseRate = realm
	local realmXP = realmDays[realm] * 86_400 * baseRate
	local minimum = math.floor(realmXP / floorsPerRealm)
	for index = 1, floorsPerRealm do
		local place = if realm <= 5 then "Nhân Giới"
			elseif realm <= 9 then "Linh Giới" else "Tiên Giới"
		table.insert(floors, table.freeze({
			Realm = name,
			RealmIndex = realm,
			Place = place,
			Phase = phaseNames[math.ceil(index / 5)],
			XP = minimum + (if index <= realmXP % floorsPerRealm then 1 else 0),
			BaseRate = baseRate,
			RequiresBreakthrough = index == floorsPerRealm,
		}))
	end
end

return table.freeze({
	Days = table.freeze(realmDays),
	Floors = table.freeze(floors),
	LocationBonus = table.freeze({[0] = 10, [1] = 40, [2] = 80}),
})
