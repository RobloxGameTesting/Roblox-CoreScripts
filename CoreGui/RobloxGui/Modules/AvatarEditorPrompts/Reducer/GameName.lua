local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")

local Rodux = require(CorePackages.Packages.Rodux)

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local Actions = script.Parent.Parent.Actions

local GameNameFetched = require(Actions.GameNameFetched)

local formatted = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.GameNamePlaceHolder")

return Rodux.createReducer(formatted, {
	[GameNameFetched.name] = function(_, p)
		return p.gameName
	end,
})