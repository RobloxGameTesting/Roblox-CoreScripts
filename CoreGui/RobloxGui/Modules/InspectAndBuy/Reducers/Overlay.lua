local CorePackages = game:GetService("CorePackages")
local Rodux = require(CorePackages.Packages.Rodux)
local Package = script.Parent.Parent
local OpenOverlay = require(Package.Actions.OpenOverlay)
local CloseOverlay = require(Package.Actions.CloseOverlay)

local v = {
	overlay = nil,
	overlayProps = {},
}

return Rodux.createReducer(v, {
	[OpenOverlay.name] = function(_, p)
		return {
			overlay = p.overlay,
			overlayProps = p.overlayProps,
		}
	end,

	[CloseOverlay.name] = function(_, _)
		return {
			overlay = nil,
			overlayProps = {},
		}
	end,
})