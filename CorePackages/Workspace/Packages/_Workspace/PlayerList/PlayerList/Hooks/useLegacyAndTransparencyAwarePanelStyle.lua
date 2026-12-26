local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Foundation = require(parent2.Foundation)
local useTokens = Foundation.Hooks.useTokens

local usePreferredBackgroundStyle = require(parent.Hooks.usePreferredBackgroundStyle)

local function useLegacyAndTransparencyAwarePanelStyle(flag: boolean?)
	local tokens = useTokens()
	local preferredBackgroundStyle = usePreferredBackgroundStyle(tokens.Color.OverMedia.OverMedia_0)

	local panelTag = React.useMemo(function()
		return {
			["col fill size-full-0 padding-large gap-medium align-x-center align-y-center"] = true,
		}
	end, {})

	return {
		panelTag = panelTag,
		backgroundStyle = if flag ~= true then preferredBackgroundStyle else nil,
	}
end

return useLegacyAndTransparencyAwarePanelStyle