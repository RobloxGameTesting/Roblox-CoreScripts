local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")

local Modules = CoreGui.RobloxGui.Modules
local ShareGame = Modules.Settings.Pages.ShareGame

local Immutable = require(CorePackages.Workspace.Packages.AppCommonLib).Immutable

local ClosePage = require(ShareGame.Actions.ClosePage)
local SetSearchAreaActive = require(ShareGame.Actions.SetSearchAreaActive)
local SetSearchText = require(ShareGame.Actions.SetSearchText)

local v = {
	SearchAreaActive = false,
	SearchText = "",
}

return function(p, data)
	p = p or v

	if data.type == SetSearchAreaActive.name then
		p = Immutable.Set(p, "SearchAreaActive", data.isActive)
	elseif data.type == SetSearchText.name then
		p = Immutable.Set(p, "SearchText", data.searchText)
	elseif data.type == ClosePage.name then
		p = v
	end

	return p
end