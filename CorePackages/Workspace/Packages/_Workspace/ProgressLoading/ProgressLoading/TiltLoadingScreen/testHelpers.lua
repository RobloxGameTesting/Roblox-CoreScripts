local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local InExperienceLocales = require(parent.InExperienceLocales)
local Signals = require(parent.Signals)
local ExperienceGuidelinesRatingDisplayMocks = require(parent.DataHydration.ExperienceGuidelinesRatingDisplayMocks)

local LocalizationService = game:GetService("LocalizationService")

local function makeAnimationBindings()
	return {
		keyart = {
			rotation = React.createBinding(15),
			sizeScale = React.createBinding(1),
			coverTransparency = React.createBinding(1),
		},
		frame = {
			rotation = React.createBinding(-15),
			sizeScale = React.createBinding(1),
			groupTransparency = React.createBinding(0),
		},
		title = {
			reveal = React.createBinding(1),
			slide = React.createBinding(UDim.new(0, 0)),
		},
		creator = {
			reveal = React.createBinding(1),
			slide = React.createBinding(UDim.new(0, 0)),
		},
		verified = { reveal = React.createBinding(1) },
	}
end

local function makeStatusPanelProps(statusPanelProps)
	local statusPanelProps2 = {
		status = "",
		statusText = "",
		queuePosition = nil,
		queueTreatment = nil,
		followUserId = 0,
		isSubjectToChinaPolicies = false,
		onAutoJoinNewServer = function() end,
		onJoinNewServer = function() end,
		onJoinTheLine = function() end,
		onShowConnectionHealth = function() end,
	}
	if statusPanelProps then
		for k, statusPanelProp in statusPanelProps do
			statusPanelProps2[k] = statusPanelProp
		end
	end
	return statusPanelProps2
end

local function makeRatingDisplay(items)
	local ratingDisplay = {
		controller = {
			getPhase = Signals.createSignal("Displaying"),
			getDisplayRating = Signals.createSignal(ExperienceGuidelinesRatingDisplayMocks.PEGI_7),
			reportPresented = function() end,
		},
		requestDismiss = function(callback)
			callback()
		end,
		registerSlot = function() end,
		getSlotHidden = Signals.createSignal(false),
		getCompact = Signals.createSignal(false),
		destroy = function() end,
	}
	if items then
		for k, item in items do
			ratingDisplay[k] = item
		end
	end
	return ratingDisplay
end

local function renderWithFoundation(callback, subject)
	return callback(React.createElement(
		Foundation.FoundationProvider,
		{ colorMode = Foundation.Enums.ColorMode.Dark },
		{
			Localization = React.createElement(
				Localization.LocalizationProvider,
				{
					localization = InExperienceLocales.Localization.new(LocalizationService.RobloxLocaleId),
				},
				{ Subject = subject }
			),
		}
	))
end

return {
	makeAnimationBindings = makeAnimationBindings,
	makeStatusPanelProps = makeStatusPanelProps,
	makeRatingDisplay = makeRatingDisplay,
	renderWithFoundation = renderWithFoundation,
}