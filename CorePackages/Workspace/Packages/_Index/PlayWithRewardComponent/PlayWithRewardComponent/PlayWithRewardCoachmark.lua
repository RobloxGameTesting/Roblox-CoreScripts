local PlayWithRewardComponent = script:FindFirstAncestor("PlayWithRewardComponent")
local parent = PlayWithRewardComponent.Parent

local Foundation = require(parent.Foundation)
local Navigation = require(parent.Navigation)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local SharedFlags = require(parent.SharedFlags)

local PlayWithRewardCoachmarkStorage = require(PlayWithRewardComponent.PlayWithRewardCoachmarkStorage)
local PlayWithRewardTelemetry = require(PlayWithRewardComponent.PlayWithRewardTelemetry)

local useEarlyIsFocused = Navigation.useEarlyIsFocused
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local Coachmark = Foundation.Coachmark
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide

local FFlagPlayWithRewardCoachmarkOverlayFix = SharedFlags.FFlagPlayWithRewardCoachmarkOverlayFix

local function PlayWithRewardCoachmark(props)
	local isOpen, setIsOpen = React.useState(false)
	local earlyIsFocused, result
	if FFlagPlayWithRewardCoachmarkOverlayFix then
		earlyIsFocused = useEarlyIsFocused()
		result = useSelector(function(p)
			return p.CentralOverlay.OverlayType ~= nil
		end)
	end

	React.useEffect(function()
		setIsOpen(false)

		if props.localUserId <= 0 then
			return
		end

		if PlayWithRewardCoachmarkStorage.consumeImpressionIfEligible(props.localUserId) then
			setIsOpen(true)
			PlayWithRewardTelemetry.logPlayWithRewardCoachmark("shown", props.flowId, props.universeId, props.productId)
		end
	end, { props.flowId, props.localUserId, props.productId, props.universeId })

	if FFlagPlayWithRewardCoachmarkOverlayFix then
		React.useEffect(function()
			if not earlyIsFocused or result then
				setIsOpen(false)
			end
		end, { earlyIsFocused, result })
	end

	local onClose = React.useCallback(function()
		PlayWithRewardCoachmarkStorage.dismissCurrentWindow(props.localUserId)
		PlayWithRewardTelemetry.logPlayWithRewardCoachmark("dismissed", props.flowId, props.universeId, props.productId)
		setIsOpen(false)
	end, { props.flowId, props.universeId, props.productId, props.localUserId })

	return React.createElement(Coachmark, {
		title = props.title,
		text = props.text,
		isOpen = isOpen,
		side = PopoverSide.Bottom,
		align = PopoverAlign.Center,
		anchorRef = props.anchorRef,
		onClose = onClose,
	})
end

return React.memo(PlayWithRewardCoachmark)