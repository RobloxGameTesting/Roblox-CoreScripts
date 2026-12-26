local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local Localization = require(parent.Localization)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local UIBlox = require(parent.UIBlox)

local SegmentedControl = UIBlox.App.Control.SegmentedControl

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useLocalization = Localization.Hooks.useLocalization
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local Constants = require(Package.Constants)
local EventNames = require(Package.Analytics.EventNames)
local onToggleActivation = require(Package.Utils.onToggleActivation)
local useAnalytics = require(Package.Analytics.useAnalytics)

local function OnOffButton(props)
	local analytics = useAnalytics()
	local dispatch = useDispatch()

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].IsCapturesCoreGuiEnabled
	end)

	local result2 = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].IsActive
	end)

	local localization = useLocalization({
		offText = "Feature.Captures.Control.Off",
		onText = "Feature.Captures.Control.On",
	})

	local onTabActivated = React.useCallback(function(p)
		onToggleActivation(
			result2,
			p,
			analytics.fireEvent,
			dispatch,
			EventNames.CapturesActivatedInGameMenu,
			EventNames.CapturesDeactivatedInGameMenu
		)
	end, { result2 })

	return React.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(props.width, props.height),
	}, {
		Control = React.createElement(SegmentedControl, {
			height = props.height,
			onTabActivated = onTabActivated,
			selectedTabIndex = if result2 then 1 else 2,
			tabs = {
				{
					tabName = localization.onText,
					isDisabled = not result,
				},
				{
					tabName = localization.offText,
					isDisabled = not result,
				},
			},
			width = UDim.new(0, props.width),
		}),
	})
end

return OnOffButton