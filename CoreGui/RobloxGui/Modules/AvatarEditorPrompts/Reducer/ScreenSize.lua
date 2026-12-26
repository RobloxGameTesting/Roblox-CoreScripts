local CorePackages = game:GetService("CorePackages")

local Rodux = require(CorePackages.Packages.Rodux)

local parent = script.Parent
local parent2 = parent.Parent

local ScreenSizeUpdated = require(parent2.Actions.ScreenSizeUpdated)

local reducer = Rodux.createReducer(Vector2.new(0, 0), {
	[ScreenSizeUpdated.name] = function(_, p)
		return p.screenSize
	end,
})

return reducer