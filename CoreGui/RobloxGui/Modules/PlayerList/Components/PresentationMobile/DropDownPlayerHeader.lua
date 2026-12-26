local CorePackages = game:GetService("CorePackages")

local Cryo = require(CorePackages.Packages.Cryo)
local Roact = require(CorePackages.Packages.Roact)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local UserLib = require(CorePackages.Workspace.Packages.UserLib)
local PlayerList = require(CorePackages.Workspace.Packages.PlayerList)

local useLayoutValues = PlayerList.Common.useLayoutValues

local withStyle = UIBlox.Style.withStyle

local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View
local Image = Foundation.Image
local Text = Foundation.Text

local parent = script.Parent.Parent
local connection = parent.Connection
local LayoutValues = require(connection.LayoutValues)
local WithLayoutValues = LayoutValues.WithLayoutValues
local UserProfiles = require(CorePackages.Workspace.Packages.UserProfiles)
local useVerifiedBadge = UserProfiles.Hooks.useVerifiedBadge

local EmojiTextLabel = UIBlox.Core.Text.EmojiTextLabel
local Emoji = UIBlox.App.Emoji.Enum.Emoji

local FFlagEnableVerifiedBadgeStore = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnableVerifiedBadgeStore

local _, result = pcall(function()
	return game:GetService("PlatformFriendsService")
end)

local DropDownPlayerHeader = Roact.PureComponent:extend("DropDownPlayerHeader")

DropDownPlayerHeader.validateProps = t.strictInterface({
	player = t.instanceIsA("Player"),
	transparency = t.any,
	contentVisible = t.boolean,

	layoutValues = t.optional(t.table),
	tokens = t.optional(t.table),
	showVerifiedBadge = t.optional(t.boolean),
	platformName = t.optional(t.string),
	platformProfileId = t.optional(t.string),
	canShowPlatformProfile = t.optional(t.boolean),
})

function DropDownPlayerHeader:render()
	return WithLayoutValues(function(data)
		return withStyle(function(props)
			data = self.props.layoutValues
			local tokens = self.props.tokens
			local size_3000 = tokens.Size.Size_3000
			local size_500 = tokens.Size.Size_500

			local player = self.props.player

			local v
			if FFlagEnableVerifiedBadgeStore then
				v = self.props.showVerifiedBadge
			else
				v = UserLib.Utils.isPlayerVerified(player)
			end

			local v2 = self.props.platformName and self.props.platformName ~= ""
			local canShowPlatformProfile = self.props.canShowPlatformProfile

			return Roact.createElement("TextButton", {
				BackgroundTransparency = 1,
				Text = "",

				Size = UDim2.new(1, 0, 0, data.DropDownHeaderSizeY),
				LayoutOrder = 0,
				Selectable = false,
			}, {
				Background = Roact.createElement("ImageLabel", {
					BackgroundTransparency = 1,
					Image = "rbxasset://textures/ui/PlayerList/NewAvatarBackground.png",
					ImageTransparency = self.props.transparency,
					Size = UDim2.new(1, 0, 0, data.DropDownHeaderBackgroundSize),
					Position = UDim2.new(0, 0, 1, 0),
					AnchorPoint = Vector2.new(0, 1),
				}, {
					TextContainerFrame = Roact.createElement("Frame", {
						Visible = self.props.contentVisible,
						BackgroundTransparency = 1,
						Size = UDim2.new(1, -size_3000, 1, 0),
						Position = UDim2.new(0, tokens.Size.Size_2700, 0, 0),
					}, {
						Layout = Roact.createElement("UIListLayout", {
							SortOrder = Enum.SortOrder.LayoutOrder,
							FillDirection = Enum.FillDirection.Vertical,
							Padding = UDim.new(0, 0),
							VerticalAlignment = Enum.VerticalAlignment.Center,
						}),

						DisplayName = v and Roact.createElement(EmojiTextLabel, {
							fontStyle = Cryo.Dictionary.join(props.Font.Header2, {
								Font = props.Tokens.Typography.TitleLarge.Font,
							}),
							colorStyle = props.Theme.TextEmphasis,
							fluidSizing = false,
							emoji = Emoji.Verified,
							maxSize = Vector2.new(data.PlayerDropDownSizeXMobile - size_3000, size_500),
							TextSize = data.DropDownHeaderDisplayNameTextSize,
							AutomaticSize = Enum.AutomaticSize.X,
							LayoutOrder = 1,
							Text = player.DisplayName,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextTruncate = Enum.TextTruncate.AtEnd,
							BackgroundTransparency = 1,
						}) or Roact.createElement("TextLabel", {
							LayoutOrder = 1,
							Size = UDim2.new(1, 0, 0, size_500),
							Text = player.DisplayName,
							FontFace = normalizeFontFace(props.Tokens.Typography.TitleLarge.Font),
							TextSize = data.DropDownHeaderDisplayNameTextSize,
							TextColor3 = props.Theme.TextEmphasis.Color,
							TextTransparency = props.Theme.TextEmphasis.Transparency,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextTruncate = Enum.TextTruncate.AtEnd,
							BackgroundTransparency = 1,
						}),

						PlayerName = Roact.createElement("TextLabel", {
							LayoutOrder = 2,
							Size = UDim2.new(1, 0, 0, size_500),
							Text = "@" .. player.Name,
							FontFace = normalizeFontFace(props.Tokens.Typography.CaptionLarge.Font),
							TextSize = data.DropDownHeaderPlayerNameTextSize,
							TextColor3 = props.Theme.TextMuted.Color,
							TextTransparency = props.Theme.TextMuted.Transparency,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextTruncate = Enum.TextTruncate.AtEnd,
							BackgroundTransparency = 1,
						}),

						PlatformName = v2 and Roact.createElement(
							View,
							{
								LayoutOrder = 3,
								tag = "row align-y-center gap-xsmall radius-small",
								Size = UDim2.new(1, 0, 0, size_500),
								onActivated = if canShowPlatformProfile
									then function()
										local platformProfileId = self.props.platformProfileId
										if result and platformProfileId and platformProfileId ~= "" then
											result:ShowProfile(platformProfileId)
										end
									end
									else nil,
							},
							{
								PlatformIcon = Roact.createElement(Image, {
									LayoutOrder = 1,
									Image = "rbxasset://textures/ui/Shell/Icons/PlatformLogo@3x.png",
									tag = "size-400",
									imageStyle = {
										Color3 = props.Theme.TextMuted.Color,
										Transparency = if canShowPlatformProfile then 0 else 0.4,
									},
								}),

								PlatformNameButton = Roact.createElement(Text, {
									LayoutOrder = 2,
									tag = "auto-y fill text-align-x-left text-truncate-end",
									Text = self.props.platformName,
									fontStyle = {
										Font = props.Font.CaptionHeader.Font,
										FontSize = data.DropDownHeaderPlayerNameTextSize,
									},
									textStyle = {
										Color3 = props.Theme.TextMuted.Color,
										Transparency = if canShowPlatformProfile
											then props.Theme.TextMuted.Transparency
											else math.clamp(props.Theme.TextMuted.Transparency + 0.3, 0, 1),
									},
								}),
							}
						),
					}),
				}),

				AvatarImage = Roact.createElement("ImageLabel", {
					Position = UDim2.new(0, tokens.Size.Size_1400, 0, 0),
					Size = UDim2.new(0, data.DropDownHeaderSizeY, 0, data.DropDownHeaderSizeY),
					AnchorPoint = Vector2.new(0.5, 0),
					BackgroundTransparency = 1,
					ImageTransparency = self.props.transparency,
					Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(player.UserId),
					ZIndex = 2,
				}),

				Divider = not self.props.lastButton and Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 1),
					Position = UDim2.new(0, 0, 1, 0),
					AnchorPoint = Vector2.new(0, 1),
					Visible = self.props.contentVisible,
					BackgroundTransparency = props.Theme.Divider.Transparency,
					BackgroundColor3 = props.Theme.Divider.Color,
					BorderSizePixel = 0,
					ZIndex = 3,
				}),
			})
		end)
	end)
end

local function DropDownPlayerHeader2(player)
	local layoutValues = useLayoutValues()
	local tokens = useTokens()
	local verifiedBadge = if FFlagEnableVerifiedBadgeStore then useVerifiedBadge(player.player) else nil

	local platformName
	local platformProfileId
	local userId = tostring(player.player.UserId)
	local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
		userIds = { userId },
		query = UserProfiles.Queries.userProfilesDisplayUserPlatformNamesByUserIds,
	})

	if userProfilesFetch.data then
		platformName = UserProfiles.Selectors.getPlatformNameFromId(userProfilesFetch.data, userId)
		platformProfileId = UserProfiles.Selectors.getPlatformProfileIdFromId(userProfilesFetch.data, userId)
	end

	local canShowPlatformProfile = game:GetEngineFeature("PlatformFriendsService")
		and game:GetEngineFeature("PlatformFriendsProfile")
		and result
		and result:IsProfileEnabled()
		and platformProfileId
		and platformProfileId ~= ""

	return Roact.createElement(DropDownPlayerHeader, Cryo.Dictionary.join(player, {
		layoutValues = layoutValues,
		tokens = tokens,
		showVerifiedBadge = if FFlagEnableVerifiedBadgeStore then verifiedBadge else nil,
		platformName = platformName,
		platformProfileId = platformProfileId,
		canShowPlatformProfile = canShowPlatformProfile,
	}))
end

return DropDownPlayerHeader2