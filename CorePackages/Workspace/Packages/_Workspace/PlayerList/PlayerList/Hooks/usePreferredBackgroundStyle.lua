local Package = script.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local usePreferences = Foundation.Hooks.usePreferences
local usePreferredTransparencyBinding = require(Package.Hooks.usePreferredTransparencyBinding)
local FFlagPlayerListContrastingTeamText = require(Package.Flags.FFlagPlayerListContrastingTeamText)

local function usePreferredBackgroundStyle(p)
	local color3 = p.Color3
	local transparency = p.Transparency

	if FFlagPlayerListContrastingTeamText then
		local preferences = usePreferences()
		local preferredTransparency =
			if preferences.preferredTransparency ~= nil then preferences.preferredTransparency else 1

		return React.useMemo(function()
			return React.createBinding({
				Color3 = color3,
				Transparency = transparency * preferredTransparency,
			})
		end, { color3, transparency, preferredTransparency })
	end

	local preferredTransparencyBinding = usePreferredTransparencyBinding()

	return React.useMemo(function()
		return preferredTransparencyBinding:map(function(value: number)
			return {
				Color3 = color3,
				Transparency = transparency * value,
			}
		end)
	end, { preferredTransparencyBinding, color3, transparency })
end

return usePreferredBackgroundStyle