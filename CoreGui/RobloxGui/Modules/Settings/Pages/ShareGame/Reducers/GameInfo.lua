local CorePackages = game:GetService("CorePackages")

local Modules = game:GetService("CoreGui").RobloxGui.Modules
local ShareGame = Modules.Settings.Pages.ShareGame

local Immutable = require(CorePackages.Workspace.Packages.AppCommonLib).Immutable

local SetGameInfoCreated = require(ShareGame.Actions.SetGameInfoCreated)

return function(p, p2)
	p = p or { Created = nil }

	if p2.type == SetGameInfoCreated.name then
		p = Immutable.Set(p, "Created", p2.Created)
	end

	return p
end