local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local RatingBadgeView = require(script.Parent.RatingBadgeView)
local RatingDisplayTypes = require(script.Parent.RatingDisplayTypes)
local useRatingBadgeViewModel = require(script.Parent.useRatingBadgeViewModel)

local function RatingBadgeSlot(props)
	local ratingDisplay = props.ratingDisplay
	local controller = ratingDisplay.controller
	local signalState = SignalsReact.useSignalState(controller.getPhase)
	local compact = SignalsReact.useSignalState(ratingDisplay.getCompact)
	local ratingBadgeViewModel = useRatingBadgeViewModel(controller)

	local registerSlot = ratingDisplay.registerSlot
	local variant = props.variant
	local rootRef = props.rootRef
	local rootRef2 = React.useCallback(function(p)
		registerSlot(if p then { instance = p, variant = variant } else nil)
		if type(rootRef) == "function" then
			rootRef(p)
		elseif rootRef then
			rootRef.current = p
		end
	end, { registerSlot, variant, rootRef })

	local content = ratingBadgeViewModel.content
	if not content or signalState == "Resolving" or signalState == "Suppressed" or signalState == "Aborted" then
		return nil
	end
	return React.createElement(RatingBadgeView, {
		variant = variant,
		compact = compact,
		content = content,
		hidden = true,
		rootRef = rootRef2,
		LayoutOrder = props.LayoutOrder,
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
	})
end

return React.memo(RatingBadgeSlot)