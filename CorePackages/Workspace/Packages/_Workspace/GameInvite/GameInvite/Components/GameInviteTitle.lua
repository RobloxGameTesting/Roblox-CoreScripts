local GameInvite = script:FindFirstAncestor("GameInvite")
local Components = GameInvite.Components
local Context = GameInvite.Context
local parent = GameInvite.Parent
local utils = GameInvite.utils

local FriendsMenu = require(parent.FriendsMenu)
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local GetTextSize = require(parent.Style).GetTextSize
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local DeviceInfo = require(parent.NotificationsCommon).DeviceInfo
local IsVRAppBuild = require(parent.AppCommonLib).IsVRAppBuild

local FriendsMenuSearch = FriendsMenu.FriendsMenuSearch
local FriendsListContext = FriendsMenu.FriendsListContext
local InviteFriendContext = FriendsMenu.InviteFriendContext

local GameInviteAnalyticsManager = require(GameInvite.analytics.GameInviteAnalyticsManager)
local GameInviteModalManager = require(GameInvite.GameInviteModalManager)
local ShareGameInviteLink = require(Components.ShareGameInviteLink)
local isExperienceOlderThanOneWeek = require(utils.isExperienceOlderThanOneWeek)
local gameInviteModalType = require(GameInvite.gameInviteModalType)
local LocalizationHelper = require(parent.NotificationsCommon).LocalizationHelper
local GameInviteConstants = require(GameInvite.GameInviteConstants)
local shouldShowJoinCta = require(utils.shouldShowJoinCta)
local FFlagGameInviteInExpJoinCta = require(GameInvite.Flags.FFlagGameInviteInExpJoinCta)
local isGameInviteJoinForPioneerEnabled = require(parent.NotificationsCommon).isGameInviteJoinForPioneerEnabled

local GameInviteModalLayoutContext = require(Context.GameInviteModalLayoutContext)
local GameDetailsContext = require(Context.GameDetailsContext)

local useStyle = UIBlox.Core.Style.useStyle
local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton
local Images = UIBlox.App.ImageSet.Images
local getLocalizedStrings = LocalizationHelper.getLocalizedStrings
local useAppPolicy = UniversalAppPolicy.useAppPolicy

local SharedFlags = require(parent.SharedFlags)
local GetFFlagEnableGameInviteModalVRSupport = SharedFlags.GetFFlagEnableGameInviteModalVRSupport
local FFlagAlignSideSheetWindowCloseRight = SharedFlags.FFlagAlignSideSheetWindowCloseRight

local isSideSheetEnabled =
	if FFlagAlignSideSheetWindowCloseRight then require(parent.InExperienceSideSheetUtils.isSideSheetEnabled) else false

local TitleIconSize = GameInviteConstants.Layout.TitleIconSize
local SidePadding = GameInviteConstants.Layout.SidePadding

local iconsnavigationclose = Images["icons/navigation/close"]
local iconsmenusearch = Images["icons/menu/search"]

local v = {
	cancelText = "Feature.SettingsHub.Action.CancelSearch",
	inviteFriends = "CoreScripts.InGameMenu.PageTitle.InviteFriends",
	joinOrInviteFriends = (FFlagGameInviteInExpJoinCta or isGameInviteJoinForPioneerEnabled)
		and "CoreScripts.InGameMenu.PageTitle.JoinOrInviteFriends"
		or nil,
	copyLink = "Feature.SocialShare.Action.CopyLink",
}

local function fn(gameDetails, console: boolean, appPolicy: boolean)
	if GetFFlagEnableGameInviteModalVRSupport() then
		return not IsVRAppBuild()
			and appPolicy
			and not console
			and gameDetails
			and gameDetails.isCoreScript
			and gameDetails.serverType == "StandardServer"
			and isExperienceOlderThanOneWeek(gameDetails.gameDetails)
	end

	return not console
		and appPolicy
		and gameDetails
		and gameDetails.isCoreScript
		and gameDetails.serverType == "StandardServer"
		and isExperienceOlderThanOneWeek(gameDetails.gameDetails)
end

local function GameInviteTitle(props)
	local style = useStyle()
	local gameInviteModalLayout = React.useContext(GameInviteModalLayoutContext)
	local gameDetails = React.useContext(GameDetailsContext)
	local friendsList = React.useContext(FriendsListContext)
	local inviteFriend = React.useContext(InviteFriendContext)

	local state, setState = React.useState(false)
	local localizedStrings = getLocalizedStrings(v)

	local inviteFriends = if (FFlagGameInviteInExpJoinCta or isGameInviteJoinForPioneerEnabled) and shouldShowJoinCta(gameDetails)
		then localizedStrings.joinOrInviteFriends
		else localizedStrings.inviteFriends

	local searchFriends = friendsList.searchFriends

	local appPolicy = useAppPolicy(function(p)
		return p.getExperienceInviteShareLinkEnabled()
	end)

	local isCompact = gameInviteModalLayout.modalMode == "compact"
	local isFullWidth = gameInviteModalLayout.isFullWidth
	local desktopDevice = DeviceInfo.isDesktopDevice()
	local console = DeviceInfo.isConsole()
	local result = fn(gameDetails, console, appPolicy)
	local isFullSize = desktopDevice and not isFullWidth

	local textSize = style.Font.BaseSize * style.Font.Header2.RelativeSize
	local textSize2 = style.Font.BaseSize * style.Font.Body.RelativeSize

	local textSize3 = GetTextSize(
		localizedStrings.copyLink,
		textSize,
		style.Tokens.Typography.TitleLarge.Font,
		Vector2.new(300 - TitleIconSize, math.huge),
		{ addTemporaryPadding = false }
	)
	local udim
	local xOffset = 0
	if result then
		if desktopDevice and isFullSize then
			local xOffset2 = math.ceil(textSize3.X) + 10
			udim = UDim2.new(0, xOffset2, 1, 0)
			xOffset += xOffset2
		else
			udim = UDim2.new(0, TitleIconSize, 0, TitleIconSize)
			xOffset += TitleIconSize
		end
	end

	if isCompact then
		xOffset += TitleIconSize
	end
	if isCompact and result then
		xOffset += 4
	end

	local v2 = FFlagAlignSideSheetWindowCloseRight
		and isSideSheetEnabled
		and gameDetails.isCoreScript
		and gameDetails.trigger == GameInviteConstants.Triggers.GameMenu
		and not props.hideCloseButton
	if v2 then
		if xOffset > 0 then
			xOffset += 4
		end
		xOffset += TitleIconSize
	end

	local function fn2()
		GameInviteModalManager:closeModal(inviteFriend.getMaxRecipientRowNum())
	end

	local function fn3()
		setState(true)
	end

	local function fn4() -- 1 equivalent call inferred from this helper
		setState(false)
		searchFriends("")
	end

	if not isCompact and state then
		fn4() -- inferred equivalent call
	end

	local result2 = React.useMemo(
		function()
			return {
				UIPadding = React.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, SidePadding),
					PaddingRight = UDim.new(0, SidePadding),
				}),
				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
				LeftActionContainer = React.createElement("Frame", {
					Size = UDim2.new(0, xOffset, 1, 0),
					LayoutOrder = 0,
					BackgroundTransparency = 1,
				}, {
					UIListLayout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						Padding = UDim.new(0, 4),
					}),
					CloseButton = if not props.hideCloseButton and not v2
						then React.createElement(ImageSetButton, {
							BackgroundTransparency = 1,
							Size = UDim2.new(0, TitleIconSize, 0, TitleIconSize),
							[React.Event.Activated] = fn2,
							Image = iconsnavigationclose,
							ImageColor3 = style.Theme.IconEmphasis.Color,
							ImageTransparency = style.Theme.IconEmphasis.Transparency,
							BorderSizePixel = 0,
						})
						else nil,
				}),

				Title = React.createElement("TextLabel", {
					BackgroundTransparency = 1,
					Text = inviteFriends,
					TextSize = textSize,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Center,
					TextColor3 = style.Theme.TextEmphasis.Color,
					FontFace = normalizeFontFace(style.Tokens.Typography.TitleLarge.Font),
					Size = UDim2.new(1, xOffset * 2 * -1, 1, 0),
					LayoutOrder = 1,
				}),
				RightActionContainer = React.createElement("Frame", {
					Size = UDim2.new(0, xOffset, 1, 0),
					LayoutOrder = 2,
					BackgroundTransparency = 1,
				}, {
					UIListLayout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						HorizontalAlignment = Enum.HorizontalAlignment.Right,
						Padding = UDim.new(0, 4),
					}),
					SearchButton = isCompact and React.createElement(ImageSetButton, {
						LayoutOrder = 0,
						BackgroundTransparency = 1,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Size = UDim2.new(0, TitleIconSize, 0, TitleIconSize),
						[React.Event.Activated] = fn3,
						Image = iconsmenusearch,
						ImageColor3 = style.Theme.IconEmphasis.Color,
						ImageTransparency = style.Theme.IconEmphasis.Transparency,
						BorderSizePixel = 0,
					}) or nil,
					ShareGameInviteLink = result and React.createElement(ShareGameInviteLink, {
						layoutOrder = 1,
						isDesktop = desktopDevice,
						isFullSize = isFullSize,
						size = udim,
					}) or nil,
					CloseButton = if v2
						then React.createElement(ImageSetButton, {
							LayoutOrder = 2,
							BackgroundTransparency = 1,
							Size = UDim2.new(0, TitleIconSize, 0, TitleIconSize),
							[React.Event.Activated] = fn2,
							Image = iconsnavigationclose,
							ImageColor3 = style.Theme.IconEmphasis.Color,
							ImageTransparency = style.Theme.IconEmphasis.Transparency,
							BorderSizePixel = 0,
						})
						else nil,
				}),
			}
		end,
		{ state, isFullSize, isCompact, result, desktopDevice, inviteFriends, v2 }
	)

	local result3 = React.useMemo(function()
		return {
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				Padding = UDim.new(0, 4),
			}),
			SearchBox = React.createElement(FriendsMenuSearch, {
				layoutOrder = 0,
				size = UDim2.new(1, -120, 1, -20),
				focusElement = true,
				onFocus = function()
					GameInviteAnalyticsManager:onSearchFocused()
				end,
			}),
			CancelButton = React.createElement("TextButton", {
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.new(0, 100, 1, 0),
				TextSize = textSize2,
				TextColor3 = style.Theme.UIDefault.Color,
				Text = localizedStrings.cancelText,
				FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
				[React.Event.Activated] = fn4,
			}),
		}
	end, { state })

	local children = if state then result3 else result2
	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 1),
		LayoutOrder = props.layoutOrder,
		Position = UDim2.new(0, 0, 1, 0),
		Size = props.size,
	}, children)
end

return GameInviteTitle