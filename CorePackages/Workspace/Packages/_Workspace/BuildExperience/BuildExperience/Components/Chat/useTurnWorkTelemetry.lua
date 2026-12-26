local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local chatOpenTelemetry = require(parent.DataHydration.CreatorAgentChat).chatOpenTelemetry

local createTurnWorkTelemetry = require(BuildExperience.Telemetry.createTurnWorkTelemetry)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local function useTurnWorkTelemetry(flag: boolean, flag2: boolean, current, value)
	local ref = React.useRef(current)
	ref.current = current

	local turnWorkTelemetry = React.useMemo(function()
		local chatOpenId = chatOpenTelemetry.getChatOpenIdForUniverse(ref.current.universeId)
		return createTurnWorkTelemetry(function()
			local current = ref.current
			if current.chatOpenId ~= nil or chatOpenId == nil then
				return current
			end
			local clone = table.clone(current)
			clone.chatOpenId = chatOpenId
			return clone
		end)
	end, {})

	React.useEffect(function()
		if flag2 then
			turnWorkTelemetry.start()
		end
		return nil
	end, { turnWorkTelemetry, flag2 })

	React.useLayoutEffect(function()
		if flag then
			turnWorkTelemetry.markTurnDone()
		end
		return nil
	end, { turnWorkTelemetry, flag })

	React.useEffect(function()
		if flag then
			turnWorkTelemetry.finish(value or "completed")
		end
		return nil
	end, { turnWorkTelemetry, flag, value })

	React.useEffect(function()
		return function()
			turnWorkTelemetry.finish("left")
		end
	end, { turnWorkTelemetry })

	return turnWorkTelemetry
end

return useTurnWorkTelemetry