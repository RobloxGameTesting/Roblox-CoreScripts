local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local ReactOtter = require(parent.ReactOtter)
local FFlagMomentsFeedHeartReactions = require(Moments.Flags.FFlagMomentsFeedHeartReactions)
local FFlagMomentsUseSharedReactions = require(Moments.Flags.FFlagMomentsUseSharedReactions)

local Icon = Foundation.Icon
local View = Foundation.View
local Popover = Foundation.Popover
local IconSize = Foundation.Enums.IconSize
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local Radius = Foundation.Enums.Radius
local useTokens = Foundation.Hooks.useTokens
local useSignalState = SignalsReact.useSignalState

local reaction =
	if FFlagMomentsUseSharedReactions then require(parent.Reactions.Reaction) else MomentsCommon.Components.Reaction

local ReactionPickerPopover =
	if FFlagMomentsUseSharedReactions then require(parent.Reactions.ReactionPickerPopover) else nil

local ReactionSize = MomentsCommon.Enums.ReactionSize
local ReactionType = MomentsCommon.Enums.ReactionType

local RailItem = require(script.Parent.Parent.RailItem)
local ReactionPicker = require(script.Parent.ReactionPicker)
local usePickerReactions = require(script.Parent.usePickerReactions)
local MomentContext = require(script.Parent.Parent.Parent.Parent.MomentContext)
local reactionTruthTable = require(script.Parent.Parent.Parent.Parent.Reactions.reactionTruthTable)
local useReactionCommit = require(script.Parent.Parent.Parent.Parent.Reactions.useReactionCommit)
local useMomentGestures = require(script.Parent.Parent.Parent.Parent.Reactions.useMomentGestures)
local getColorStyleWithTransparency = require(Moments.Utils.getColorStyleWithTransparency)
local usePreferredInput = require(Moments.Hooks.usePreferredInput)

local FFlagLuaSupportMicroGamepadPreferredInput = require(parent.SharedFlags).FFlagLuaSupportMicroGamepadPreferredInput

local name = if FFlagMomentsFeedHeartReactions then BuilderIcons.Icon.Heart else BuilderIcons.Icon.ThumbUp
local v = { Color3 = Color3.new(1, 1, 1), Transparency = 0 }

local function fn() end

local function ReactionButton(props)
	local tokens = useTokens()
	local preferredInput = usePreferredInput()
	local isGamepad = preferredInput == Enum.PreferredInput.Gamepad
		or FFlagLuaSupportMicroGamepadPreferredInput and preferredInput == Enum.PreferredInput.MicroGamepad

	local moment = MomentContext.useMoment()
	local store = moment.store
	local reactionCommit = useReactionCommit()

	local isOpen = useSignalState(store.getIsReactionPickerOpen)
	local signalState = useSignalState(store.getSelectedReaction)

	local current =
		if FFlagMomentsFeedHeartReactions then reactionTruthTable.normalizeDisplayReaction(signalState) else signalState

	local flag = current ~= nil

	local callback = React.useCallback(function()
		store.setReactionPickerOpen(false)
	end, { store })

	local transition, fn2 = ReactOtter.useAnimatedBinding(if flag then 1 else 0)
	React.useEffect(function()
		fn2(ReactOtter.spring(if flag then 1 else 0, { frequency = 6, dampingRatio = 1 }))
	end, { flag })

	local ref = React.useRef(
		if FFlagMomentsFeedHeartReactions then reactionTruthTable.DEFAULT_REACTION else ReactionType.ThumbsUp
	)
	if current ~= nil then
		ref.current = current
	end
	local reactionType = current or ref.current

	local onTap = React.useCallback(function()
		if store.getIsReacted(false) then
			reactionCommit("tapButton", nil, nil)
		end
		store.setReactionPickerOpen(true)
	end, { store, reactionCommit })

	local flag2 = not isGamepad and not props.isDisabled

	local momentGestures = useMomentGestures(not FFlagMomentsUseSharedReactions and flag2, {
		onTap = onTap,
	})

	local ref2
	local reactions
	local callback2
	local onReactionSelected
	local selectedReactions
	if FFlagMomentsUseSharedReactions then
		ref2 = React.useRef(nil)

		reactions = usePickerReactions()

		callback2 = React.useCallback(function()
			store.setReactionPickerOpen(true)
		end, { store })

		onReactionSelected = React.useCallback(function(p, vector2: Vector2)
			reactionCommit("pickerSelect", vector2, p)
			store.setReactionPickerOpen(false)
		end, { store, reactionCommit })

		selectedReactions = React.useMemo(function()
			if current == nil then
				return nil
			end
			local currentSet = {}
			currentSet[current] = true
			return currentSet
		end, { current })
	end

	local style = React.joinBindings({
		transition = transition,
		scrub = props.animationRatio,
	}):map(function(value)
		local product = (1 - value.transition) * (1 - value.scrub)
		return getColorStyleWithTransparency(tokens.Color.Content.Emphasis, 1 - product)
	end)
	local imageStyle = React.joinBindings({
		transition = transition,
		scrub = props.animationRatio,
	}):map(function(value)
		local product = value.transition * (1 - value.scrub)
		return getColorStyleWithTransparency(v, 1 - product)
	end)

	local reactButton = React.createElement(RailItem, {
		animationRatio = props.animationRatio,
		isDisabled = props.isDisabled,
		onActivated = if isGamepad then onTap else fn,
		LayoutOrder = props.LayoutOrder,
		nativeRef = if FFlagMomentsUseSharedReactions then ref2 else momentGestures.ref,
		slot = React.createElement(
			View,
			{ tag = "size-800-800" },
			{
				Thumb = React.createElement(Icon, {
					name = name,
					size = IconSize.Large,
					style = style,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
				}),
				Reacted = React.createElement(reaction, {
					reactionType = reactionType,
					size = IconSize.Medium,
					imageStyle = imageStyle,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
				}),
			}
		),
	})

	if FFlagMomentsUseSharedReactions then
		assert(ReactionPickerPopover ~= nil, "expected ReactionPickerPopover when FFlagMomentsUseSharedReactions is on")
		assert(
			ref2 ~= nil and onReactionSelected ~= nil,
			"expected the shared picker hooks when FFlagMomentsUseSharedReactions is on"
		)

		return React.createElement(React.Fragment, nil, {
			ReactButton = reactButton,
			Picker = React.createElement(ReactionPickerPopover, {
				isOpen = isOpen,
				anchorRef = ref2,
				onReactionSelected = onReactionSelected,
				onDismiss = callback,
				onOpen = if flag2 then callback2 else nil,
				onTap = if flag2 then onTap else nil,
				reactions = reactions,
				reactionSize = ReactionSize.Medium,
				selectedReactions = selectedReactions,
				side = { position = PopoverSide.Top, offset = 8 },
				align = PopoverAlign.End,
				backgroundStyle = tokens.Color.OverMedia.OverMedia_100,
			}),
		})
	end

	return React.createElement(Popover.Root, { isOpen = isOpen }, {
		Anchor = React.createElement(Popover.Anchor, nil, { ReactButton = reactButton }),

		Content = React.createElement(Popover.Content, {
			side = { position = PopoverSide.Top, offset = 8 },
			align = PopoverAlign.End,
			hasArrow = false,
			radius = Radius.Circle,
			backgroundStyle = tokens.Color.OverMedia.OverMedia_100,
			onPressedOutside = callback,
		}, {
			ReactionPicker = React.createElement(ReactionPicker),
		}),
	})
end

return React.memo(ReactionButton)