local Package = script.Parent.Parent
local parent = Package.Parent
local React = require(parent.React)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local InputTypesEnum = require(Package.Enums.InputTypesEnum)
local HelpPageTelemetry = require(Package.Telemetry.HelpPageTelemetry)
local useAbilities = require(Package.Hooks.useAbilities)

local function HelpPageInteractionLogger(p)
	local orientation = RobloxAppHooks.useDeviceOrientation()
	local abilities = useAbilities()
	local abilities_shown = 0
	local abilities_unavailable_count = 0
	if abilities ~= nil then
		for _, ability in abilities do
			abilities_shown += 1
			if ability.disabled == true then
				abilities_unavailable_count += 1
			end
		end
	end
	React.useEffect(function()
		local v = {
			orientation = orientation,
			last_input_type = p.lastInputType,
			abilities_shown = abilities_shown,
			abilities_unavailable_count = abilities_unavailable_count,
		}

		HelpPageTelemetry.default:logHelpPageInteraction("Help_Interaction", v)
	end, { orientation, p.lastInputType, abilities_shown, abilities_unavailable_count })

	return nil
end

return HelpPageInteractionLogger