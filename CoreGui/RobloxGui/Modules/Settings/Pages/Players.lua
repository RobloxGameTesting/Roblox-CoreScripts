local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local RunService = game:GetService("RunService")
local LocalizationService = game:GetService("LocalizationService")
local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default

local Modules = RobloxGui:WaitForChild("Modules")
Modules:WaitForChild("TenFootInterface")
local UserProfiles = require(CorePackages.Workspace.Packages.UserProfiles)
local formatUsername = UserProfiles.Formatters.formatUsername
local Cryo = require(CorePackages.Packages.Cryo)
local React = require(CorePackages.Packages.React)
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)
local UIBlox = require(CorePackages.Packages.UIBlox)
local OpenTypeSupport = UIBlox.Utility.OpenTypeSupport
local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization

local Utility = require(RobloxGui.Modules.Settings.Utility)
local Create = require(CorePackages.Workspace.Packages.AppCommonLib).Create

local ReportAbuseMenuContainerPage = require(RobloxGui.Modules.Settings.Pages.ReportAbuseMenuContainerPage)
local SocialUtil = require(RobloxGui.Modules:WaitForChild("SocialUtil"))
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local onBlockButtonActivated = require(script:FindFirstAncestor("Settings").onBlockButtonActivated)
local VoiceAnalytics = require(script:FindFirstAncestor("Settings").Analytics.VoiceAnalytics)
local Constants = require(RobloxGui.Modules.VoiceChat.Constants)
local BlockingAnalytics = require(script:FindFirstAncestor("Settings").Analytics.BlockingAnalytics)
local BlockingUtility = require(CorePackages.Workspace.Packages.BlockingUtility)
local result = require(CorePackages.Workspace.Packages.CoreScriptsInitializer).CoreLogger:new(script.Name)
local MenuButtonsContainer = require(RobloxGui.Modules.Settings.Components.MenuButtons.MenuButtonsContainer)

local BuilderIcons = require(CorePackages.Packages.BuilderIcons)
local uiblox = BuilderIcons.Migration.uiblox

local GameInviteAnalyticsManager = require(CorePackages.Workspace.Packages.GameInvite).GameInviteAnalyticsManager

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagUserProfilePlatformProfile = SharedFlags.FFlagUserProfilePlatformProfile
local GetFFlagLuaAppEnableOpenTypeSupport = SharedFlags.GetFFlagLuaAppEnableOpenTypeSupport
local FFlagIEMTabFocusNav = SharedFlags.FFlagIEMTabFocusNav
local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)
local rbxAnalyticsServiceExposePlaySessionId = game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId")
local FFlagHidePeoplePageInviteFriends = SharedFlags.FFlagHidePeoplePageInviteFriends
local FFlagAddInviteFriendsIntegration = SharedFlags.FFlagAddInviteFriendsIntegration

local UserProfileStore = UserProfiles.Stores.UserProfileStore

local _, result2 = pcall(function()
	return game:GetService("PlatformFriendsService")
end)

local Theme = require(script.Parent.Parent.Theme)

local ResourcesConstants = require(
	RobloxGui.Modules:WaitForChild("InGameMenu"):WaitForChild("Resources"):WaitForChild("Constants")
)

local udim = UDim2.new(0.5, -10, 0, 52)

local localPlayer = Players.LocalPlayer
while not localPlayer do
	Players.ChildAdded:wait()
	localPlayer = Players.LocalPlayer
end

local GetFFlagVoiceChatUILogging = require(RobloxGui.Modules.Flags.GetFFlagVoiceChatUILogging)

local GetFFlagDefaultFriendingLabelTextNonEmpty = require(RobloxGui.Modules.Settings.Flags.GetFFlagDefaultFriendingLabelTextNonEmpty)

local GetFFlagDestroyPlayerCardOnLeave = require(RobloxGui.Modules.Settings.Flags.GetFFlagDestroyPlayerCardOnLeave)

local GetFFlagEnableConsoleJoinVoice = require(RobloxGui.Modules.Settings.Flags.GetFFlagEnableConsoleJoinVoice)
local defineFastFlag = game:DefineFastFlag("EnableConsoleJoinVoiceTranslation", false)
local defineFastFlag2 = game:DefineFastFlag("CheckButtonFrameBeforeDestroy", false)

local isEngineTruncationEnabledForIngameSettings = require(RobloxGui.Modules.Flags.isEngineTruncationEnabledForIngameSettings)

local voiceChatMultistreamSubscriptionsEnabled = game:GetEngineFeature("VoiceChatMultistreamSubscriptionsEnabled")

local defineFastFlag3 = game:DefineFastFlag("LuaFlagVoiceChatDisableSubscribeRetryForMultistream", true)
local defineFastFlag4 = game:DefineFastFlag("PlayerListRefactorUsernameFormatting", false)
local defineFastFlag5 = game:DefineFastFlag("CheckShareGameButtonInMuteAllLayout", false)
local defineFastFlag6 = game:DefineFastFlag("OnlyCaptureFocusIfOnPlayerPage", false)

local defineFastInt = game:DefineFastInt("SettingsHubPlayersButtonsResponsiveThreshold", 200)
local GetFFlagCleanupMuteSelfButton = require(RobloxGui.Modules.Settings.Flags.GetFFlagCleanupMuteSelfButton)

local defineFastFlag7 = game:DefineFastFlag("CheckForNilUserIdOnPlayerList", false)
local enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled()

local muteStatusIcons = default.MuteStatusIcons
local playerMuteStatusIcons = default.PlayerMuteStatusIcons

local function Initialize()
	local SettingsPageFactory = require(RobloxGui.Modules.Settings.SettingsPageFactory)
	local newPage = SettingsPageFactory:CreateNewPage()

	newPage.PageListLayout.Padding = UDim.new(0, 16)
	newPage.playSessionId = ""
	if rbxAnalyticsServiceExposePlaySessionId then
		newPage.playSessionId = RbxAnalyticsService:GetPlaySessionId()
	end

	local localizations = {}
	local robloxLocaleId = LocalizationService.RobloxLocaleId
	if not localizations[robloxLocaleId] then
		localizations[robloxLocaleId] = Localization.new(robloxLocaleId)
	end

	newPage.TabHeader.Name = "PlayersTab"
	local iconsmenufriends = uiblox["icons/menu/friends"]
	newPage.TabHeader.TabLabel.Icon.Text = iconsmenufriends.name
	newPage.TabHeader.TabLabel.Icon.FontFace = BuilderIcons.Font[iconsmenufriends.variant]

	newPage.TabHeader.TabLabel.Title.Text = "People"

	local function getFriendStatus(player) -- 1 equivalent call inferred from this helper
		local success, result = pcall(function()
			return localPlayer:GetFriendStatus(player)
		end)
		if success then
			return result
		end
		return Enum.FriendStatus.NotFriend
	end

	newPage.Page.Name = "Players"

	local function showRightSideButtons(player) -- 3 equivalent calls inferred from this helper
		return player and player ~= localPlayer and player.UserId > 0 and localPlayer.UserId > 0
	end

	local function useOptimizedPortraitLayout() -- 3 equivalent calls inferred from this helper
		return Utility:IsSmallTouchScreen() and Utility:IsPortrait()
	end

	local function getIsBlocked(player) -- 2 equivalent calls inferred from this helper
		return BlockingUtility:IsPlayerBlockedByUserId(player.UserId)
	end

	local function createFriendStatusTextLabel(friendStatus, player)
		if friendStatus == nil then
			return nil
		end

		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1

		local friendStatus2
		local guiObject
		if friendStatus == Enum.FriendStatus.Friend or friendStatus == Enum.FriendStatus.FriendRequestSent then
			friendStatus2 = Instance.new("TextButton")
			friendStatus2.BackgroundTransparency = 1
			friendStatus2.FontSize = Theme.fontSize(Enum.FontSize.Size24)
			friendStatus2.Font = Theme.font(Enum.Font.SourceSans)
			friendStatus2.TextColor3 = Color3.new(1, 1, 1)
			friendStatus2.SelectionImageObject = frame
			if friendStatus == Enum.FriendStatus.Friend then
				friendStatus2.Text = localizations[robloxLocaleId]:Format(ResourcesConstants.FriendLocalizedKey)
			else
				friendStatus2.Text = "Request Sent"
			end
		elseif
			friendStatus == Enum.FriendStatus.Unknown
			or friendStatus == Enum.FriendStatus.NotFriend
			or friendStatus == Enum.FriendStatus.FriendRequestReceived
		then
			local function fn()
				if friendStatus2 and guiObject and guiObject.Text ~= "" then
					friendStatus2.ImageTransparency = 1
					guiObject.Text = ""
					if GetFFlagDefaultFriendingLabelTextNonEmpty() then
						guiObject.Text = localizations[robloxLocaleId]:Format(ResourcesConstants.AddFriendLocalizedKey)
					end
					if localPlayer and player then
						RbxAnalyticsService:ReportCounter("PlayersMenu-RequestFriendship")
						RbxAnalyticsService:SetRBXEventStream(
							ResourcesConstants.AnalyticsTargetName,
							ResourcesConstants.AnalyticsRequestFriendContext,
							ResourcesConstants.AnalyticsRequestFriendName,
							{ category = "Game" }
						)

						localPlayer:RequestFriendship(player)
					end
				end
			end

			friendStatus2, guiObject = Utility:MakeStyledButton(
				"FriendStatus",
				localizations[robloxLocaleId]:Format(ResourcesConstants.AddFriendLocalizedKey),
				UDim2.new(0, 182, 0, Theme.ButtonHeight),
				fn
			)
			guiObject.ZIndex = 3
			guiObject.Position += UDim2.new(0, 0, 0, 1)
		end

		if friendStatus2 then
			friendStatus2.Name = "FriendStatus"
			friendStatus2.ZIndex = 3
			friendStatus2.Size = UDim2.new(0, 150, 0, Theme.ButtonHeight)
			friendStatus2.Position = UDim2.new(1, -198, 0, 7)
			if guiObject then
				guiObject.Position = UDim2.new(0, 0, 0, 0)
			end
		end
		return friendStatus2
	end

	local function createFriendStatusImageLabel(friendStatus, player)
		if friendStatus == Enum.FriendStatus.Friend or friendStatus == Enum.FriendStatus.FriendRequestSent then
			local text = "icons/menu/friends"
			local textTransparency = 0
			if friendStatus ~= Enum.FriendStatus.Friend then
				text = "icons/actions/friends/friendAdd"
				textTransparency = 0.5
			end

			local utilityFriendStatus = Utility:MakeStyledImageButton(
				"FriendStatus",
				text,
				UDim2.new(0, Theme.ButtonHeight, 0, Theme.ButtonHeight),
				UDim2.new(0, 28, 0, 28)
			)
			utilityFriendStatus.Name = "FriendStatus"
			utilityFriendStatus.Selectable = false
			utilityFriendStatus.FriendStatusTextLabel.TextTransparency = textTransparency

			return utilityFriendStatus
		end
		if
			friendStatus == Enum.FriendStatus.Unknown
			or friendStatus == Enum.FriendStatus.NotFriend
			or friendStatus == Enum.FriendStatus.FriendRequestReceived
		then
			local friendStatus2, guiObject
			local function fn()
				if friendStatus2 and guiObject and friendStatus2.ImageTransparency ~= 1 then
					friendStatus2.ImageTransparency = 1
					guiObject.TextTransparency = 1
					if localPlayer and player then
						RbxAnalyticsService:ReportCounter("PlayersMenu-RequestFriendship")
						RbxAnalyticsService:SetRBXEventStream(
							ResourcesConstants.AnalyticsTargetName,
							ResourcesConstants.AnalyticsRequestFriendContext,
							ResourcesConstants.AnalyticsRequestFriendName,
							{ category = "Game" }
						)

						localPlayer:RequestFriendship(player)
					end
				end
			end
			friendStatus2, guiObject = Utility:MakeStyledImageButton(
				"FriendStatus",
				"icons/actions/friends/friendAdd",
				UDim2.new(0, Theme.ButtonHeight, 0, Theme.ButtonHeight),
				UDim2.new(0, 28, 0, 28),
				fn
			)
			friendStatus2.Name = "FriendStatus"
			friendStatus2.Selectable = true
			return friendStatus2
		end
		return nil
	end

	local selectedCoreObject
	local instance
	local guiObject
	local guiObject2
	local guiObjectsByUserId = {}
	local voiceAnalytics = VoiceAnalytics.new(RbxAnalyticsService, "Players")

	local result3 = false

	local guiObjects = {}
	local frame
	local uiListLayout

	local function fn(): boolean
		return newPage.Page.AbsoluteSize.X < defineFastInt * #guiObjects
	end

	local function fn2()
		guiObjects = {}

		if selectedCoreObject then
			table.insert(guiObjects, selectedCoreObject)
		end

		if instance then
			table.insert(guiObjects, instance)
		end

		if guiObject then
			table.insert(guiObjects, guiObject)
		end

		if GetFFlagEnableConsoleJoinVoice() and guiObject2 then
			table.insert(guiObjects, guiObject2)
		end

		result3 = fn()

		if #guiObjects > 0 then
			local udim = UDim2.new(1 / #guiObjects, 0, 0, 52)
			local v = {
				Size = UDim2.new(1, (#guiObjects - 1) * -20, 0, 52),
				AutomaticSize = Enum.AutomaticSize.None,
			}
			local v2 = {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 20),
			}

			if result3 then
				udim = UDim2.new(1, 0, 0, 52)
				v = {
					Size = UDim2.fromScale(1, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
				}
				v2 = {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 16),
				}
			end

			local layoutOrder = 1
			for _, guiObject3 in guiObjects do
				guiObject3.Size = udim
				guiObject3.Parent = frame
				guiObject3.LayoutOrder = layoutOrder
				layoutOrder += 1
			end

			for k, v3 in v2 do
				if GetFFlagCleanupMuteSelfButton() then
					if uiListLayout then
						uiListLayout[k] = v3
					end
				else
					uiListLayout[k] = v3
				end
			end

			for k, v3 in v do
				if GetFFlagCleanupMuteSelfButton() then
					if frame then
						frame[k] = v3
					end
				else
					frame[k] = v3
				end
			end
		elseif defineFastFlag2 then
			if frame then
				frame:Destroy()
				frame = nil
			end
		else
			frame:Destroy()
			frame = nil
		end
	end

	local function getDisplayNameLabel(instance): Instance? -- 3 equivalent calls inferred from this helper
		if instance and instance.Parent then
			return instance:FindFirstChild("DisplayNameLabel")
		end
		return nil
	end

	local function getInExperienceCombinedName(list) -- 3 equivalent calls inferred from this helper
		if #list == 0 then
			return ""
		end
		local item = list[1]
		if item == nil then
			return ""
		end
		local names = item.names
		if names == nil then
			return ""
		end
		return names.getInExperienceCombinedName(false)
	end

	local function resizeFriendButton(parent, player, p, p2)
		local friendStatus = parent:FindFirstChild("FriendStatus")
		if friendStatus and p == p2 then
			return
		end

		if friendStatus then
			friendStatus:Destroy()
			friendStatus = nil
		end

		local friendStatus2
		if showRightSideButtons(player) then -- inferred equivalent call
			friendStatus2 = getFriendStatus(player) -- inferred equivalent call
		end
		if getIsBlocked(player) == false then -- inferred equivalent call
			if p then
				friendStatus = createFriendStatusImageLabel(friendStatus2, player)
			else
				friendStatus = createFriendStatusTextLabel(friendStatus2, player)
			end
		end

		if friendStatus then
			friendStatus.Name = "FriendStatus"
			friendStatus.LayoutOrder = 5
			friendStatus.Selectable = true
			Utility:MakeFocusState(friendStatus, "utility-focus-state" .. "-friendstatuslabel-" .. player.Name)
			friendStatus.Parent = parent
		end
	end

	local function friendStatusCreate(instance, player)
		local rightSideButtons
		if instance then
			rightSideButtons = instance:FindFirstChild("RightSideButtons")
		end

		if rightSideButtons then
			for _, child in pairs(rightSideButtons:GetChildren()) do
				if child and child.Name == "FriendStatus" then
					if GuiService.SelectedCoreObject == child then
						GuiService.SelectedCoreObject = selectedCoreObject
					end
					child:Destroy()
				end
			end

			resizeFriendButton(rightSideButtons, player, Utility:IsPortrait(), nil)
		end
	end

	localPlayer.FriendStatusChanged:connect(function(p, _)
		if p then
			local child = newPage.Page:FindFirstChild("PlayerLabel" .. p.Name)
			if child then
				friendStatusCreate(child, p)
			end
		end
	end)

	local resizeBlockButton
	local trySelection
	local blockingAnalytics = BlockingAnalytics.new(localPlayer.UserId, { EventStream = RbxAnalyticsService })

	local function createBlockButton(parent, player, p, _)
		local function updateBlockButton(hasSelectedCoreObject) -- 2 equivalent calls inferred from this helper
			local blockButton = resizeBlockButton(parent, player, p, not p)
			resizeFriendButton(parent, player, p, not p)
			if hasSelectedCoreObject then
				trySelection(blockButton)
			end
		end

		local function blockUser()
			local hasSelectedCoreObject = GuiService.SelectedCoreObject ~= nil or GuiService.SelectedObject ~= nil
			onBlockButtonActivated(player, blockingAnalytics, ResourcesConstants.AnalyticsInGameMenuName):andThen(function()
				updateBlockButton(hasSelectedCoreObject) -- inferred equivalent call
			end)
		end

		local function unBlockUser()
			local unblockPlayerAsync = BlockingUtility:UnblockPlayerAsync(player)
			if unblockPlayerAsync then
				blockingAnalytics:action("SettingsHub", "unblockUser", {
					blockeeUserId = player.UserId,
				})
				updateBlockButton(false) -- inferred equivalent call
			end
		end

		if getIsBlocked(player) then -- inferred equivalent call
			return Utility:MakeStyledButton(
				"BlockButton",
				RobloxTranslator:FormatByKey("Feature.SettingsHub.Action.Unblock"),
				UDim2.new(0, 110, 0, Theme.ButtonHeight),
				unBlockUser
			)
		end
		return Utility:MakeStyledImageButton(
			"BlockButton",
			"icons/actions/block",
			UDim2.new(0, Theme.ButtonHeight, 0, Theme.ButtonHeight),
			UDim2.new(0, 28, 0, 28),
			blockUser
		)
	end

	function trySelection(selectedCoreObject)
		if selectedCoreObject and not selectedCoreObject.Selectable then
			GuiService:Select(selectedCoreObject)
		else
			GuiService.SelectedCoreObject = selectedCoreObject
		end
	end

	function resizeBlockButton(parent, player, p, p2)
		local blockButton = parent:FindFirstChild("BlockButton")
		if blockButton and p == p2 then
			return blockButton
		end

		if blockButton then
			blockButton:Destroy()
			blockButton = nil
		end
		if showRightSideButtons(player) then -- inferred equivalent call
			blockButton = createBlockButton(parent, player, p, p2)
		end

		if blockButton then
			blockButton.Name = "BlockButton"
			blockButton.LayoutOrder = 4
			blockButton.Selectable = true
			Utility:MakeFocusState(blockButton, "utility-focus-state" .. "-blockbutton-" .. player.Name)
			blockButton.Parent = parent
		end
		return blockButton
	end

	local v = false
	local flag = false

	local function muteButtonUpdate(instance, participant)
		local rightSideButtons
		if instance then
			rightSideButtons = instance:FindFirstChild("RightSideButtons")
		end

		if not rightSideButtons then
			return
		end
		local muteStatusButton = rightSideButtons:FindFirstChild("MuteStatusButton")

		if participant == nil then
			if muteStatusButton then
				muteStatusButton:Destroy()
			end
			return
		end

		local udim = UDim2.fromOffset(36, 36)
		local udim_2 = UDim2.fromOffset(0, 0)
		local imageTransparency = 0

		local image = participant.isMuted and muteStatusIcons.MicOff or muteStatusIcons.MicOn

		if participant.subscriptionFailed then
			image = muteStatusIcons.Error
			udim = UDim2.fromOffset(36, 36)
			udim_2 = UDim2.fromOffset(2, -2)
			if defineFastFlag3 and voiceChatMultistreamSubscriptionsEnabled then
				imageTransparency = 0.5
			end
		elseif participant.isMutedLocally then
			image = muteStatusIcons.MicDisabled
			imageTransparency = 0.5
		elseif not participant.subscriptionCompleted then
			image = muteStatusIcons.Loading
		elseif participant.isSignalActive then
			local randomValue = math.random()
			local v = math.floor(0.5 + 5 * randomValue) * 20
			image = default:GetIcon(
				"Unmuted" .. tostring(v),
				"SpeakerLight"
			)
		end

		if muteStatusButton then
			local muteStatusImageLabel = guiObjectsByUserId[participant.userId]
				or rightSideButtons:FindFirstChild("MuteStatusImageLabel", true)
			muteStatusImageLabel.Image = image
			muteStatusImageLabel.Size = udim
			muteStatusImageLabel.ImageTransparency = imageTransparency
		elseif default.voiceUIVisible then
			local styledImageButton, guiObject = Utility:MakeStyledImageButton(
				"MuteStatus",
				image,
				UDim2.fromOffset(Theme.ButtonHeight, Theme.ButtonHeight),
				udim,
				function()
					local participant2 = default.participants[tostring(participant.userId)]
					if participant2.subscriptionCompleted then
						if voiceAnalytics then
							voiceAnalytics:onToggleMutePlayer(participant.userId, not participant2.isMutedLocally)
						end
						default:ToggleMutePlayer(
							participant.userId,
							Constants.VOICE_CONTEXT_TYPE.IN_GAME_MENU
						)
					elseif participant2.subscriptionFailed then
						if defineFastFlag3 then
							if not voiceChatMultistreamSubscriptionsEnabled then
								default:SubscribeRetry(participant.userId)
							end
						else
							default:SubscribeRetry(participant.userId)
						end
					end
				end
			)
			guiObjectsByUserId[participant.userId] = guiObject
			guiObject.ZIndex = 3
			guiObject.Position += udim_2
			guiObject.ImageTransparency = imageTransparency
			Utility:MakeFocusState(
				styledImageButton,
				"utility-focus-state" .. "-mutestatusbutton-" .. participant.userId
			)
			styledImageButton.Parent = rightSideButtons
		end
	end

	local frame2 = Create("Frame")({
		Name = "ButtonsContainer",
		Size = UDim2.new(1, 0, 0, Theme.ButtonHeight),
		BackgroundTransparency = 1,
		Parent = newPage.Page,
		Visible = false,
	})

	newPage.ButtonsContainer = frame2

	if isSideSheetEnabled then
		frame2.Parent = nil
	end

	Create("UIPadding")({
		PaddingBottom = UDim.new(0, 1),
		PaddingTop = UDim.new(0, 1),
		PaddingLeft = UDim.new(0, 1),
		PaddingRight = UDim.new(0, 1),
		Parent = frame2,
	})

	local function pollImage()
		local localMuted = default.localMuted

		if localMuted == nil then
			return playerMuteStatusIcons.Loading
		elseif localMuted then
			return playerMuteStatusIcons.MicOff
		elseif default.isTalking then
			return (default:GetIcon("Unmuted" .. tostring(math.floor(0.5 + 5 * math.random()) * 20), "MicLight"))
		end
		return playerMuteStatusIcons.MicOn
	end

	local function muteButtonReset() -- 1 equivalent call inferred from this helper
		local playerMuteButtonButton = frame2:FindFirstChild("PlayerMuteButtonButton", true)
		if playerMuteButtonButton then
			playerMuteButtonButton:Destroy()
		end
	end

	local function resetButtonRow() -- 1 equivalent call inferred from this helper
		muteButtonReset() -- inferred equivalent call
	end

	local function updateMuteSelfButtonIcon() -- 2 equivalent calls inferred from this helper
		local muteSelfButtonImageLabel
		if GetFFlagCleanupMuteSelfButton() then
			if frame then
				muteSelfButtonImageLabel = frame:FindFirstChild("MuteSelfButtonImageLabel", true)
			end
		else
			muteSelfButtonImageLabel = frame:FindFirstChild("MuteSelfButtonImageLabel", true)
		end

		if not muteSelfButtonImageLabel then
			return
		end

		muteSelfButtonImageLabel.Image = pollImage()
	end

	Utility:OnResized(frame2, function(_, flag)
		if (flag or Utility:IsSmallTouchScreen()) and not Theme.AlwaysShowBottomBar() then
			frame2.Visible = true
			frame2.Size = UDim2.new(1, 0, 0, Theme.ButtonHeight)
		else
			frame2.Visible = false
			frame2.Size = UDim2.new(1, 0, 0, 0)
		end
	end)

	local function reportAbuseButtonCreate(instance, player)
		local rightSideButtons = instance:FindFirstChild("RightSideButtons")
		if rightSideButtons then
			local reportPlayer = rightSideButtons:FindFirstChild("ReportPlayer")
			if reportPlayer then
				reportPlayer:Destroy()
			end
			if showRightSideButtons(player) then -- inferred equivalent call
				local function fn3()
					ReportAbuseMenuContainerPage:ReportPlayer(player, "MenuPlayerList")
				end

				local utilityReportPlayer = Utility:MakeStyledImageButton(
					"ReportPlayer",
					"icons/actions/feedback",
					UDim2.new(0, Theme.ButtonHeight, 0, Theme.ButtonHeight),
					UDim2.new(0, 28, 0, 28),
					fn3
				)
				utilityReportPlayer.Name = "ReportPlayer"
				utilityReportPlayer.Position = UDim2.new(1, -260, 0, 7)
				utilityReportPlayer.LayoutOrder = 3
				utilityReportPlayer.Selectable = true
				Utility:MakeFocusState(utilityReportPlayer, "utility-focus-state" .. "-reportplayer-" .. player.Name)
				utilityReportPlayer.Parent = rightSideButtons
			end
		end
	end

	local fn3

	local flag2 = false
	local eventConnection

	local function muteAllButtonRemove() -- 2 equivalent calls inferred from this helper
		if instance then
			instance.Visible = false
			instance:Destroy()
			instance = nil
		end
		fn2()
	end

	local function muteSelfButtonRemove() -- 2 equivalent calls inferred from this helper
		if guiObject then
			guiObject.Visible = false
			guiObject:Destroy()
			guiObject = nil
		end
		if eventConnection then
			eventConnection:Disconnect()
			eventConnection = nil
		end
		fn2()
	end

	local function joinVoiceButtonRemove() -- 3 equivalent calls inferred from this helper
		if guiObject2 then
			guiObject2.Visible = false
			guiObject2:Destroy()
			guiObject2 = nil
		end
		fn2()
	end

	local function shouldShowJoinVoiceButton()
		return GetFFlagEnableConsoleJoinVoice()
			and game:GetEngineFeature("VoiceChatSupported")
			and not flag2
			and not enabled
			and default:verifyUniverseAndPlaceCanUseVoice()
			and default:ShouldShowJoinVoiceOnDisconnect()
			and default:GetVoiceConnectCookie() == ""
			and default:HasSeamlessVoiceFeature("InitialJoinVoice")
	end

	local function createRow(className, flag, flag3: boolean?)
		local instance = Instance.new(className)
		instance.Size = UDim2.new(1, 0, 0, 62)
		instance.Position = UDim2.new(0, 0, 0, 0)
		instance.ZIndex = 2
		instance.BackgroundColor3 = Theme.color("PlayerRowFrame")
		instance.BackgroundTransparency = Theme.transparency("PlayerRowFrame")
		Create("UICorner")({
			CornerRadius = Theme.DefaultCornerRadius,
			Parent = instance,
		})

		local icon

		if flag3 then
			icon = Instance.new("TextLabel")
			icon.TextColor3 = Color3.new(1, 1, 1)
			icon.TextSize = 24
		else
			icon = Instance.new("ImageLabel")
		end
		icon.Name = "Icon"
		icon.BackgroundTransparency = 1
		icon.Size = UDim2.new(0, 36, 0, 36)
		icon.Position = UDim2.new(0, 12, 0, 12)
		icon.ZIndex = 3
		icon.Parent = instance

		local textLabel = Instance.new("TextLabel")
		textLabel.Text = ""
		textLabel.TextXAlignment = Enum.TextXAlignment.Left
		textLabel.Font = Theme.font(Enum.Font.SourceSans, "DisplayName")
		textLabel.FontSize = flag and Theme.fontSize(Enum.FontSize.Size36, "DisplayName")
			or Theme.fontSize(Enum.FontSize.Size24, "DisplayName")
		textLabel.TextColor3 = Color3.new(1, 1, 1)
		textLabel.BackgroundTransparency = 1
		textLabel.Position = flag and UDim2.new(0, 60, 0.5, -10) or UDim2.new(0, 60, 0.5, 0)
		textLabel.Size = UDim2.new(0, 0, 0, 0)
		textLabel.ZIndex = 3
		textLabel.Parent = instance

		if flag then
			local secondRow = Instance.new("TextLabel")
			secondRow.Text = ""
			secondRow.Name = "SecondRow"
			secondRow.TextXAlignment = Enum.TextXAlignment.Left
			secondRow.Font = Theme.font(Enum.Font.SourceSans)
			secondRow.FontSize = Theme.fontSize(Enum.FontSize.Size24, "Username")
			secondRow.TextColor3 = Color3.fromRGB(162, 162, 162)
			secondRow.BackgroundTransparency = 1
			secondRow.Position = UDim2.new(0, 60, 0.5, 12)
			secondRow.Size = UDim2.new(0, 0, 0, 0)
			secondRow.ZIndex = 3
			secondRow.Parent = instance
		end

		return instance
	end

	local function fn4()
		local row = createRow("ImageButton", nil, true)
		row.Size = UDim2.new(1, 0, 0, 52)
		local textLabel = row.TextLabel
		local icon = row.Icon
		if flag2 or GetFFlagEnableConsoleJoinVoice() and shouldShowJoinVoiceButton() then
			row.Size = udim
			textLabel.Size = UDim2.new(1, -60, 0, 0)
			textLabel.TextTruncate = Enum.TextTruncate.AtEnd
			row.AnchorPoint = Vector2.new(0, 0)
		end

		textLabel.Font = Theme.font(Enum.Font.SourceSansSemibold, "Semibold")
		textLabel.AutoLocalize = false
		textLabel.Text = localizations[robloxLocaleId]:Format(ResourcesConstants.InviteFriendsLocalizedKey)

		icon.AnchorPoint = Vector2.new(0, 0.5)
		icon.Position = UDim2.new(0, 18, 0.5, 0)
		local iconsactionsfriendsfriendInvite = uiblox["icons/actions/friends/friendInvite"]
		local iconsactionsfriendsfriendInvite2
		if iconsactionsfriendsfriendInvite then
			iconsactionsfriendsfriendInvite2 = uiblox["icons/actions/friends/friendInvite"]
		else
			iconsactionsfriendsfriendInvite2 = Theme.Images["icons/actions/friends/friendInvite"]
		end
		if iconsactionsfriendsfriendInvite2 then
			if iconsactionsfriendsfriendInvite then
				icon.Text = iconsactionsfriendsfriendInvite2.name
				icon.FontFace = BuilderIcons.Font[iconsactionsfriendsfriendInvite2.variant]
			else
				icon.Image = iconsactionsfriendsfriendInvite2.Image
				icon.ImageRectOffset = iconsactionsfriendsfriendInvite2.ImageRectOffset
				icon.ImageRectSize = iconsactionsfriendsfriendInvite2.ImageRectSize
			end
		end

		local function setIsHighlighted(isHighlighted) -- 6 equivalent calls inferred from this helper
			if isHighlighted then
				row.ImageTransparency = 0.65
			else
				row.ImageTransparency = 0.85
			end
		end

		row.InputBegan:Connect(function()
			setIsHighlighted(true) -- inferred equivalent call
		end)
		row.InputEnded:Connect(function()
			setIsHighlighted(false) -- inferred equivalent call
		end)
		row.Activated:Connect(function()
			setIsHighlighted(false) -- inferred equivalent call
		end)
		row.TouchPan:Connect(function(_, totalTranslation)
			if math.abs(totalTranslation.Y) > 20 then
				setIsHighlighted(false) -- inferred equivalent call
			end
		end)

		row.SelectionGained:connect(function()
			setIsHighlighted(true) -- inferred equivalent call
		end)
		row.SelectionLost:connect(function()
			setIsHighlighted(false) -- inferred equivalent call
		end)
		row.SelectionImageObject = row:Clone()

		Utility:MakeFocusState(row, "utility-focus-state-sharegame")

		return row
	end

	local function fn5()
		local row = createRow("ImageButton")
		row.Size = UDim2.new(if selectedCoreObject then 0.5 else 1, -10, 0, 52)
		row.Position = UDim2.new(1, 0, 0, 0)
		row.AnchorPoint = Vector2.new(1, 0)
		local textLabel = row.TextLabel
		local icon = row.Icon

		textLabel.Size = UDim2.new(1, -60, 0, 0)
		textLabel.TextTruncate = Enum.TextTruncate.AtEnd
		textLabel.Font = Theme.font(Enum.Font.SourceSansSemibold, "Semibold")
		textLabel.AutoLocalize = false
		textLabel.Text = RobloxTranslator:FormatByKey("Feature.SettingsHub.Action.MuteAll")

		icon.Size = UDim2.new(0, 32, 0, 32)
		icon.Position = UDim2.new(0, 18, 0, 16)
		icon.Image = default:GetIcon("UnmuteAll", "Misc")
		icon.AnchorPoint = Vector2.new(0, 0.5)
		icon.Position = UDim2.new(0, 18, 0.5, 0)

		local function setIsHighlighted(isHighlighted) -- 6 equivalent calls inferred from this helper
			if isHighlighted then
				row.ImageTransparency = 0.65
			else
				row.ImageTransparency = 0.85
			end
		end

		row.InputBegan:Connect(function()
			setIsHighlighted(true) -- inferred equivalent call
		end)
		row.InputEnded:Connect(function()
			setIsHighlighted(false) -- inferred equivalent call
		end)
		row.Activated:Connect(function()
			setIsHighlighted(false) -- inferred equivalent call
		end)
		row.TouchPan:Connect(function(_, totalTranslation)
			if math.abs(totalTranslation.Y) > 20 then
				setIsHighlighted(false) -- inferred equivalent call
			end
		end)

		row.SelectionGained:connect(function()
			setIsHighlighted(true) -- inferred equivalent call
		end)
		row.SelectionLost:connect(function()
			setIsHighlighted(false) -- inferred equivalent call
		end)
		row.SelectionImageObject = row:Clone()

		Utility:MakeFocusState(row, "utility-focus-state-muteall")

		return row
	end

	local function fn6()
		local muteSelfButton = createRow("ImageButton")
		muteSelfButton.Name = "MuteSelfButton"
		muteSelfButton.Size = UDim2.new(0, Theme.ButtonHeight, 0, Theme.ButtonHeight)
		muteSelfButton.Position = UDim2.new(1, 0, 0, 0)
		muteSelfButton.AnchorPoint = Vector2.new(1, 0)
		local textLabel = muteSelfButton.TextLabel
		local muteSelfButtonImageLabel = muteSelfButton.Icon

		textLabel.Size = UDim2.new(1, -60, 0, 0)
		textLabel.TextTruncate = Enum.TextTruncate.AtEnd
		textLabel.Font = Theme.font(Enum.Font.SourceSansSemibold, "Semibold")
		textLabel.AutoLocalize = false

		muteSelfButtonImageLabel.Name = "MuteSelfButtonImageLabel"
		muteSelfButtonImageLabel.Size = UDim2.new(0, 32, 0, 32)
		muteSelfButtonImageLabel.Position = UDim2.new(0, 18, 0, 16)
		muteSelfButtonImageLabel.Image = pollImage()
		muteSelfButtonImageLabel.AnchorPoint = Vector2.new(0, 0.5)
		muteSelfButtonImageLabel.Position = UDim2.new(0, 18, 0.5, 0)

		local function setIsHighlighted(isHighlighted) -- 6 equivalent calls inferred from this helper
			if isHighlighted then
				muteSelfButton.ImageTransparency = 0.65
			else
				muteSelfButton.ImageTransparency = 0.85
			end
		end

		muteSelfButton.InputBegan:Connect(function()
			setIsHighlighted(true) -- inferred equivalent call
		end)
		muteSelfButton.InputEnded:Connect(function()
			setIsHighlighted(false) -- inferred equivalent call
		end)
		muteSelfButton.Activated:Connect(function()
			setIsHighlighted(false) -- inferred equivalent call
		end)
		muteSelfButton.TouchPan:Connect(function(_, totalTranslation)
			if math.abs(totalTranslation.Y) > 20 then
				setIsHighlighted(false) -- inferred equivalent call
			end
		end)

		muteSelfButton.SelectionGained:connect(function()
			setIsHighlighted(true) -- inferred equivalent call
		end)
		muteSelfButton.SelectionLost:connect(function()
			setIsHighlighted(false) -- inferred equivalent call
		end)
		muteSelfButton.SelectionImageObject = muteSelfButton:Clone()

		Utility:MakeFocusState(muteSelfButton, "utility-focus-state-playermute")

		local function updatePlayerMuteText(player) -- 2 equivalent calls inferred from this helper
			local text = player and "CoreScripts.InGameMenu.QuickActions.UnmuteSelf"
				or "CoreScripts.InGameMenu.QuickActions.MuteSelf"
			textLabel.Text = localizations[robloxLocaleId]:Format(text)
		end

		updatePlayerMuteText(default.localMuted) -- inferred equivalent call

		eventConnection = default.muteChanged.Event:Connect(function(p)
			v = p
			updateMuteSelfButtonIcon() -- inferred equivalent call
			updatePlayerMuteText(p) -- inferred equivalent call
		end)

		muteSelfButton.Activated:Connect(function()
			default:ToggleMic("InGameMenuPlayers")
			if voiceAnalytics then
				voiceAnalytics:onToggleMuteSelf(v)
			end
		end)

		if GetFFlagCleanupMuteSelfButton() then
			return muteSelfButton
		end
		guiObject = muteSelfButton
	end

	local function addMuteButtonExperience() -- 3 equivalent calls inferred from this helper
		if enabled then
			return
		end

		if GetFFlagCleanupMuteSelfButton() then
			guiObject = fn6()
		else
			fn6()
		end
	end

	if GetFFlagEnableConsoleJoinVoice() then
		fn3 = function()
			local row = createRow("ImageButton", nil, true)
			row.Size = UDim2.new(1, 0, 0, 52)
			row.Size = udim
			row.AnchorPoint = Vector2.new(0, 0)

			local textLabel = row.TextLabel
			textLabel.Size = UDim2.new(1, -60, 0, 0)
			textLabel.TextTruncate = Enum.TextTruncate.AtEnd

			textLabel.Font = Theme.font(Enum.Font.SourceSansSemibold, "Semibold")
			textLabel.AutoLocalize = false
			if defineFastFlag then
				textLabel.Text = localizations[robloxLocaleId]:Format("Feature.SettingsHub.Action.ConnectVoiceChat")
			else
				textLabel.Text = "Connect Voice Chat"
			end

			local icon = row.Icon
			icon.AnchorPoint = Vector2.new(0, 0.5)
			icon.Position = UDim2.new(0, 18, 0.5, 0)

			local iconscontrolspublicAudioJoin = uiblox["icons/controls/publicAudioJoin"]
			local iconscontrolspublicAudioJoin2
			if iconscontrolspublicAudioJoin then
				iconscontrolspublicAudioJoin2 = uiblox["icons/controls/publicAudioJoin"]
			else
				iconscontrolspublicAudioJoin2 = Theme.Images["icons/controls/publicAudioJoin"]
			end
			if iconscontrolspublicAudioJoin2 then
				if iconscontrolspublicAudioJoin then
					icon.Text = iconscontrolspublicAudioJoin2.name
					icon.FontFace = BuilderIcons.Font[iconscontrolspublicAudioJoin2.variant]
				else
					icon.Image = iconscontrolspublicAudioJoin2.Image
					icon.ImageRectOffset = iconscontrolspublicAudioJoin2.ImageRectOffset
					icon.ImageRectSize = iconscontrolspublicAudioJoin2.ImageRectSize
				end
			end

			local function setIsHighlighted(isHighlighted) -- 6 equivalent calls inferred from this helper
				if isHighlighted then
					row.ImageTransparency = 0.65
				else
					row.ImageTransparency = 0.85
				end
			end

			row.InputBegan:Connect(function()
				setIsHighlighted(true) -- inferred equivalent call
			end)
			row.InputEnded:Connect(function()
				setIsHighlighted(false) -- inferred equivalent call
			end)
			row.Activated:Connect(function()
				setIsHighlighted(false) -- inferred equivalent call
			end)
			row.TouchPan:Connect(function(_, totalTranslation)
				if math.abs(totalTranslation.Y) > 20 then
					setIsHighlighted(false) -- inferred equivalent call
				end
			end)

			row.SelectionGained:connect(function()
				setIsHighlighted(true) -- inferred equivalent call
			end)
			row.SelectionLost:connect(function()
				setIsHighlighted(false) -- inferred equivalent call
			end)
			row.SelectionImageObject = row:Clone()

			Utility:MakeFocusState(row, "utility-focus-state-joinVoice")

			row.Activated:Connect(function()
				default.pendingConnectionSource = Constants.VOICE_CONNECTION_SOURCE.SETTINGS_TOGGLE_ON
				default:JoinVoice()
			end)

			return row
		end
	end

	local function addJoinVoiceButton() -- 1 equivalent call inferred from this helper
		if not shouldShowJoinVoiceButton() or guiObject2 then
			return
		end

		guiObject2 = fn3()
	end

	local function createInspectButtonImage(fn7) -- 1 equivalent call inferred from this helper
		local styledImageButton = Utility:MakeStyledImageButton(
			"InspectButton",
			"icons/actions/zoomIn",
			UDim2.new(0, Theme.ButtonHeight, 0, Theme.ButtonHeight),
			UDim2.new(0, 28, 0, 28),
			fn7
		)
		return styledImageButton
	end

	local function resizeInspectButton(parent, player, p, p2)
		local inspect = parent:FindFirstChild("Inspect")
		if inspect and p == p2 then
			return
		end

		if inspect then
			inspect:Destroy()
		end

		local function fn7()
			RbxAnalyticsService:SetRBXEventStream(
				ResourcesConstants.AnalyticsTargetName,
				ResourcesConstants.AnalyticsExamineAvatarName,
				ResourcesConstants.AnalyticsMenuActionName,
				{
					playsessionid = newPage.playSessionId,
					universeid = tostring(game.GameId),
				}
			)

			GuiService:InspectPlayerFromUserIdWithCtx(player.UserId, "escapeMenu")
			newPage.HubRef:SetVisibility(false)
		end

		local inspect2 = createInspectButtonImage(fn7) -- inferred equivalent call

		inspect2.Name = "Inspect"
		inspect2.LayoutOrder = 2
		inspect2.Selectable = true
		inspect2.Parent = parent
		Utility:MakeFocusState(inspect2, "utility-focus-state" .. "-inspect-" .. player.Name)
	end

	local function resizePlatformName(parent, platformName, kind: string?)
		local platformNameContainer = parent:FindFirstChild("PlatformNameContainer")

		if platformNameContainer then
			platformNameContainer:Destroy()
		end

		if platformName == nil then
			return
		end

		local platformNameContainer2 = Instance.new("Frame")
		platformNameContainer2.Name = "PlatformNameContainer"
		platformNameContainer2.BackgroundTransparency = 1
		platformNameContainer2.ZIndex = 3
		platformNameContainer2.Position = UDim2.new(0, 0, 0, 0)
		platformNameContainer2.Size = UDim2.new(0, 0, 1, 0)
		platformNameContainer2.AutomaticSize = Enum.AutomaticSize.X
		platformNameContainer2.Selectable = false
		platformNameContainer2.LayoutOrder = -1
		platformNameContainer2.Parent = parent

		local fn7

		if
			game:GetEngineFeature("PlatformFriendsService")
			and game:GetEngineFeature("PlatformFriendsProfile")
			and result2
			and result2:IsProfileEnabled()
			and kind
			and kind ~= ""
		then
			fn7 = function()
				result2:ShowProfile(kind)
			end
		end

		local styledButton, v = Utility:MakeStyledButton(
			"consoleNameContainer",
			platformName,
			UDim2.new(0, 0, 0, Theme.ButtonHeight),
			fn7
		)
		styledButton.AnchorPoint = Vector2.new(0, 0.5)
		styledButton.Position = UDim2.fromScale(0, 0.5)
		styledButton.AutomaticSize = Enum.AutomaticSize.X
		styledButton.Parent = platformNameContainer2

		v.Size = UDim2.fromScale(0, 1)
		v.AutoLocalize = false
		v.TextSize = Theme.platformNameTextSize
		v.TextScaled = false
		v.TextWrapped = false
		v.AutomaticSize = Enum.AutomaticSize.X

		local imageLabel = Create("ImageLabel")({
			Name = "iconLabel",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = Theme.platformNameIconSize,
			Image = "rbxasset://textures/ui/Shell/Icons/PlatformLogo@3x.png",
			ImageColor3 = Color3.new(1, 1, 1),
		})
		imageLabel.Parent = styledButton

		local uiListLayout = Create("UIListLayout")({
			Name = "PLatformNameUIListLayout",
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 12),
		})
		uiListLayout.Parent = styledButton

		imageLabel.LayoutOrder = 1
		v.LayoutOrder = 2

		Create("UIPadding")({
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			Parent = styledButton,
		})

		return platformNameContainer2
	end

	local function fn7()
		local row = createRow("ImageLabel", true)
		row.TextLabel.Name = "DisplayNameLabel"
		row.SecondRow.Name = "NameLabel"
		row.Selectable = false
		row.SelectionGroup = true
		if GetFFlagLuaAppEnableOpenTypeSupport() then
			row.NameLabel.OpenTypeFeatures = OpenTypeSupport:getUserNameStylisticAlternative()
		end
		local rightSideButtons = Instance.new("Frame")
		rightSideButtons.Name = "RightSideButtons"
		rightSideButtons.BackgroundTransparency = 1
		rightSideButtons.ZIndex = 2
		rightSideButtons.Position = UDim2.new(0, 0, 0, 0)
		rightSideButtons.Size = UDim2.new(1, -12, 1, 0)
		rightSideButtons.Parent = row

		local function fn8(guiObject) -- 2 equivalent calls inferred from this helper
			if row then
				if
					GuiService.SelectedCoreObject
					and GuiService.SelectedCoreObject ~= guiObject
					and GuiService.SelectedCoreObject.Parent == rightSideButtons
				then
					row.ImageTransparency = 0.65
				else
					row.ImageTransparency = 0.85
				end
			end
		end

		local frame
		rightSideButtons.ChildAdded:connect(function(guiObject)
			if guiObject:IsA("GuiObject") then
				if frame and guiObject ~= frame then
					frame:Destroy()
					frame = nil
				end
				guiObject.SelectionGained:connect(function()
					fn8(nil) -- inferred equivalent call
				end)
				guiObject.SelectionLost:connect(function()
					fn8(guiObject) -- inferred equivalent call
				end)
			end
		end)

		frame = Instance.new("Frame")
		frame.Selectable = true
		frame.Size = UDim2.new(1, 0, 1, 0)
		frame.BackgroundTransparency = 1
		frame.SelectionImageObject = frame:Clone()
		frame.Parent = rightSideButtons

		local rightSideListLayout = Instance.new("UIListLayout")
		rightSideListLayout.Name = "RightSideListLayout"
		rightSideListLayout.FillDirection = Enum.FillDirection.Horizontal
		rightSideListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		rightSideListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		rightSideListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		rightSideListLayout.Padding = UDim.new(0, 12)
		rightSideListLayout.Parent = rightSideButtons

		pcall(function()
			row.NameLabel.Localize = false

			row.DisplayNameLabel.Localize = false
		end)

		return row
	end

	local function managePlayerNameCutoff(instance, player)
		local lastValue
		local childAddedConnection
		local function reportFlagChanged(guiObject, kind: string, text)
			if kind == "AbsolutePosition" and lastValue then
				local x = guiObject.AbsolutePosition.X - 20 - instance.NameLabel.AbsolutePosition.X
				instance.NameLabel.Text = "@" .. player.Name
				instance.DisplayNameLabel.Text = player.DisplayName
				if text then
					instance.DisplayNameLabel.Text = text
				end

				local result = utf8.len(player.DisplayName)
				if text then
					result = utf8.len(text)
				end

				while x < instance.NameLabel.TextBounds.X and result > 0 do
					if text then
						local result4 = utf8.offset(text, result)
						instance.NameLabel.Text = string.sub(text, 1, result4) .. "..."
					else
						local result4 = utf8.offset(player.DisplayName, result)
						instance.NameLabel.Text = string.sub(player.DisplayName, 1, result4) .. "..."
					end
					result -= 1
				end

				local text2 = "@" .. player.Name
				local result4 = string.len(text2)
				while x < instance.NameLabel.TextBounds.X and result4 > 0 do
					instance.NameLabel.Text = string.sub(text2, 1, result4) .. "..."
					result4 -= 1
				end
			end
		end

		local function reportFlagChangedWithCombinedName(guiObject, _, _)
			if defineFastFlag7 and not player.UserId then
				reportFlagChanged(guiObject, "AbsolutePosition")
			else
				UserProfileStore.get().fetchNamesByUserIds({ tostring(player.UserId) }, function(p)
					local displayNameLabel = getDisplayNameLabel(instance) -- inferred equivalent call
					if displayNameLabel == nil then
						return
					end
					local text = getInExperienceCombinedName(p.data) -- inferred equivalent call
					if string.len(text) > 0 and text ~= displayNameLabel.Text then
						reportFlagChanged(guiObject, "AbsolutePosition", text)
					elseif player.DisplayName ~= displayNameLabel.Text then
						reportFlagChanged(guiObject, "AbsolutePosition")
					end
				end)
			end
		end

		if not isEngineTruncationEnabledForIngameSettings() then
			Utility:OnResized(instance.NameLabel, function(_, p)
				if lastValue ~= nil and lastValue == p then
					return
				end

				p = p and not useOptimizedPortraitLayout() -- inferred equivalent call
				lastValue = p
				if p then
					if childAddedConnection == nil then
						childAddedConnection = instance.RightSideButtons.ChildAdded:connect(function(child)
							if child.Name == "Inspect" then
								child.Changed:connect(function(_)
									reportFlagChangedWithCombinedName(child, "AbsolutePosition")
								end)
								reportFlagChangedWithCombinedName(child, "AbsolutePosition")
							end
						end)
					end
					local inspect = instance.RightSideButtons:FindFirstChild("Inspect")
					if inspect then
						inspect.Changed:connect(function(p)
							reportFlagChangedWithCombinedName(inspect, p)
						end)

						reportFlagChangedWithCombinedName(inspect, "AbsolutePosition")
					end
				else
					if not instance:FindFirstChild("NameLabel") then
						return
					end
					instance.NameLabel.Text = "@" .. player.Name
					if defineFastFlag7 and not player.UserId then
						instance.DisplayNameLabel.Text = player.DisplayName
					else
						UserProfileStore.get().fetchNamesByUserIds({ tostring(player.UserId) }, function(p)
							local displayNameLabel = getDisplayNameLabel(instance) -- inferred equivalent call
							if displayNameLabel == nil then
								return
							end
							local text = getInExperienceCombinedName(p.data) -- inferred equivalent call
							if string.len(text) > 0 and text ~= displayNameLabel.Text then
								displayNameLabel.Text = text
							else
								local displayName = player.DisplayName
								if displayName ~= displayNameLabel.Text then
									displayNameLabel.Text = displayName
								end
							end
						end)
					end
				end
			end)
		end

		local function getNearestRightSideButtonXPosition()
			local x

			for _, button in pairs(instance.RightSideButtons:GetChildren()) do
				if button:IsA("ImageButton") and (not x or x > button.AbsolutePosition.X) then
					x = button.AbsolutePosition.X
				end
			end

			return x
		end

		local lastNearestRightSideButtonXPosition
		local function rightSideButtonsChanged()
			local nearestRightSideButtonXPosition = getNearestRightSideButtonXPosition()

			if nearestRightSideButtonXPosition == lastNearestRightSideButtonXPosition then
				return
			end
			lastNearestRightSideButtonXPosition = nearestRightSideButtonXPosition

			local udim
			if nearestRightSideButtonXPosition then
				udim = UDim2.new(
					0,
					nearestRightSideButtonXPosition - instance.NameLabel.AbsolutePosition.X - 20,
					0,
					0
				)
			else
				udim = UDim2.new(1, -20, 0, 0)
			end

			instance.NameLabel.Size = udim
			instance.DisplayNameLabel.Size = udim
			instance.NameLabel.Text = if defineFastFlag4 then formatUsername(player.Name) else "@" .. player.Name
			if defineFastFlag7 and not player.UserId then
				instance.DisplayNameLabel.Text = player.DisplayName
			else
				UserProfileStore.get().fetchNamesByUserIds({ tostring(player.UserId) }, function(p)
					local displayNameLabel = getDisplayNameLabel(instance) -- inferred equivalent call
					if displayNameLabel == nil then
						return
					end
					local text = getInExperienceCombinedName(p.data) -- inferred equivalent call
					if string.len(text) > 0 and text ~= displayNameLabel.Text then
						displayNameLabel.Text = text
					else
						local displayName = player.DisplayName
						if displayName ~= displayNameLabel.Text then
							displayNameLabel.Text = displayName
						end
					end
				end)
			end
		end

		if isEngineTruncationEnabledForIngameSettings() then
			childAddedConnection = instance.RightSideButtons.ChildAdded:connect(function(child)
				rightSideButtonsChanged()
				child:GetPropertyChangedSignal("AbsolutePosition"):Connect(rightSideButtonsChanged)
			end)

			rightSideButtonsChanged()
		end
	end

	local function canShareCurrentGame(): boolean -- 2 equivalent calls inferred from this helper
		return localPlayer.UserId > 0
	end

	local players
	local instances = {}
	local nameSet = {}

	local flag3 = false

	local function updateAllMuteButtons()
		if not instance then
			return
		elseif not default.voiceUIVisible then
			return
		end

		local players = Players:GetPlayers()
		local flag4 = true
		for _, player in ipairs(players) do
			local instance2 = instances[player.Name]

			if not player or not instance2 then
				continue
			end
			local participant = default.participants[tostring(player.UserId)]

			if participant and not participant.isMutedLocally then
				flag4 = false
			end

			muteButtonUpdate(instance2, participant)
		end

		if flag4 then
			flag = true
		else
			flag = false
		end
		local text = flag and RobloxTranslator:FormatByKey("Feature.SettingsHub.Action.UnmuteAll")
			or RobloxTranslator:FormatByKey("Feature.SettingsHub.Action.MuteAll")

		if not instance or not instance:FindFirstChild("TextLabel") then
			return
		end
		instance.TextLabel.Text = text
		instance.Icon.Image = default:GetIcon(flag and "MuteAll" or "UnmuteAll", "Misc")
	end

	local function destroyAllUserMuteButtons()
		local players = Players:GetPlayers()
		for _, player in players do
			local instance = instances[player.Name]
			if instance then
				local rightSideButtons = instance:FindFirstChild("RightSideButtons")
				if rightSideButtons then
					local muteStatusButton = rightSideButtons:FindFirstChild("MuteStatusButton")
					if muteStatusButton then
						if GuiService.SelectedCoreObject == muteStatusButton then
							if UserInputService.GamepadEnabled then
								GuiService.SelectedCoreObject = selectedCoreObject
							else
								GuiService.SelectedCoreObject = nil
							end
						end
						muteStatusButton:Destroy()
					end
				end
			end
		end
	end

	local function onEvent(_)
		newPage.LastSelectableObjects = {}
		if FFlagIEMTabFocusNav and not newPage.ButtonsContainer.Visible then
			newPage.FirstSelectableObjects = {}
		end
		players = Players:GetPlayers()

		if enabled then
			table.sort(players, function(a, b): boolean
				local name = a.Name:lower()
				local name2 = b.Name:lower()

				if a == localPlayer then
					name = " "
				end
				if b == localPlayer then
					name2 = " "
				end
				return name < name2
			end)
		else
			table.sort(players, function(a, b)
				return a.Name:lower() < b.Name:lower()
			end)
		end

		local v = 20
		if Utility:IsSmallTouchScreen() or Utility:IsPortrait() then
			v = 85
		end

		local voiceUIVisible = flag2 and not instance and default.voiceUIVisible
		local v2 = FFlagHidePeoplePageInviteFriends and FFlagAddInviteFriendsIntegration and isSideSheetEnabled
		local v3 = canShareCurrentGame() and not selectedCoreObject and not RunService:IsStudio() and not v2 -- inferred equivalent call
		if (v3 or voiceUIVisible) and not frame then
			frame = Create("Frame")({
				Name = "Holder",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Parent = newPage.Page,
				LayoutOrder = 1,
			})
			uiListLayout = Create("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 20),
				Parent = frame,
			})
		end

		local function layoutMuteAll()
			if not frame then
				frame = Create("Frame")({
					Name = "Holder",
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 52),
					Parent = newPage.Page,
					LayoutOrder = 1,
				})
			end
			selectedCoreObject.Parent = frame
			selectedCoreObject.Size = udim
			instance.Parent = frame
		end

		local flag4 = not RunService:IsStudio()
		if canShareCurrentGame() and not selectedCoreObject and flag4 and not v2 then -- inferred equivalent call
			local result4 = GameInviteAnalyticsManager:withButtonName(GameInviteAnalyticsManager.ButtonName.SettingsHub)

			selectedCoreObject = fn4()
			selectedCoreObject.Activated:connect(function()
				result4:inputShareGameEntryPoint()

				newPage.HubRef:InviteToGame()
			end)

			selectedCoreObject.LayoutOrder = 1
			if voiceUIVisible then
				selectedCoreObject.Parent = frame
			else
				selectedCoreObject.Parent = newPage.Page
			end
		end

		if GetFFlagEnableConsoleJoinVoice() and shouldShowJoinVoiceButton() then
			addJoinVoiceButton() -- inferred equivalent call

			fn2()
		end

		if FFlagIEMTabFocusNav then
			if voiceUIVisible then
				table.insert(newPage.FirstSelectableObjects, instance)
			end
			if v3 then
				table.insert(newPage.FirstSelectableObjects, selectedCoreObject)
			end
			if voiceUIVisible or v3 then
				newPage.FirstSelectableObjectsUpdated:fire()
			end
		end

		local inspectMenuEnabled = GuiService:GetInspectMenuEnabled()

		for i = 1, #players do
			local player = players[i]

			local instance2 = instances[player.Name]

			if player then
				nameSet[player.Name] = true

				if not instance2 or not instance2.Parent then
					instance2 = fn7((i - 1) * 80 + v)
					instance2.Parent = newPage.Page
					instances[player.Name] = instance2
				end
				instance2.Name = "PlayerLabel" .. player.Name

				if flag2 then
					local participant = default.participants[tostring(player.UserId)]
					muteButtonUpdate(instance2, participant)
				end

				local playerImage = SocialUtil.GetPlayerImage(
					math.max(1, player.UserId),
					Enum.ThumbnailSize.Size100x100,
					Enum.ThumbnailType.AvatarThumbnail
				)
				instance2.Icon.Image = playerImage

				instance2.NameLabel.Text = if defineFastFlag4 then formatUsername(player.Name) else "@" .. player.Name

				instance2.ImageTransparency = 0.85

				instance2.LayoutOrder = i + 1

				if isEngineTruncationEnabledForIngameSettings() then
					instance2.NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
					instance2.DisplayNameLabel.TextTruncate = Enum.TextTruncate.AtEnd
				end

				managePlayerNameCutoff(instance2, player)

				friendStatusCreate(instance2, player)

				local v4
				Utility:OnResized(instance2, function(_, p)
					local rightSideButtons = instance2:FindFirstChild("RightSideButtons")
					local displayNameLabel = instance2:FindFirstChild("DisplayNameLabel")
					local nameLabel = instance2:FindFirstChild("NameLabel")
					local rightSideListLayout = rightSideButtons
						and rightSideButtons:FindFirstChild("RightSideListLayout")
					if useOptimizedPortraitLayout() then -- inferred equivalent call
						instance2.Size = UDim2.new(1, 0, 0, 105)

						if displayNameLabel then
							if nameLabel then
								displayNameLabel.Position = UDim2.new(0, 60, 0.275, -10)
								nameLabel.Position = UDim2.new(0, 60, 0.275, 12)
							else
								displayNameLabel.Position = UDim2.new(0, 60, 0.275, 0)
							end
						end

						if rightSideButtons then
							rightSideButtons.Position = UDim2.new(0, 57, 0, -2)
							rightSideButtons.Size = UDim2.new(1, -12, 0.99, -8)
						end

						if rightSideListLayout then
							rightSideListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
							rightSideListLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
						end
					else
						instance2.Size = UDim2.new(1, 0, 0, 62)

						if displayNameLabel then
							if nameLabel then
								displayNameLabel.Position = UDim2.new(0, 60, 0.5, -10)
								nameLabel.Position = UDim2.new(0, 60, 0.5, 12)
							else
								displayNameLabel.Position = UDim2.new(0, 60, 0.5, 0)
							end
						end

						if rightSideButtons then
							rightSideButtons.Position = UDim2.new(0, 0, 0, 0)
							rightSideButtons.Size = UDim2.new(1, -12, 1, 0)
						end

						if rightSideListLayout then
							rightSideListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
							rightSideListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
						end
					end

					if rightSideButtons then
						resizeFriendButton(rightSideButtons, player, p, v4)
						resizeBlockButton(rightSideButtons, player, p, v4)
						if inspectMenuEnabled then
							resizeInspectButton(rightSideButtons, player, p, v4)
						end
						v4 = p
					end
				end)

				reportAbuseButtonCreate(instance2, player)

				if i == #players then
					local rightSideButtons = instance2:FindFirstChild("RightSideButtons")
					if rightSideButtons then
						for _, button in rightSideButtons:GetChildren() do
							if button:IsA("ImageButton") then
								table.insert(newPage.LastSelectableObjects, button)
							end
						end
						newPage.LastSelectableObjectsUpdated:fire()
					end
				end
				if FFlagIEMTabFocusNav and i == 1 and #newPage.FirstSelectableObjects == 0 then
					local rightSideButtons = instance2:FindFirstChild("RightSideButtons")
					if rightSideButtons then
						for _, button in rightSideButtons:GetChildren() do
							if button:IsA("ImageButton") then
								table.insert(newPage.FirstSelectableObjects, button)
							end
						end
						newPage.FirstSelectableObjectsUpdated:fire()
					end
				end
			end
		end

		if voiceUIVisible then
			instance = fn5()
			instance.Activated:connect(function()
				flag = not flag
				local text = flag and RobloxTranslator:FormatByKey("Feature.SettingsHub.Action.UnmuteAll")
					or RobloxTranslator:FormatByKey("Feature.SettingsHub.Action.MuteAll")
				instance.TextLabel.Text = text
				instance.Icon.Image = default:GetIcon(flag and "MuteAll" or "UnmuteAll", "Misc")
				if GetFFlagVoiceChatUILogging() then
					result:debug("{} all players", flag and "Muting" or "Unmuting")
				end

				if voiceAnalytics then
					voiceAnalytics:onToggleMuteAll(flag)
				end

				default:MuteAll(flag, Constants.VOICE_CONTEXT_TYPE.IN_GAME_MENU)
				updateAllMuteButtons()
			end)

			instance.LayoutOrder = 1

			local flag5 = not defineFastFlag5 or selectedCoreObject ~= nil

			if flag5 then
				layoutMuteAll()
			else
				instance.Parent = frame
			end
			fn2()
		end

		local v4 = if defineFastFlag7
			then Cryo.List.filterMap(players, function(player): string?
				if not player.UserId then
					return nil
				end
				return tostring(player.UserId)
			end)
			else Cryo.List.filter(players, function(player)
				return tostring(player.UserId)
			end)

		for _, player in ipairs(players) do
			local instance2 = instances[player.Name]
			instance2.DisplayNameLabel.Text = player.DisplayName
		end
		UserProfileStore.get().fetchNamesByUserIds(v4, function(p)
			local data = p.data
			for _, v in data do
				local username = v.names.getUsername(false)
				local instance = instances[username]
				if instance then
					local text = v.names.getInExperienceCombinedName(false)
					if string.len(text) > 0 and text ~= instance.DisplayNameLabel.Text then
						instance.DisplayNameLabel.Text = text
					end
					local rightSideButtons = instance:FindFirstChild("RightSideButtons")
					local platformName

					if v.names.getPlatformName(false) ~= "" then
						platformName = v.names.getPlatformName(false)
					end

					if
						game:GetEngineFeature("PlatformFriendsService")
						and game:GetEngineFeature("PlatformFriendsProfile")
					then
						resizePlatformName(rightSideButtons, platformName, v.getPlatformProfileId(false))
					else
						resizePlatformName(rightSideButtons, platformName)
					end
				end
			end
		end, FFlagUserProfilePlatformProfile)

		local count = 0
		if flag2 and not flag3 then
			result:debug("Setting Up Playerlist Mic Update Renderstep Hook")
			RunService:BindToRenderStep("player-list-mute-update", Enum.RenderPriority.Last.Value, function()
				count += 1

				if count % 3 == 0 then
					updateAllMuteButtons()
					updateMuteSelfButtonIcon() -- inferred equivalent call
				end
			end)
			flag3 = true
		end

		for k, instance2 in pairs(instances) do
			if not nameSet[k] then
				instance2:Destroy()
				instances[k] = nil
			end
		end

		if UserInputService.GamepadEnabled and (not FFlagIEMTabFocusNav or not GuiService.SelectedCoreObject) then
			if GetFFlagCleanupMuteSelfButton() then
				pcall(function()
					if defineFastFlag6 then
						if newPage.Active then
							GuiService.SelectedCoreObject = selectedCoreObject
						end
					else
						GuiService.SelectedCoreObject = selectedCoreObject
					end
				end)
			else
				GuiService.SelectedCoreObject = selectedCoreObject
			end
		end

		Utility:OnResized("MenuPlayerListExtraPageSize", function(_, _)
			local v = 20
			if Utility:IsSmallTouchScreen() or Utility:IsPortrait() then
				v = 85
			end

			local v5 = #players + 1
			if useOptimizedPortraitLayout() then -- inferred equivalent call
				newPage.Page.Size = UDim2.new(1, 0, 0, v + v5 * 123 - 5)
			else
				newPage.Page.Size = UDim2.new(1, 0, 0, v + v5 * 80 - 5)
			end
		end)
	end

	local function onEvent2()
		if flag3 then
			result:debug("Unbinding Playerlist Mic Update Renderstep Hook")
			flag3 = false
			RunService:UnbindFromRenderStep("player-list-mute-update")
		end
	end

	if game:GetEngineFeature("VoiceChatSupported") and not flag2 then
		default:asyncInit()
			:andThen(function()
				flag2 = true
				default:SetupParticipantListeners()
				addMuteButtonExperience() -- inferred equivalent call

				default.participantsUpdate.Event:Connect(function()
					updateAllMuteButtons()
				end)
				default.participantLeft.Event:Connect(function(_, key)
					updateAllMuteButtons()
					guiObjectsByUserId[key] = nil
				end)
				local service = default:getService()
				service.StateChanged:Connect(function(_, newState)
					if newState == Enum.VoiceChatState.Ended then
						muteAllButtonRemove() -- inferred equivalent call
						muteSelfButtonRemove() -- inferred equivalent call
						if GetFFlagEnableConsoleJoinVoice() then
							joinVoiceButtonRemove() -- inferred equivalent call
						end
						flag2 = false
					elseif newState == Enum.VoiceChatState.Joined and flag2 == false then
						flag2 = true
						if GetFFlagEnableConsoleJoinVoice() then
							joinVoiceButtonRemove() -- inferred equivalent call
						end
						onEvent()
					end
				end)

				if not GetFFlagCleanupMuteSelfButton() then
					onEvent()
				end

				default.showVoiceUI.Event:Connect(function()
					if GetFFlagCleanupMuteSelfButton() then
						if not guiObject then
							addMuteButtonExperience() -- inferred equivalent call
						end
					elseif not frame2:FindFirstChild("MuteSelfButton", true) then
						addMuteButtonExperience() -- inferred equivalent call
					end

					if GetFFlagEnableConsoleJoinVoice() then
						joinVoiceButtonRemove() -- inferred equivalent call
					end
					onEvent()
				end)
				default.hideVoiceUI.Event:Connect(function()
					if instance then
						muteAllButtonRemove() -- inferred equivalent call
					end
					muteSelfButtonRemove() -- inferred equivalent call
					destroyAllUserMuteButtons()
					onEvent()
					resetButtonRow() -- inferred equivalent call
				end)
				default.muteAllChanged.Event:Connect(function()
					updateAllMuteButtons()
				end)
			end)
			:catch(function(_)
				if GetFFlagVoiceChatUILogging() then
					result:warning("Failed to init VoiceChatServiceManager")
				end
			end)
	end

	newPage.Displayed.Event:connect(onEvent)
	newPage.Hidden.Event:connect(onEvent2)

	Players.PlayerRemoving:Connect(function(player)
		nameSet[player.Name] = nil

		local instance = instances[player.Name]

		if not instance then
			return
		end

		local rightSideButtons = instance:FindFirstChild("RightSideButtons")
		if not rightSideButtons then
			return
		end

		local friendStatus = rightSideButtons:FindFirstChild("FriendStatus")
		if friendStatus then
			if GuiService.SelectedCoreObject == friendStatus then
				if UserInputService.GamepadEnabled then
					GuiService.SelectedCoreObject = selectedCoreObject
				else
					GuiService.SelectedCoreObject = nil
				end
			end
			friendStatus:Destroy()
		end

		local reportPlayer = rightSideButtons:FindFirstChild("ReportPlayer")
		if reportPlayer then
			if GuiService.SelectedCoreObject == reportPlayer then
				if UserInputService.GamepadEnabled then
					GuiService.SelectedCoreObject = selectedCoreObject
				else
					GuiService.SelectedCoreObject = nil
				end
			end
			reportPlayer:Destroy()
		end

		local muteStatusButton = rightSideButtons:FindFirstChild("MuteStatusButton")
		if muteStatusButton then
			if GuiService.SelectedCoreObject == muteStatusButton then
				if UserInputService.GamepadEnabled then
					GuiService.SelectedCoreObject = selectedCoreObject
				else
					GuiService.SelectedCoreObject = nil
				end
			end
			muteStatusButton:Destroy()
		end

		local blockButton = rightSideButtons:FindFirstChild("BlockButton")
		if blockButton then
			if GuiService.SelectedCoreObject == blockButton then
				if UserInputService.GamepadEnabled then
					GuiService.SelectedCoreObject = selectedCoreObject
				else
					GuiService.SelectedCoreObject = nil
				end
			end
			blockButton:Destroy()
		end

		local inspect = rightSideButtons:FindFirstChild("Inspect")
		if inspect then
			if GuiService.SelectedCoreObject == inspect then
				GuiService.SelectedCoreObject = nil
			end
			inspect:Destroy()
		end

		if GetFFlagDestroyPlayerCardOnLeave() then
			instances[player.Name] = nil
			instance:Destroy()
		end
	end)

	local function removeInspectButtons()
		for _, instance in pairs(instances) do
			local rightSideButtons = instance:FindFirstChild("RightSideButtons")

			if rightSideButtons then
				local inspect = rightSideButtons:FindFirstChild("Inspect")
				if inspect then
					if GuiService.SelectedCoreObject == inspect then
						GuiService.SelectedCoreObject = nil
					end
					inspect:Destroy()
				end
			end
		end
	end

	GuiService.InspectMenuEnabledChangedSignal:Connect(function(flag)
		if not flag then
			removeInspectButtons()
		end
	end)

	function newPage:CreateMenuButtonsContainer()
		if newPage.buttonsContainerRoot then
			return
		end

		newPage.buttonsContainerRoot = ReactRoblox.createRoot(frame2)
		local experienceControlStore = newPage.HubRef:GetExperienceControlStore()
		newPage.buttonsContainerRoot:render(React.createElement(MenuButtonsContainer, {
			onLeaveGame = experienceControlStore.onLeaveGame,
			onRespawn = experienceControlStore.onRespawn,
			onResume = experienceControlStore.onResume,
			setAddMenuKeyBindings = function() end,
			setRemoveMenuKeyBindings = function() end,
			getVisibility = function(): boolean
				return true
			end,
			getCanRespawn = experienceControlStore.getCanRespawn,
		}))
	end

	function newPage:UnmountMenuButtonsContainer()
		if newPage.buttonsContainerRoot then
			newPage.buttonsContainerRoot:unmount()
			newPage.buttonsContainerRoot = nil
		end
	end

	return newPage
end

local newPage = Initialize()

return newPage