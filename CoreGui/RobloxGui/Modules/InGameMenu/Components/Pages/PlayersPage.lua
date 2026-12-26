local Players = game:GetService("Players")
local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox
local Cryo = InGameMenuDependencies.Cryo
local RoactRodux = InGameMenuDependencies.RoactRodux
local t = InGameMenuDependencies.t

local Foundation = require(CorePackages.Packages.Foundation)
local FFlagCoreUiMigrateUIBloxToFoundation = require(CorePackages.Workspace.Packages.SharedFlags).FFlagCoreUiMigrateUIBloxToFoundation

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local v =
	if FFlagCoreUiMigrateUIBloxToFoundation then Foundation.Enums.CursorType else UIBlox.App.SelectionImage.CursorKind

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle
local Images = UIBlox.App.ImageSet.Images

local Package = script.Parent.Parent.Parent

local withLocalization = require(Package.Localization.withLocalization)

local Flags = Package.Flags
local GetFFlagIGMGamepadSelectionHistory = require(Flags.GetFFlagIGMGamepadSelectionHistory)
local FocusHandler = require(script.Parent.Parent.Connection.FocusHandler)
local VoiceIndicator = require(RobloxGui.Modules.VoiceChat.Components.VoiceIndicator)
local Constants = require(RobloxGui.Modules.VoiceChat.Constants)

local PlayerLabelV2 = require(Package.Components.PlayerLabelV2)
local PlayerContextualMenu = require(Package.Components.PlayerContextualMenu)

local FFlagLuaMenuPerfImprovements = require(Package.Flags.FFlagLuaMenuPerfImprovements)

local PageNavigationWatcher = require(Package.Components.PageNavigationWatcher)
local Divider = require(Package.Components.Divider)

local BarOnTopScrollingFrame = require(Package.Components.BarOnTopScrollingFrame)
local Page = require(Package.Components.Page)

local CloseMenu = require(Package.Thunks.CloseMenu)

local Assets = require(Package.Resources.Assets)

local ResourcesConstants = require(Package.Resources.Constants)
local SendAnalytics = require(Package.Utility.SendAnalytics)

local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default
local BlockingUtility = require(CorePackages.Workspace.Packages.BlockingUtility)
local UnblockPlayer = require(RobloxGui.Modules.PlayerList.Thunks.UnblockPlayer)
local TrustAndSafety = require(RobloxGui.Modules.TrustAndSafety)
local onBlockButtonActivated = require(RobloxGui.Modules.Settings.onBlockButtonActivated)

local result = require(CorePackages.Workspace.Packages.CoreScriptsInitializer).CoreLogger:new(script.Name)

local inGameGlobalGuiInset = settings():GetFVariable("InGameGlobalGuiInset")

local v2 = inGameGlobalGuiInset + 24

local PlayersPage = Roact.PureComponent:extend("PlayersPage")

PlayersPage.validateProps = t.strictInterface({
	isMenuOpen = t.boolean,
	voiceEnabled = t.optional(t.boolean),
	inspectMenuEnabled = t.boolean,
	friends = t.map(t.integer, t.enum(Enum.FriendStatus)),
	closeMenu = t.callback,
	unblockPlayer = t.callback,
	pageTitle = t.string,
	screenSize = t.Vector2,
	currentPage = t.optional(t.string),
	isRespawnDialogOpen = t.optional(t.boolean),
	isReportDialogOpen = t.optional(t.boolean),
	isGamepadLastInput = t.optional(t.boolean),
	isCurrentZoneActive = t.optional(t.boolean),
})

function PlayersPage:init()
	self:setState({
		players = Players:GetPlayers(),
		selectedPlayer = nil,
		selectedPlayerPosition = Vector2.new(0, 0),
		pageSizeY = 0,
		voiceChatEnabled = false,
		allMuted = false,
		selectedPlayerRef = nil,
		firstPlayerRef = nil,
	})

	function self.setSelectedPlayerRef(selectedPlayerRef)
		if GetFFlagIGMGamepadSelectionHistory() then
			self:setState({ selectedPlayerRef = selectedPlayerRef })
		else
			self:setState({
				selectedPlayerRef = selectedPlayerRef,
				firstPlayerRef = Roact.None,
			})
		end
	end

	function self.setFirstPlayerRef(firstPlayerRef)
		self:setState({ firstPlayerRef = firstPlayerRef })
	end

	if FFlagLuaMenuPerfImprovements then
		function self.positionChanged(guiObject)
			self:setState({ selectedPlayerPosition = guiObject.AbsolutePosition })
		end
		function self.toggleMoreActions(userId)
			local player = Players:GetPlayerByUserId(userId)
			if self.state.selectedPlayer == player then
				self:setState({ selectedPlayer = Roact.None })
			else
				self:setState({ selectedPlayer = player })
			end
		end
	end
end

local function sortPlayers(a, b): boolean
	return a.Name:lower() < b.Name:lower()
end

function PlayersPage:renderListEntries(players)
	local sorted = Cryo.List.sort(players, sortPlayers)

	local layoutOrder = 0
	local children = {
		ListLayout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
		}),
	}
	for i, selectedPlayer in pairs(sorted) do
		local v = FFlagLuaMenuPerfImprovements and selectedPlayer.UserId or i

		local v3 = FFlagLuaMenuPerfImprovements and self.positionChanged or function(guiObject)
			self:setState({ selectedPlayerPosition = guiObject.AbsolutePosition })
		end

		local v4 = FFlagLuaMenuPerfImprovements and self.toggleMoreActions or function()
			if self.state.selectedPlayer == selectedPlayer then
				self:setState({ selectedPlayer = Roact.None })
			else
				self:setState({ selectedPlayer = selectedPlayer })
			end
		end

		local playerRef
		if i == 1 and not self.state.selectedPlayer then
			playerRef = self.setFirstPlayerRef
		elseif self.state.selectedPlayer == selectedPlayer then
			playerRef = self.setSelectedPlayerRef
		end

		local iconStyle = selectedPlayer ~= Players.LocalPlayer and "SpeakerLight" or "MicLight"

		children["player_" .. v] = Roact.createElement(PlayerLabelV2, {
			username = selectedPlayer.Name,
			displayName = selectedPlayer.DisplayName,
			userId = selectedPlayer.UserId,
			isOnline = true,
			isSelected = self.state.selectedPlayer == selectedPlayer,
			LayoutOrder = layoutOrder,
			onActivated = v4,
			[Roact.Change.AbsolutePosition] = self.state.selectedPlayer == selectedPlayer and v3 or nil,
			[Roact.Ref] = playerRef,
		}, {
			Icon = self.props.voiceEnabled
				and selectedPlayer ~= Players.LocalPlayer
				and Roact.createElement(VoiceIndicator, {
					userId = tostring(selectedPlayer.UserId),
					hideOnError = true,
					iconStyle = iconStyle,
					onClicked = v4,
				}),
		})

		layoutOrder += 1

		if i < #sorted then
			children["divider_" .. v] = Roact.createElement(Divider, {
				LayoutOrder = layoutOrder,
				Size = UDim2.new(1, -104, 0, 1),
			})

			layoutOrder += 1
		end
	end

	return children
end

function PlayersPage:getMoreActions(data)
	local moreActions = {}

	if self.state.selectedPlayer ~= nil then
		if self.state.selectedPlayer ~= Players.LocalPlayer then
			local friendStatus = Enum.FriendStatus.Unknown
			if self.props.friends[self.state.selectedPlayer.UserId] then
				friendStatus = self.props.friends[self.state.selectedPlayer.UserId]
			end

			local text = data.addFriend
			local icon = Images["icons/actions/friends/friendAdd"]
			if friendStatus == Enum.FriendStatus.Friend then
				text = data.unfriend
				icon = Images["icons/actions/friends/friendRemove"]
			elseif friendStatus == Enum.FriendStatus.FriendRequestSent then
				text = data.cancelFriend
				icon = Images["icons/actions/friends/friendRemove"]
			elseif friendStatus == Enum.FriendStatus.FriendRequestReceived then
				text = data.acceptFriend
			end

			table.insert(moreActions, {
				text = text,
				icon = icon,
				onActivated = function()
					local selectedPlayer = self.state.selectedPlayer

					if
						friendStatus == Enum.FriendStatus.Friend
						or friendStatus == Enum.FriendStatus.FriendRequestSent
					then
						Players.LocalPlayer:RevokeFriendship(selectedPlayer)
					else
						Players.LocalPlayer:RequestFriendship(selectedPlayer)
						RbxAnalyticsService:ReportCounter("PlayersMenu-RequestFriendship")
						SendAnalytics(
							ResourcesConstants.AnalyticsMenuActionName,
							ResourcesConstants.AnalyticsRequestFriendName,
							{}
						)
					end
					self:setState({ selectedPlayer = Roact.None })
				end,
			})
		end

		table.insert(moreActions, {
			text = data.viewAvatar,
			icon = Assets.Images.ViewAvatar,
			onActivated = function()
				GuiService:InspectPlayerFromUserIdWithCtx(self.state.selectedPlayer.UserId, "escapeMenu")
				self:setState({ selectedPlayer = Roact.None })
				self.props.closeMenu()
				SendAnalytics(
					ResourcesConstants.AnalyticsMenuActionName,
					ResourcesConstants.AnalyticsExamineAvatarName,
					{}
				)
			end,
		})

		if self.state.selectedPlayer ~= Players.LocalPlayer then
			table.insert(moreActions, {
				text = data.reportAbuse,
				icon = Images["icons/actions/feedback"],
				onActivated = function()
					local selectedPlayer = self.state.selectedPlayer
					TrustAndSafety.openReportDialogForPlayer(selectedPlayer, ResourcesConstants.AnalyticsMenuActionName)
					self:setState({ selectedPlayer = Roact.None })
				end,
			})
			if self.props.voiceEnabled then
				local participant = default.participants[tostring(self.state.selectedPlayer.UserId)]
				if participant then
					local isMutedLocally = participant.isMutedLocally
					table.insert(moreActions, {
						text = isMutedLocally and "Unmute Player" or "Mute Player",
						icon = default:GetIcon(isMutedLocally and "Unmute" or "Mute", "Misc"),

						onActivated = function()
							local selectedPlayer = self.state.selectedPlayer
							result:debug("Muting Player {}", selectedPlayer.UserId)
							default:ToggleMutePlayer(
								selectedPlayer.UserId,
								Constants.VOICE_CONTEXT_TYPE.IN_GAME_MENU
							)
							self:setState({ selectedPlayer = Roact.None })
						end,
					})
				end
			end

			local selectedPlayer = self.state.selectedPlayer
			local isPlayerBlockedByUserId = BlockingUtility:IsPlayerBlockedByUserId(selectedPlayer.UserId)
			table.insert(moreActions, {
				text = isPlayerBlockedByUserId and data.unblockPlayer or data.blockPlayer,
				icon = Images["icons/actions/block"],
				onActivated = function()
					if isPlayerBlockedByUserId then
						self.props.unblockPlayer(selectedPlayer)
					else
						onBlockButtonActivated(selectedPlayer, nil, self.__componentName)
					end

					self:setState({ selectedPlayer = Roact.None })
				end,
			})
		end
	end

	return moreActions
end

function PlayersPage:renderFocusHandler(isCurrentZoneActive)
	local isMainPagePageKey
	if GetFFlagIGMGamepadSelectionHistory() then
		isMainPagePageKey = self.props.currentPage == ResourcesConstants.MainPagePageKey
			or not self.props.isCurrentZoneActive
	end

	return Roact.createElement(FocusHandler, {
		isFocused = isCurrentZoneActive
			and self.props.currentPage == "Players"
			and self.props.isMenuOpen
			and not self.props.isReportDialogOpen
			and not self.state.selectedPlayer
			and (self.state.selectedPlayerRef or self.state.firstPlayerRef) ~= nil,
		shouldForgetPreviousSelection = isMainPagePageKey,
		didFocus = GetFFlagIGMGamepadSelectionHistory() and function(selectedCoreObject)
			GuiService.SelectedCoreObject = selectedCoreObject or self.state.firstPlayerRef
		end or function()
			GuiService.SelectedCoreObject = self.state.selectedPlayerRef or self.state.firstPlayerRef
		end,
	})
end

function PlayersPage:renderWithLocalizedAndSelectionCursor(data, callback)
	local yOffset = 0
	local xOffset = 0
	local moreActions = {}
	if self.state.selectedPlayer ~= nil then
		moreActions = self:getMoreActions(data)
		local v3 = #moreActions * 56
		local x = self.props.screenSize.X
		local y = self.props.screenSize.Y

		if y > self.state.selectedPlayerPosition.Y + v3 + v2 then
			yOffset = self.state.selectedPlayerPosition.Y
		else
			yOffset = y - v3 - v2
		end

		if x >= self.state.selectedPlayerPosition.X + 400 + 20 + 352 + 24 then
			xOffset = self.state.selectedPlayerPosition.X + 400 + 20
		else
			xOffset = x - 352 - 24
		end
	end

	local isCurrentZoneActive = self.props.isGamepadLastInput
		and not self.props.isRespawnDialogOpen
		and self.props.isCurrentZoneActive

	local moreActionsMenu = self.state.selectedPlayer and Roact.createElement(PlayerContextualMenu, {
		moreActions = moreActions,
		actionWidth = 352,
		xOffset = xOffset,
		yOffset = yOffset,
		canCaptureFocus = isCurrentZoneActive,
		onClose = function()
			self:setState({ selectedPlayer = Roact.None })
		end,
	}) or nil

	return Roact.createElement(Page, {
		pageTitle = self.props.pageTitle,
		titleChildren = self.props.voiceEnabled and Roact.createElement("ImageButton", {
			Size = UDim2.fromOffset(36, 36),
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0.5),
			BorderSizePixel = 0,
			Position = UDim2.new(1, 4, 0.5, 0),
			Image = default:GetIcon(self.state.allMuted and "UnmuteAll" or "MuteAll", "Misc"),
			[Roact.Event.Activated] = function()
				default:MuteAll(not self.state.allMuted, Constants.VOICE_CONTEXT_TYPE.IN_GAME_MENU)
				self:setState({
					allMuted = not self.state.allMuted,
				})
			end,
			SelectionImageObject = callback(v.RoundedRect),
		}),
	}, {
		PlayerListContent = withFoundationOrUIBloxStyle(function(_)
			return {}
		end, function(_)
			return Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),

				[Roact.Change.AbsoluteSize] = function(guiObject)
					self:setState({ pageSizeY = guiObject.AbsoluteSize.Y })
				end,
			}, {
				PlayerList = Roact.createElement(BarOnTopScrollingFrame, {
					Position = UDim2.new(0, 0, 0, 0),
					Size = UDim2.new(1, 0, 1, 0),
					CanvasSize = UDim2.new(1, 0, 0, #self.state.players * 72),
					ScrollingEnabled = self.state.selectedPlayer == nil,
				}, self:renderListEntries(self.state.players)),

				MoreActionsMenu = moreActionsMenu,
			})
		end),
		FocusHandler = self:renderFocusHandler(isCurrentZoneActive),
		Watcher = Roact.createElement(PageNavigationWatcher, {
			desiredPage = "Players",
			onNavigateTo = function()
				self:setState({ players = Players:GetPlayers() })
			end,
			onNavigateAway = function()
				self:setState({ selectedPlayer = Roact.None })
			end,
		}),
	})
end

function PlayersPage:renderWithLocalized(data)
	return fn(function(callback)
		return self:renderWithLocalizedAndSelectionCursor(data, callback)
	end)
end

function PlayersPage:render()
	return withLocalization({
		addFriend = "CoreScripts.InGameMenu.Actions.AddFriend",
		acceptFriend = "CoreScripts.InGameMenu.Actions.AcceptFriend",
		unfriend = "CoreScripts.InGameMenu.Actions.Unfriend",
		cancelFriend = "CoreScripts.InGameMenu.Actions.CancelFriend",
		viewAvatar = "CoreScripts.InGameMenu.Actions.ViewAvatar",
		reportAbuse = "CoreScripts.InGameMenu.Actions.ReportAbuse",
		blockPlayer = "CoreScripts.InGameMenu.Actions.BlockPlayer",
		unblockPlayer = "CoreScripts.InGameMenu.Actions.UnblockPlayer",
	})(function(p)
		return self:renderWithLocalized(p)
	end)
end

function PlayersPage:didUpdate(p, _)
	if self.props.isMenuOpen and not p.isMenuOpen then
		self:setState({
			players = Players:GetPlayers(),
			selectedPlayer = Roact.None,
		})
	end

	local selectedPlayerRef = self.state.selectedPlayerRef
	if selectedPlayerRef and self.state.selectedPlayerPosition ~= selectedPlayerRef.AbsolutePosition then
		self:setState({ selectedPlayerPosition = selectedPlayerRef.AbsolutePosition })
	end
end

return RoactRodux.UNSTABLE_connect2(function(data, _)
	return {
		isMenuOpen = data.isMenuOpen,
		voiceEnabled = data.voiceState.voiceEnabled,
		friends = data.friends,
		inspectMenuEnabled = data.displayOptions.inspectMenuEnabled,
		screenSize = data.screenSize,
		currentPage = data.menuPage,
		isRespawnDialogOpen = data.respawn.dialogOpen,
		isReportDialogOpen = data.report.dialogOpen or data.report.reportSentOpen,
		isGamepadLastInput = data.displayOptions.inputType == ResourcesConstants.InputType.Gamepad,
		isCurrentZoneActive = data.currentZone == 1,
	}
end, function(callback)
	return {
		closeMenu = function()
			callback(CloseMenu)
		end,

		unblockPlayer = function(selectedPlayer)
			return callback(UnblockPlayer(selectedPlayer))
		end,
	}
end)(PlayersPage)