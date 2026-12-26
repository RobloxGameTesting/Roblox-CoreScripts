local VerifiedBadges = script:FindFirstAncestor("VerifiedBadges")

local parent = VerifiedBadges.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useLocalization = require(parent.Localization).Hooks.useLocalization

local constants = require(VerifiedBadges.constants)

local udim = UDim.new(0, 24)
local udim_2 = UDim.new(0, 12)

local function selectScreenSize(p)
	return p.ScreenSize
end

local function AboutVerifiedBadgeModal(props)
	local style = UIBlox.Core.Style.useStyle()
	local screenSize = useSelector(selectScreenSize)

	local localization = useLocalization({
		titleText = "Feature.ProfileBadges.VerifiedBadgeInfoTitle",
		bodyText = "Feature.ProfileBadges.VerifiedBadgeInfo",
		learnMoreText = "Feature.ProfileBadges.VerifiedBadgeInfoLink",
	})

	local onCloseClicked = React.useCallback(function()
		if props.onClose then
			props.onClose()
		end
	end, { props })

	local onActivated = React.useCallback(function()
		if props.onConfirm then
			props.onConfirm()
		end
	end, { props })

	return React.createElement(UIBlox.App.Dialog.Modal.PartialPageModal, {
		title = localization.titleText,
		screenSize = screenSize,
		buttonStackProps = {
			buttons = {
				{
					buttonType = UIBlox.App.Button.Enum.ButtonType.PrimarySystem,
					props = {
						onActivated = onActivated,
						text = localization.learnMoreText,
					},
				},
			},
		},
		contentPadding = udim,
		onCloseClicked = onCloseClicked,
	}, {
		Wrapper = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, {
			Layout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = udim_2,
			}),

			Padding = React.createElement("UIPadding", {
				PaddingTop = udim_2,
				PaddingBottom = udim_2,
			}),

			Icon = React.createElement(UIBlox.App.Text.StyledTextLabel, {
				layoutOrder = 1,
				text = constants.VERIFIED_EMOJI,
				fontStyle = style.Font.Title,
				colorStyle = style.Theme.TextEmphasis,
				automaticSize = Enum.AutomaticSize.XY,
				fluidSizing = false,
			}),

			Body = React.createElement(UIBlox.App.Text.StyledTextLabel, {
				layoutOrder = 2,
				text = localization.bodyText,
				fontStyle = style.Font.Body,
				colorStyle = style.Theme.TextMuted,
				size = UDim2.fromScale(1, 0),
				automaticSize = Enum.AutomaticSize.Y,
				fluidSizing = false,
			}),
		}),
	})
end

return AboutVerifiedBadgeModal