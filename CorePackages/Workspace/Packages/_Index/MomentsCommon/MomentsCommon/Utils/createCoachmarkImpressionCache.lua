local MomentsCommon = script:FindFirstAncestor("MomentsCommon")

local MomentsLocalStorage = require(MomentsCommon.Storage.MomentsLocalStorage)
local MomentsLocalStorageKeys = require(MomentsCommon.Storage.MomentsLocalStorageKeys)
local Players = game:GetService("Players")

local CoachmarkImpressions = MomentsLocalStorageKeys.CoachmarkImpressions

local function createCoachmarkImpressionCache(data)
	local dismissedValue = data.dismissedValue
	local coachmarkId = data.coachmarkId

	local playersService = data.PlayersService or Players
	local localStorage = data.localStorage or MomentsLocalStorage

	local function getLocalUserId(): string? -- 2 equivalent calls inferred from this helper
		local localPlayer = playersService.LocalPlayer
		if localPlayer and localPlayer.UserId and localPlayer.UserId > 0 then
			return tostring(localPlayer.UserId)
		end
		return nil
	end

	local function getStoredObject() -- 2 equivalent calls inferred from this helper
		local field = localStorage.getField(CoachmarkImpressions)
		return if type(field) == "table" then field else {}
	end

	local function setValue(value: number)
		local localUserId = getLocalUserId() -- inferred equivalent call
		if not localUserId then
			return
		end
		local storedObject = getStoredObject() -- inferred equivalent call
		local v = storedObject[localUserId]
		if type(v) ~= "table" then
			v = {}
			storedObject[localUserId] = v
		end
		v[coachmarkId] = value
		localStorage.setField(CoachmarkImpressions, storedObject)
	end

	local function getValue() -- 1 equivalent call inferred from this helper
		local localUserId = getLocalUserId() -- inferred equivalent call
		if not localUserId then
			return dismissedValue
		end
		local entry = getStoredObject()[localUserId] -- inferred equivalent call
		if type(entry) ~= "table" then
			return 0
		end
		local number = tonumber(entry[coachmarkId])
		return number or 0
	end

	local function incrementValue()
		setValue(getValue() + 1) -- inferred equivalent call
	end

	local function dismissValue()
		setValue(dismissedValue)
	end

	return {
		getValue = getValue,
		incrementValue = incrementValue,
		dismissValue = dismissValue,
	}
end

return createCoachmarkImpressionCache