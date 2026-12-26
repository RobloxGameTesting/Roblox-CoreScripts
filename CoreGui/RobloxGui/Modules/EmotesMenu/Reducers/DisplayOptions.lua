local CorePackages = game:GetService("CorePackages")

local Cryo = require(CorePackages.Packages.Cryo)
local Rodux = require(CorePackages.Packages.Rodux)

local parent = script.Parent
local parent2 = parent.Parent

local actions = parent2.Actions

local ShowMenu = require(actions.ShowMenu)
local HideMenu = require(actions.HideMenu)

local ShowError = require(actions.ShowError)
local HideError = require(actions.HideError)

local SetGuiInset = require(actions.SetGuiInset)

local v = {
	menuVisible = false,
	guiInset = 0,
	errorVisible = false,
	errorText = "",
}

return Rodux.createReducer(v, {
	[ShowMenu.name] = function(p, _)
		return Cryo.Dictionary.join(p, { menuVisible = true })
	end,

	[HideMenu.name] = function(p, _)
		return Cryo.Dictionary.join(p, { menuVisible = false })
	end,

	[ShowError.name] = function(p, p2)
		return Cryo.Dictionary.join(p, {
			errorVisible = true,
			errorText = p2.errorText,
		})
	end,

	[HideError.name] = function(p, _)
		return Cryo.Dictionary.join(p, { errorVisible = false })
	end,

	[SetGuiInset.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { guiInset = p2.guiInset })
	end,
})