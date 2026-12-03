--!strict

type Floor = {XP: number, BaseRate: number, RequiresBreakthrough: boolean}
export type Progress = {Floor: number, XP: number, Remainder: number}

local Progression = {}
local SCALE = 100_000

function Progression.multiplier(location: number, technique: number, pill: number, artifact: number,
	special: number, hasSpecial: boolean): number
	local free = math.min(450, 100 + math.clamp(location, 0, 80)
		+ math.clamp(technique, 0, 90) + math.clamp(pill, 0, 90) + math.clamp(artifact, 0, 90))
	return free + (if hasSpecial then math.clamp(special, 0, 50) else 0)
end

function Progression.accrue(progress: Progress, floors: {Floor}, elapsedMs: number, multiplier: number)
	local floor = floors[progress.Floor]
	if elapsedMs <= 0 or (floor.RequiresBreakthrough and progress.XP == floor.XP) then
		return
	end

	-- Ordinary floor transitions stay inside the current realm and keep its base rate.
	local numerator = floor.BaseRate * multiplier * elapsedMs + progress.Remainder
	progress.XP += math.floor(numerator / SCALE)
	progress.Remainder = numerator % SCALE

	while progress.XP >= floor.XP do
		if floor.RequiresBreakthrough then
			progress.XP = floor.XP
			progress.Remainder = 0
			return
		end
		progress.XP -= floor.XP
		progress.Floor += 1
		floor = floors[progress.Floor]
	end
end

return table.freeze(Progression)
