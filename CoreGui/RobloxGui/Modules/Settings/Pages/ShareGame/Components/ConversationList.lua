local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local HttpRbxApiService = game:GetService("HttpRbxApiService")

local config = require(CorePackages.Packages.LuaSocialLibrariesDeps).SocialLibraries.config({})
local sortFriendsByCorrectedPresenceAndRank = config.User.sortFriendsByCorrectedPresenceAndRank

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local Modules = CoreGui.RobloxGui.Modules
local ShareGame = RobloxGui.Modules.Settings.Pages.ShareGame

local Theme = require(Modules.Settings.Theme)
local Constants = require(ShareGame.Constants)
local GameInviteEvents = require(CorePackages.Workspace.Packages.GameInvite).GameInviteEvents
local ConversationEntry = require(ShareGame.Components.ConversationEntry)
local InviteListEntry = require(ShareGame.Components.InviteListEntry)
local FriendsErrorPage = require(ShareGame.Components.FriendsErrorPage)
local InviteUserIdToPlaceId = require(ShareGame.Thunks.InviteUserIdToPlaceId)
local InviteUserIdToPlaceIdCustomized = require(ShareGame.Thunks.InviteUserIdToPlaceIdCustomized)
local NewInviteMenuExperimentManager = require(ShareGame.NewInviteMenuExperimentManager)
local LoadingFriendsPage = require(ShareGame.Components.LoadingFriendsPage)
local NoFriendsPage = require(ShareGame.Components.NoFriendsPage)
local PlayerSearchPredicate = require(CoreGui.RobloxGui.Modules.InGameMenu.Utility.PlayerSearchPredicate)

local GetFFlagAbuseReportAnalyticsHasLaunchData = require(Modules.Settings.Flags.GetFFlagAbuseReportAnalyticsHasLaunchData)
local GetFFlagEnableNewInviteMenu = require(Modules.Flags.GetFFlagEnableNewInviteMenu)
local GetFFlagEnableNewInviteSendEndpoint = require(Modules.Flags.GetFFlagEnableNewInviteSendEndpoint)

local userModel = require(CorePackages.Workspace.Packages.UserLib).Models.UserModel

local httpRequest = require(Modules.Common.httpRequest)

local memoize = require(CorePackages.Workspace.Packages.AppCommonLib).memoize

local retrievalStatus = require(CorePackages.Workspace.Packages.Http).Enum.RetrievalStatus

local GetFFlagInviteListRerank = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagInviteListRerank

local getTranslator = require(ShareGame.getTranslator)
local translator = getTranslator()

local font = Theme.font(Enum.Font.SourceSans)
local GRAY3 = Constants.Color.GRAY3
local textSize = Theme.textSize(19)

local byPresence = {
	[userModel.PresenceType.ONLINE] = 3,
	[userModel.PresenceType.IN_GAME] = 2,
	[userModel.PresenceType.IN_STUDIO] = 1,
	[userModel.PresenceType.OFFLINE] = 0,
}

local config2 = {
	SORT_BY_FREQUENCY = 1,
	SORT_BY_PRESENCE_AND_FREQUENCY = 2,
}

local ConversationList = Roact.PureComponent:extend("ConversationList")
ConversationList.defaultProps = {
	entryHeight = 62,
	entryPadding = 16,
}

function ConversationList:init()
	self.scrollingRef = Roact.createRef()
	function self.inviteUser(p: string)
		return self.props.inviteUser(
			p,
			self.props.analytics,
			self.props.trigger,
			self.props.inviteMessageId,
			self.props.launchData
		)
	end
end

function ConversationList:render()
	local analytics = self.props.analytics
	local children = self.props[Roact.Children] or {}

	local entryHeight = self.props.entryHeight
	local entryPadding = self.props.entryPadding

	local friends = self.props.friends
	local friendsRetrievalStatus = self.props.friendsRetrievalStatus
	local layoutOrder = self.props.layoutOrder
	local size = self.props.size
	local zIndex = self.props.zIndex
	local topPadding = self.props.topPadding

	local invites = self.props.invites
	local inviteUser = self.props.inviteUser
	local searchText = self.props.searchText

	if GetFFlagEnableNewInviteSendEndpoint() then
		inviteUser = self.inviteUser
	end

	local fFlagEnableNewInviteMenu = GetFFlagEnableNewInviteMenu()

	children.RowListLayout = Roact.createElement("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, entryPadding),
	})

	local count = 0

	for layoutOrder2, user in ipairs(friends) do
		local visible = PlayerSearchPredicate(searchText, user.name, user.displayName)

		if fFlagEnableNewInviteMenu then
			children["User-" .. tostring(layoutOrder2)] = Roact.createElement(InviteListEntry, {
				analytics = analytics,
				user = user,
				visible = visible,
				layoutOrder = layoutOrder2,
				inviteUser = inviteUser,
				inviteStatus = invites[user.id],
				isFullRowActivatable = UserInputService.GamepadEnabled,
				trigger = self.props.trigger,
				inviteMessageId = self.props.inviteMessageId,
				launchData = self.props.launchData,
			})
		else
			children["User-" .. tostring(layoutOrder2)] = Roact.createElement(ConversationEntry, {
				analytics = analytics,
				visible = visible,
				size = UDim2.new(1, 0, 0, entryHeight),
				layoutOrder = layoutOrder2,
				zIndex = zIndex,
				title = user.displayName,
				subtitle = "@" .. user.name,
				presence = user.presence,
				users = { user },
				inviteUser = inviteUser,
				inviteStatus = invites[user.id],
			})
		end

		if visible then
			count += 1
		end
	end

	if #friends == 0 or friendsRetrievalStatus == retrievalStatus.Fetching then
		local v = LoadingFriendsPage

		if friendsRetrievalStatus == retrievalStatus.Done then
			v = NoFriendsPage
		elseif friendsRetrievalStatus == retrievalStatus.Failed then
			v = FriendsErrorPage
		end

		return Roact.createElement(v, {
			BorderSizePixel = 0,
			LayoutOrder = layoutOrder,
			Position = UDim2.new(0, 0, 0, topPadding),
			ZIndex = zIndex,
		})
	end
	if count == 0 then
		return Roact.createElement("TextLabel", {
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
			Font = font,
			Size = UDim2.new(1, 0, 0, entryHeight),
			Text = translator:FormatByKey("Feature.SettingsHub.Label.InviteSearchNoResults"),
			TextColor3 = GRAY3,
			TextSize = textSize,
			TextTransparency = 0.22,
			ZIndex = zIndex,
			Position = UDim2.new(0, 0, 0, topPadding),
		})
	end

	return Roact.createElement("ScrollingFrame", {
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		Size = size,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 0, topPadding),
		CanvasSize =
			if fFlagEnableNewInviteMenu then UDim2.new() else UDim2.new(0, 0, 0, count * (entryHeight + entryPadding)),
		AutomaticCanvasSize = if fFlagEnableNewInviteMenu then Enum.AutomaticSize.Y else nil,
		ScrollBarThickness = 0,
		ZIndex = zIndex,
		Selectable = false,
		[Roact.Ref] = self.scrollingRef,
	}, children)
end

local function handleBinding(p)
	if GetFFlagEnableNewInviteMenu() and not UserInputService.GamepadEnabled then
		return
	end

	local value = p.scrollingRef:getValue()
	if value and value:FindFirstAncestorOfClass("ScreenGui").Enabled and GuiService.SelectedCoreObject == nil then
		GuiService:AddSelectionParent("invitePrompt", value)
		for _, guiObject in ipairs(value:GetChildren()) do
			if guiObject:IsA("GuiObject") and guiObject.LayoutOrder == 1 then
				GuiService.SelectedCoreObject = guiObject
				return
			end
		end
	end
end

ConversationList.didUpdate = handleBinding

if GetFFlagEnableNewInviteSendEndpoint() then
	function ConversationList:didMount()
		if self.props.analytics and self.props.trigger == Constants.Triggers.GameMenu then
			local isLaunchDataProvided = self.props.launchData ~= nil and self.props.launchData ~= ""
			self.props.analytics:sendEvent(
				self.props.trigger,
				GameInviteEvents.ModalOpened,
				if GetFFlagAbuseReportAnalyticsHasLaunchData() then { isLaunchDataProvided = isLaunchDataProvided } else nil
			)
		end

		handleBinding(self)
	end
else
	ConversationList.didMount = handleBinding
end

local memoize2 = memoize(function(items)
	local result = {}
	local function friendPreference(a, b): boolean
		local entry = byPresence[a.presence]
		local entry2 = byPresence[b.presence]

		if entry == entry2 then
			return a.name:lower() < b.name:lower()
		end
		return entry > entry2
	end

	for _, item in pairs(items) do
		if item.isFriend then
			result[#result + 1] = item
		end
	end

	table.sort(result, friendPreference)

	return result
end)

local memoize3 = memoize(function(items)
	local result = {}
	for _, item in pairs(items) do
		if item.isFriend then
			result[#result + 1] = item
		end
	end

	table.sort(result, sortFriendsByCorrectedPresenceAndRank)

	return result
end)

local memoize4 = memoize(function(items)
	local result = {}
	local function friendPreference(a, b): boolean
		local friendFrequentRank = tonumber(a.friendFrequentRank) or 0
		local friendFrequentRank2 = tonumber(b.friendFrequentRank) or 0

		if friendFrequentRank == friendFrequentRank2 then
			return a.name:lower() < b.name:lower()
		end
		return friendFrequentRank < friendFrequentRank2
	end

	for _, item in pairs(items) do
		if item.isFriend then
			result[#result + 1] = item
		end
	end

	table.sort(result, friendPreference)

	return result
end)

local function _()
	local inviteListSortOrder = NewInviteMenuExperimentManager.default:getInviteListSortOrder() or 0

	if inviteListSortOrder == 1 then
		return memoize4
	elseif inviteListSortOrder == 2 then
		return memoize3
	end

	return memoize2
end

local UNSTABLE_connect2 = RoactRodux.UNSTABLE_connect2(function(data, _)
	local currentMemoize = memoize2

	if GetFFlagInviteListRerank() then
		local inviteListSortOrder = NewInviteMenuExperimentManager.default:getInviteListSortOrder() or 0

		if inviteListSortOrder == config2.SORT_BY_FREQUENCY then
			currentMemoize = memoize4
		elseif inviteListSortOrder == config2.SORT_BY_PRESENCE_AND_FREQUENCY then
			currentMemoize = memoize3
		else
			currentMemoize = memoize2
		end
	end

	return {
		friends = currentMemoize(data.Users),
		friendsRetrievalStatus = data.Friends.retrievalStatus[tostring(Players.LocalPlayer.UserId)],
		invites = data.Invites,
	}
end, function(callback)
	return {
		inviteUser = function(p: string, userId, p2: string, p3: string?, p4: string?)
			local result = httpRequest(HttpRbxApiService)
			local placeId = tostring(game.PlaceId)

			if GetFFlagEnableNewInviteSendEndpoint() then
				return callback(
					InviteUserIdToPlaceIdCustomized(
						result,
						p,
						placeId,
						userId,
						p2,
						p3,
						p4
					)
				)
			end
			return callback(InviteUserIdToPlaceId(result, p, placeId))
		end,
	}
end)

return UNSTABLE_connect2(ConversationList)