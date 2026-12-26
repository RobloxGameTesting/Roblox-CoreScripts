local BuildExperiencePlaytestLaunch = script:FindFirstAncestor("BuildExperiencePlaytestLaunch")
local parent = BuildExperiencePlaytestLaunch.Parent

local FFlagLuaAppPlayButtonShowedMaturityRating = require(parent.SharedFlags).FFlagLuaAppPlayButtonShowedMaturityRating

local GetPlaytestLoadingStore = require(BuildExperiencePlaytestLaunch.GetPlaytestLoadingStore)
local playtestExperience = require(script.Parent.playtestExperience)
local releaseAnyFocus = require(script.Parent.releaseAnyFocus)

local function launchPlaytestWithLoadingState(
	p: number,
	p2: string,
	isTeamTest: boolean?,
	callback,
	isEarlyTesting: boolean?,
	flag: boolean?
): boolean
	local playtestLoadingStore = GetPlaytestLoadingStore()
	if playtestLoadingStore.getIsPlaytestLoadingForPlaceId(p)() then
		return false
	end

	playtestLoadingStore.setPlaytestStatusForPlaceId(p, "Loading")

	task.defer(function()
		local traceback
		local result = "experience_launch"
		local success = xpcall(function()
			releaseAnyFocus()
			result = playtestExperience(p, p2, {
				isTeamTest = isTeamTest,
				isEarlyTesting = isEarlyTesting,
				showedMaturityRating = if FFlagLuaAppPlayButtonShowedMaturityRating then flag else nil,
				onTeleportFailed = function()
					playtestLoadingStore.setPlaytestStatusForPlaceId(p, "Idle")
					if callback ~= nil then
						callback()
					end
				end,
			})
		end, function(err)
			traceback = debug.traceback(tostring(err), 2)
		end)

		if not success then
			playtestLoadingStore.setPlaytestStatusForPlaceId(p, "Idle")
			if callback ~= nil then
				callback()
			end
			error(traceback or "Failed to launch playtest", 0)
		end

		if result == "teleport_pending" then
			return
		end

		playtestLoadingStore.setPlaytestStatusForPlaceId(p, "Completed")
	end)
	return true
end

return launchPlaytestWithLoadingState