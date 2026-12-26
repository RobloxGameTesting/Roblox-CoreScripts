local Types = require(script.Parent.Types)

local WhatsNew = script:FindFirstAncestor("WhatsNew")
local parent = WhatsNew.Parent
local Foundation = require(parent.Foundation)

local tourType = {
	WhatsNew = "whatsNew",
	Onboarding = "onboarding",
}

return {
	TourType = tourType,
	TourTypeList = { tourType.Onboarding, tourType.WhatsNew },
	WhatsNewSurface = {
		Idle = "idle",
		TourTip = "tourTip",
		WaitingForAnchor = "waitingForAnchor",
	},

	PopoverSide = Foundation.Enums.PopoverSide,
	PopoverAlign = Foundation.Enums.PopoverAlign,
}