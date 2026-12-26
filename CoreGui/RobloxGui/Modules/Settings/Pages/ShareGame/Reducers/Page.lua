local CorePackages = game:GetService("CorePackages")

local Modules = game:GetService("CoreGui").RobloxGui.Modules
local ShareGame = Modules.Settings.Pages.ShareGame

local Immutable = require(CorePackages.Workspace.Packages.AppCommonLib).Immutable
local Constants = require(ShareGame.Constants)
local OpenPage = require(ShareGame.Actions.OpenPage)
local ClosePage = require(ShareGame.Actions.ClosePage)

return function(p, p2)
	p = p or {
		IsOpen = false,
		Route = Constants.PageRoute.NONE,
	}

	if p2.type == OpenPage.name then
		p = Immutable.JoinDictionaries(p, {
			IsOpen = true,
			Route = p2.route or Constants.PageRoute.NONE,
		})
	elseif p2.type == ClosePage.name then
		p = Immutable.JoinDictionaries(p, {
			IsOpen = false,
			Route = p2.route or Constants.PageRoute.NONE,
		})
	end

	return p
end