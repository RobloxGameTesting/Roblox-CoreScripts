local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent
local React = require(parent.React)
local UrlBase = require(parent.UrlBuilder).UrlBase
local AppScreens = require(AmpUpsell.Common.AppScreens)
local Enums = require(AmpUpsell.Common.Enums)

local function useCompletionCallbackWithReturnPage(p, callback, p2)
	return React.useCallback(function(a, b)
		if p2 and p2.returnPage then
			local detail = UrlBase.new("www") .. "/" .. p2.returnPage
			p.pop()
			p.push(AppScreens.GenericWebPage, {
				detail = detail,
				extraProps = { titleKey = "CommonUI.Features.Label.Settings" },
			})
		else
			callback(a, b)
		end
	end, { p2, callback, p })
end

return useCompletionCallbackWithReturnPage