local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)

local CursorType = Foundation.Enums.CursorType
local useCursor = Foundation.Hooks.useCursor

local FFlagAXResetAvatarButton = AvatarExperienceFlags.FFlagAXResetAvatarButton

local FFlagAXRobuxBalanceAndPhotoboothButtonOverMedia = AvatarExperienceFlags.FFlagAXRobuxBalanceAndPhotoboothButtonOverMedia

local forwardRef = React.forwardRef(function(props, ref)
	local tokens = Foundation.Hooks.useTokens()

	local selectionImageObject = useCursor(CursorType.SmallPill)
	local state, setState = React.useBinding(false)

	local callback = React.useCallback(
		function(p)
			if p == Foundation.Enums.ControlState.Default then
				setState(false)
			elseif p == Foundation.Enums.ControlState.Hover then
				setState(true)
			end
		end,
		{}
	)

	return React.createElement(Foundation.View, {
		tag = FFlagAXResetAvatarButton
			and "row auto-xy align-y-center radius-circle padding-x-large gap-xsmall size-0-1000"
			or "row auto-xy align-y-center radius-circle padding-x-large gap-xsmall size-0-1100",
		testId = "RobuxBalance",

		ref = ref,
		onActivated = props.onActivated,
		onStateChanged = if FFlagAXRobuxBalanceAndPhotoboothButtonOverMedia then nil else callback,

		backgroundStyle = if FFlagAXRobuxBalanceAndPhotoboothButtonOverMedia
			then tokens.Color.OverMedia.OverMedia_0
			else state:map(function(value)
				if value then
					return tokens.Color.Shift.Shift_200
				end
				return tokens.Color.Surface.Surface_0
			end),
		stateLayer = if FFlagAXRobuxBalanceAndPhotoboothButtonOverMedia
			then nil
			else { affordance = Foundation.Enums.StateLayerAffordance.None },
		selection = {
			Selectable = true,
			SelectionImageObject = selectionImageObject,
			NextSelectionLeft = props.NextSelectionLeft,
		},
	}, {
		RobuxBalanceIcon = React.createElement(Foundation.Icon, {
			name = "robux",
			style = tokens.Color.ActionStandard.Foreground,
			size = Foundation.Enums.IconSize.Small,
			LayoutOrder = 1,
			testId = "RobuxBalanceIcon",
		}),
		RobuxBalanceText = React.createElement(Foundation.Text, {
			tag = "auto-xy",
			testId = "RobuxBalanceText",
			Text = props.text,
			textStyle = tokens.Color.Content.Emphasis,
			fontStyle = tokens.Typography.LabelMedium,
			LayoutOrder = 2,
			selection = { Selectable = false },
		}),
	})
end)

return forwardRef