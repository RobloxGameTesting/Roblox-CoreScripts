local parent = script.Parent.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local Foundation = require(parent2.Foundation)
local Style = require(parent2.Style)
local SharedFlags = require(parent2.SharedFlags)
local SocialCommon = require(parent2.SocialCommon)
local UIBlox = require(parent2.UIBlox)
local FFlagSocialPlayIarcRatingLogo = SharedFlags.FFlagSocialPlayIarcRatingLogo
local useDesignTokens = Style.useDesignTokens
local PlayerName = UIBlox.App.Indicator.PlayerName
local PlayerContext = UIBlox.App.Indicator.PlayerContext
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local View = Foundation.View
local appendIarcRatingIcon = SocialCommon.Components.appendIarcRatingIcon

local function PlayerContextualMenuHeader(props)
	local designTokens = useDesignTokens(function(p)
		return {
			contextTextSpacing = p.Size.Size_150,
			joinEventSpacing = p.Size.Size_300,
			padding = p.Size.Size_400,
			joinEventButtonHeight = p.Size.Size_1200,
			iarcRatingIconHeight = if FFlagSocialPlayIarcRatingLogo then p.Size.Size_1300 else nil,
		}
	end)

	local function fn()
		if props.renderJoinEventButton or props.joinEventText then
			return React.createElement("Frame", {
				LayoutOrder = 5,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
				}),
				JoinEventSpacing = React.createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = 4,
					Size = UDim2.new(1, 0, 0, designTokens.joinEventSpacing),
				}),
				JoinButton = if props.renderJoinEventButton
					then props.renderJoinEventButton()
					else React.createElement(Button, {
						buttonType = ButtonType.PrimaryContextual,
						onActivated = props.joinEventOnActivated,
						isLoading = false,
						size = UDim2.new(1, 0, 0, designTokens.joinEventButtonHeight),
						text = props.joinEventText,
						layoutOrder = 5,
					}),
			})
		end
		return nil
	end

	local v = FFlagSocialPlayIarcRatingLogo and props.iarcRatingIcon ~= nil and props.iarcRatingIconAspectRatio ~= nil
	local playerName = React.createElement(PlayerName, {
		automaticSize = Enum.AutomaticSize.XY,
		displayNameItem = props.displayNameItem,
		layoutOrder = 1,
		userNameItem = props.userNameItem,
		vendorNameItem = props.vendorNameItem,
	})
	local contextTextSpacing
	if props.contextText then
		contextTextSpacing = React.createElement("Frame", {
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, designTokens.contextTextSpacing),
		})
	end

	local playerContext
	if props.contextText then
		playerContext = React.createElement(PlayerContext, {
			icon = props.contextIcon,
			iconColor = props.contextIconColor,
			iconTransparency = props.contextIconTransparency,
			text = props.contextText,
			layoutOrder = 3,
			Selectable = false,
		})
	end

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		[React.Change.AbsoluteSize] = function(guiObject)
			props.onHeaderHeightChanged(guiObject.AbsoluteSize.Y)
		end,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
		}),
		UIPadding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, designTokens.padding),
			PaddingBottom = UDim.new(0, designTokens.padding),
			PaddingLeft = UDim.new(0, designTokens.padding),
			PaddingRight = UDim.new(0, designTokens.padding),
		}),
		HeaderInfoRow = if FFlagSocialPlayIarcRatingLogo and props.contextText and v
			then React.createElement(
				View,
				{
					tag = "row align-y-center gap-small size-full-0 auto-y",
					LayoutOrder = 1,
				},
				appendIarcRatingIcon({
					HeaderInfoColumn = React.createElement(
						View,
						{ tag = "col fill auto-y", LayoutOrder = 1 },
						{
							PlayerName = playerName,
							ContextTextSpacing = contextTextSpacing,
							PlayerContext = playerContext,
						}
					),
				}, props.iarcRatingIcon, props.iarcRatingIconAspectRatio, designTokens.iarcRatingIconHeight)
			)
			else nil,

		PlayerName = if not FFlagSocialPlayIarcRatingLogo or not props.contextText or not v then playerName else nil,

		ContextTextSpacing =
			if not FFlagSocialPlayIarcRatingLogo or not props.contextText or not v then contextTextSpacing else nil,

		PlayerContext =
			if not FFlagSocialPlayIarcRatingLogo or not props.contextText or not v then playerContext else nil,

		JoinButton = fn(),
	})
end

return PlayerContextualMenuHeader