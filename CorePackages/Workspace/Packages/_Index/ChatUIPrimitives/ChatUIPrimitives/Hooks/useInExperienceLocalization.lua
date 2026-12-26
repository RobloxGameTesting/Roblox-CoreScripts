local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Localization = require(parent.InExperienceLocales).Localization

local useRobloxLocale = require(script.Parent.useRobloxLocale)

local function useInExperienceLocalization()
	local robloxLocale = useRobloxLocale()
	return React.useMemo(function()
		local localization = Localization.new(robloxLocale)
		return function(p: string, p2)
			return localization:Format(p, p2)
		end
	end, { robloxLocale })
end

return useInExperienceLocalization