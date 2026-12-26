local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent

local FetchGamePlayabilityAndProductInfo = require(parent.GameDetailRodux).FetchGamePlayabilityAndProductInfo
local GetFFlagLuaAppFetchPlayabilityKillSwitch = require(GamePlayButton.Flags.GetFFlagLuaAppFetchPlayabilityKillSwitch)

local set = {}

local function LaunchUnlessNotPlayable(p, key: string, callback, callback2)
	return function(object)
		local function routeByPlayability() -- 2 equivalent calls inferred from this helper
			local entry = object:getState().PlayabilityStatus[key]
			if entry and entry.isPlayable == false then
				callback2()
			else
				callback()
			end
		end

		local function settle()
			set[key] = nil
			routeByPlayability() -- inferred equivalent call
		end

		if set[key] then
			return
		end

		if object:getState().PlayabilityStatus[key] ~= nil then
			routeByPlayability() -- inferred equivalent call
			return
		end

		if GetFFlagLuaAppFetchPlayabilityKillSwitch() then
			callback()
			return
		end

		set[key] = true

		object:dispatch(FetchGamePlayabilityAndProductInfo.Fetch(p, key)):andThen(settle, settle)
	end
end

return LaunchUnlessNotPlayable