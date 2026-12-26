local AvatarExperienceRodux = script:FindFirstAncestor("AvatarExperienceRodux")
local parent = AvatarExperienceRodux.Parent
local Cryo = require(parent.Cryo)
local Rodux = require(parent.Rodux)

local RoduxTypes = require(AvatarExperienceRodux.Types.RoduxTypes)
local SetCameraButtonStatus = require(AvatarExperienceRodux.Actions.SetCameraButtonStatus)
local SetCameraButtonErrorOccurred = require(AvatarExperienceRodux.Actions.SetCameraButtonErrorOccurred)

local v = {
	enabled = false,
	errorOccurred = false,
}

local reducer = Rodux.createReducer(v, {
	[SetCameraButtonStatus.name] = function(p, p2)
		p = Cryo.Dictionary.join(p, { enabled = p2.status })

		return p
	end,
	[SetCameraButtonErrorOccurred.name] = function(p, p2)
		p = Cryo.Dictionary.join(p, { errorOccurred = p2.errorOccurred })

		return p
	end,
})

return reducer