local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local memo = React.memo

local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local enum = UIBlox.App.Button.Enum
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local useIsInExperience = require(AppChat.Hooks.useIsInExperience)

local SocialLibraries = require(AppChat.SocialLibraries)
local Info = SocialLibraries.Components.AlertViews.Info
local Warning = SocialLibraries.Components.AlertViews.Warning

local v = {
	titleText = "",
	cancelAlertText = "",
	bodyText = "",
	isButtonDisabled = false,
	screenSize = Vector2.new(1000, 1000),

	onActivated = function() end,
	onDismissed = function() end,
}

local function PartialModal(p)
	local union = Cryo.Dictionary.union(v, p)
	local style = useStyle()
	local style2 = union.style or style

	local size_600 = style2.Tokens.Size.Size_600
	local lineHeight_140 = style2.Tokens.LineHeight.LineHeight_140

	local isInExperience = useIsInExperience()
	if isInExperience then
		local v2 = if union.actionText then Warning else Info

		local cancelAlertText = if union.actionText then union.cancelAlertText else nil
		local text = if union.actionText then union.actionText else union.cancelAlertText
		return React.createElement(v2, {
			titleText = union.titleText,
			bodyText = union.bodyText,
			cancelText = cancelAlertText,
			confirmText = text,
			screenSize = union.screenSize,

			soakAreaColor3 = Color3.fromRGB(25, 25, 25),
			soakAreaTransparency = 0.8,

			width = UDim.new(0.8, 0),
			displayFailed = false,

			onActivated = union.onActivated,
			onModalClose = union.onDismissed,
		})
	end
	return React.createElement(PartialPageModal, {
		title = union.titleText,
		buttonStackProps = if union.actionText
			then {
				buttons = {
					{
						buttonType = enum.ButtonType.PrimarySystem,
						props = {
							onActivated = union.onActivated,
							text = union.actionText,
							isDisabled = union.isButtonDisabled,
						},
					},
				},
			}
			else nil,

		screenSize = union.screenSize,
		onCloseClicked = union.onDismissed,
	}, {
		Body = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
		}, {
			ContentPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, size_600 / 2),
				PaddingBottom = if union.actionText then UDim.new(0, size_600) else nil,
			}),
			Body = React.createElement(StyledTextLabel, {
				text = union.bodyText,
				textXAlignment = Enum.TextXAlignment.Left,
				fontStyle = style2.Font.Body,
				lineHeight = lineHeight_140,
				colorStyle = style2.Theme.TextDefault,
				size = UDim2.fromScale(1, 0),
				automaticSize = Enum.AutomaticSize.Y,
				fluidSizing = false,
			}),
		}),
	})
end

return memo(PartialModal)