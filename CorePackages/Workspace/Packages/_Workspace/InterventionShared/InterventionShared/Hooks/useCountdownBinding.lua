local InterventionShared = script:FindFirstAncestor("InterventionShared")
local parent = InterventionShared.Parent

local LocalizationService = game:GetService("LocalizationService")
local RunService = game:GetService("RunService")

local Localization = require(parent.RobloxAppLocales).Localization
local React = require(parent.React)

local FFlagAppChatReactiveFeatureRestrictions = require(parent.SharedFlags).FFlagAppChatReactiveFeatureRestrictions

local localization =
	if FFlagAppChatReactiveFeatureRestrictions then Localization.new(LocalizationService.RobloxLocaleId) else nil

local function useCountdownBinding(p: number?, value: string?)
	local state, setState = React.useBinding(value or "")
	local callback = React.useCallback(function(): number
		if p ~= nil then
			local v
			local now = DateTime.now()
			local seconds = math.max(p - now.UnixTimestamp, 0)

			if FFlagAppChatReactiveFeatureRestrictions and localization ~= nil and seconds >= 86400 then
				local number = math.ceil(seconds / 86400)
				if number == 1 then
					v = localization:Format("Feature.InExperienceIntervention.Label.TimeLeft.Day.Singular")
				else
					v = localization:Format("Feature.InExperienceIntervention.Label.TimeLeft.Day.Plural", {
						number = number,
					})
				end
			elseif seconds >= 3600 then
				v = DateTime.fromUnixTimestamp(seconds):FormatUniversalTime(
					FFlagAppChatReactiveFeatureRestrictions and "HH:mm:ss" or "h:mm:ss",
					LocalizationService.RobloxLocaleId
				)
			else
				v = DateTime.fromUnixTimestamp(seconds)
					:FormatUniversalTime("m:ss", LocalizationService.RobloxLocaleId)
			end

			setState(v)
			return seconds
		end
		setState(value or "")

		return 0
	end, { value, p })

	React.useEffect(function()
		callback()
	end, { callback })

	React.useEffect(function()
		local heartbeatConnection
		if p ~= nil then
			local now = DateTime.now()
			local v = p - now.UnixTimestamp

			if v > 0 then
				local lastTime = 0

				heartbeatConnection = RunService.Heartbeat:Connect(function()
					local now = os.clock()
					if now - lastTime < 1 then
						return
					end
					lastTime = now
					v = callback()
					if v <= 0 and heartbeatConnection then
						heartbeatConnection:Disconnect()
						heartbeatConnection = nil
					end
				end)
			end
		end
		return function()
			if heartbeatConnection ~= nil then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end
		end
	end, { p, callback })

	return state
end

return useCountdownBinding