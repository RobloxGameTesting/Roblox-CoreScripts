local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")

local parent = ServerDrivenUi.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ButtonVariant = Foundation.Enums.ButtonVariant
local Dialog = Foundation.Dialog
local Orientation = Foundation.Enums.Orientation

local function SduiDialog(props)
	local bodyText = props.bodyText or props.bodyComponent

	local onActivated = React.useCallback(function()
		if props.primaryButtonAction then
			props.primaryButtonAction()
			if props.primaryButtonSideEffectAction then
				props.primaryButtonSideEffectAction()
			end
		end
	end, { props.primaryButtonAction, props.primaryButtonSideEffectAction })

	local onActivated2 = React.useCallback(function()
		if props.secondaryButtonAction then
			props.secondaryButtonAction()
			if props.secondaryButtonSideEffectAction then
				props.secondaryButtonSideEffectAction()
			end
		end
	end, { props.secondaryButtonAction, props.secondaryButtonSideEffectAction })

	local actions
	if props.primaryButtonAction or props.primaryButtonText or props.primaryButtonIcon then
		actions = actions or {}
		table.insert(actions, {
			testId = "--sdui-dialog-primary-button",
			variant = ButtonVariant.Emphasis,
			text = props.primaryButtonText,
			icon = props.primaryButtonIcon,
			onActivated = onActivated,
			inputDelay = props.primaryButtonInputDelay,
		})
	end
	if props.secondaryButtonAction or props.secondaryButtonText or props.secondaryButtonIcon then
		actions = actions or {}
		table.insert(actions, {
			testId = "--sdui-dialog-secondary-button",
			variant = ButtonVariant.Standard,
			text = props.secondaryButtonText,
			icon = props.secondaryButtonIcon,
			onActivated = onActivated2,
			inputDelay = props.secondaryButtonInputDelay,
		})
	end

	return React.createElement(Dialog.Root, {
		size = props.size,
		onClose = props.onClose,
		disablePortal = props.disablePortal == nil or props.disablePortal,
		hasBackdrop = props.hasBackdrop == nil or props.hasBackdrop,
	}, {
		DialogTitle = props.titleText and React.createElement(Dialog.Title, {
			text = props.titleText,
		}) or nil,
		DialogMedia = props.image and React.createElement(Dialog.HeroMedia, {
			media = props.image,

			aspectRatio = if props.imageHeight ~= nil then props.imageAspectRatio else props.imageAspectRatio or 16 / 9,
			mediaStyle = props.imageStyle,
			height = props.imageHeight,
			scaleType = props.imageScaleType,
		}) or nil,
		DialogContent = bodyText and React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				BodyContent = if props.bodyComponent
					then props.bodyComponent
					elseif props.bodyText then React.createElement(Dialog.Text, {
						Text = props.bodyText,
					})
					else nil,
			}
		) or nil,

		DialogActions = actions and React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = actions,
			label = props.actionsLabel,
			orientation = props.actionsOrientation or Orientation.Horizontal,
		}) or nil,
	})
end

return React.memo(SduiDialog)