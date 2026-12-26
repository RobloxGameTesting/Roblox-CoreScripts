local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local Chat = game:GetService("Chat")
local RunService = game:GetService("RunService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local GuiService = game:GetService("GuiService")
local CorePackages = game:GetService("CorePackages")
local TextChatService = game:GetService("TextChatService")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui:WaitForChild("Modules")
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local GameTranslator = require(RobloxGui.Modules.GameTranslator)
local AvatarContextMenu = Modules:WaitForChild("AvatarContextMenu")
local ContextMenuUtil = require(AvatarContextMenu:WaitForChild("ContextMenuUtil"))
local ThemeHandler = require(AvatarContextMenu.ThemeHandler)

local BlockingUtility = require(CorePackages.Workspace.Packages.BlockingUtility)
local t = require(CorePackages.Packages.t)
local ArgCheck = require(CorePackages.Workspace.Packages.ArgCheck)
local ExpChat = require(CorePackages.Workspace.Packages.ExpChat)

local FFlagAvatarContextMenuItemsChatButtonRefactor = require(Modules.Flags.FFlagAvatarContextMenuItemsChatButtonRefactor)

local FFlagWhisperEmoteOnAvatarContextMenuWithExpChat = require(Modules.Common.Flags.FFlagWhisperEmoteOnAvatarContextMenuWithExpChat)

local localPlayer = Players.LocalPlayer
while not localPlayer do
	Players.PlayerAdded:wait()
	localPlayer = Players.LocalPlayer
end

local set = {
	[Enum.AvatarContextMenuOption.Chat] = true,
	[Enum.AvatarContextMenuOption.Friend] = true,
	[Enum.AvatarContextMenuOption.Emote] = true,
	[Enum.AvatarContextMenuOption.InspectMenu] = true,
}

local dict = {}
local layoutOrder = 0

local ContextMenuItems = {}
ContextMenuItems.__index = ContextMenuItems

function ContextMenuItems:UpdateInspectMenuEnabled()
	local inspectMenuEnabled = GuiService:GetInspectMenuEnabled()

	if inspectMenuEnabled ~= set[Enum.AvatarContextMenuOption.InspectMenu] then
		set[Enum.AvatarContextMenuOption.InspectMenu] = inspectMenuEnabled
	end
end

function ContextMenuItems:ClearMenuItems()
	local children = self.MenuItemFrame:GetChildren()
	for i = 1, #children do
		if children[i]:IsA("GuiObject") then
			children[i]:Destroy()
		end
	end
end

function ContextMenuItems:AddCustomAvatarMenuItem(key, event)
	layoutOrder += 1
	dict[key] = {
		event = event,
		layoutOrder = layoutOrder,
	}
end

function ContextMenuItems:RemoveCustomAvatarMenuItem(key)
	dict[key] = nil
end

function ContextMenuItems:IsContextAvatarEnumItem(value): boolean
	local enumItems = Enum.AvatarContextMenuOption:GetEnumItems()
	for i = 1, #enumItems do
		if value == enumItems[i] then
			return true
		end
	end
	return false
end

function ContextMenuItems:EnableDefaultMenuItem(key)
	set[key] = true
end

function ContextMenuItems:RemoveDefaultMenuItem(key)
	set[key] = false
end

function ContextMenuItems:RegisterCoreMethods()
	local function addMenuItemFunc(value)
		if type(value) == "table" then
			local v = ""
			if value[1] and type(value[1]) == "string" then
				v = value[1]
			else
				error("AddAvatarContextMenuOption first argument must be a table or Enum.AvatarContextMenuOption")
			end

			if value[2] and typeof(value[2]) == "Instance" and value[2].ClassName == "BindableEvent" then
				self:AddCustomAvatarMenuItem(v, value[2])
			else
				error("AddAvatarContextMenuOption second table entry must be a BindableEvent")
			end
		elseif typeof(value) == "EnumItem" then
			if self:IsContextAvatarEnumItem(value) then
				self:EnableDefaultMenuItem(value)
			else
				error("AddAvatarContextMenuOption given EnumItem is not valid")
			end
		else
			error("AddAvatarContextMenuOption first argument must be a table or Enum.AvatarContextMenuOption")
		end
	end
	StarterGui:RegisterSetCore("AddAvatarContextMenuOption", addMenuItemFunc)
	local function removeMenuItemFunc(value)
		if type(value) == "string" then
			self:RemoveCustomAvatarMenuItem(value)
		elseif typeof(value) == "EnumItem" then
			if self:IsContextAvatarEnumItem(value) then
				self:RemoveDefaultMenuItem(value)
			else
				error("RemoveAvatarContextMenuOption given EnumItem is not valid")
			end
		else
			error("RemoveAvatarContextMenuOption first argument must be a string or Enum.AvatarContextMenuOption")
		end
	end
	StarterGui:RegisterSetCore("RemoveAvatarContextMenuOption", removeMenuItemFunc)
end

function ContextMenuItems:CreateCustomMenuItems()
	for k, v in pairs(dict) do
		RbxAnalyticsService:TrackEvent("Game", "AvatarContextMenuCustomButton", "name: " .. tostring(k))
		local function customButtonFunc()
			if self.CloseMenuFunc then
				self:CloseMenuFunc()
			end

			v.event:Fire(self.SelectedPlayer)
		end
		k = GameTranslator:TranslateGameText(self.MenuItemFrame, k)
		local customButton = ContextMenuUtil:MakeStyledButton(
			"CustomButton",
			k,
			UDim2.new(0.96, 0, 0, 52),
			customButtonFunc,
			ThemeHandler:GetTheme()
		)
		customButton.Name = "CustomButton"
		customButton.LayoutOrder = v.layoutOrder
		customButton.Parent = self.MenuItemFrame
	end
end

local formatted = "Add Friend"
local text = "Friends"
local text2 = "Friend Request Pending"
local text3 = "Accept Friend Request"
local text4 = "Player Blocked"

function ContextMenuItems:CreateFriendButton(friendStatus, flag)
	formatted = RobloxTranslator:FormatByKey("Corescripts.AvatarContextMenu.AddFriend")
	text = RobloxTranslator:FormatByKey("Corescripts.AvatarContextMenu.Friends")
	text2 = RobloxTranslator:FormatByKey("Corescripts.AvatarContextMenu.FriendRequestPending")
	text3 = RobloxTranslator:FormatByKey("Corescripts.AvatarContextMenu.AcceptFriendRequest")
	text4 = RobloxTranslator:FormatByKey("Corescripts.AvatarContextMenu.PlayerBlocked")

	local instance = self.MenuItemFrame:FindFirstChild("FriendStatus")
	if instance then
		instance:Destroy()
		instance = nil
	end

	local guiObject

	local function fn()
		if guiObject and instance.Selectable then
			instance.Selectable = false
			guiObject.TextTransparency = 0.75
			guiObject.Text = text2
			RbxAnalyticsService:ReportCounter("AvatarContextMenu-RequestFriendship")
			RbxAnalyticsService:TrackEvent("Game", "RequestFriendship", "AvatarContextMenu")
			localPlayer:RequestFriendship(self.SelectedPlayer)
		end
	end

	instance, guiObject = ContextMenuUtil:MakeStyledButton(
		"FriendStatus",
		formatted,
		UDim2.new(0.96, 0, 0, 52),
		fn,
		ThemeHandler:GetTheme()
	)

	if flag then
		instance.Selectable = false
		guiObject.TextTransparency = 0.75
		guiObject.Text = text4
	elseif friendStatus == Enum.FriendStatus.Friend then
		instance.Selectable = false
		guiObject.TextTransparency = 0.75
		guiObject.Text = text
	elseif friendStatus == Enum.FriendStatus.FriendRequestSent then
		instance.Selectable = false
		guiObject.TextTransparency = 0.75
		guiObject.Text = text2
	elseif friendStatus == Enum.FriendStatus.FriendRequestReceived then
		guiObject.Text = text3
	else
		instance.Selectable = true
		guiObject.TextTransparency = 0
	end

	instance.LayoutOrder = layoutOrder + 1
	instance.Parent = self.MenuItemFrame
end

function ContextMenuItems:UpdateFriendButton(friendStatus, p)
	local friendStatus2 = self.MenuItemFrame:FindFirstChild("FriendStatus")
	if friendStatus2 then
		self:CreateFriendButton(friendStatus, p)
	end
end

function ContextMenuItems:CreateInspectAndBuyButton()
	local function browseItems()
		if self.CloseMenuFunc then
			self:CloseMenuFunc()
		end

		if not set[Enum.AvatarContextMenuOption.InspectMenu] then
			warn("The Inspect Menu is not currently available.")
			return
		end

		GuiService:InspectPlayerFromUserIdWithCtx(self.SelectedPlayer.UserId, "avatarContextMenu")
	end
	local styledButton = ContextMenuUtil:MakeStyledButton(
		"View",
		RobloxTranslator:FormatByKey("InGame.InspectMenu.Action.View"),
		UDim2.new(0.96, 0, 0, 52),
		browseItems,
		ThemeHandler:GetTheme()
	)
	styledButton.LayoutOrder = layoutOrder + 4
	styledButton.Parent = self.MenuItemFrame
end

local function findFirstTextChannel()
	local rbxGeneral = TextChatService:FindFirstChild("RBXGeneral", true)
	if rbxGeneral then
		return rbxGeneral
	end
	for _, textSource in ipairs(TextChatService:GetDescendants()) do
		if
			textSource:IsA("TextSource")
			and textSource.UserId == Players.LocalPlayer.UserId
			and textSource.CanSend == true
		then
			local parent = textSource.Parent
			if parent:IsA("TextChannel") then
				return parent
			end
		end
	end

	return nil
end

local function isExperienceChatOn(textChatService): boolean -- 3 equivalent calls inferred from this helper
	local success = pcall(function()
		local _legacyChatService = Enum.ChatVersion.LegacyChatService
	end)
	if success and textChatService.ChatVersion == Enum.ChatVersion.TextChatService then
		return true
	end

	return false
end

function ContextMenuItems:CreateEmoteButton()
	local function wave()
		if self.CloseMenuFunc then
			self:CloseMenuFunc()
		end

		RbxAnalyticsService:ReportCounter("AvatarContextMenu-Wave")
		RbxAnalyticsService:TrackEvent("Game", "AvatarContextMenuWave", "placeId: " .. tostring(game.PlaceId))

		Players:Chat("/e wave")

		if isExperienceChatOn(self.TextChatService) then -- inferred equivalent call
			local firstTextChannel = findFirstTextChannel()
			if firstTextChannel then
				firstTextChannel:SendAsync("/e wave")
			end
		end
	end

	local formatted = RobloxTranslator:FormatByKey("Corescripts.AvatarContextMenu.Wave")
	local styledButton = ContextMenuUtil:MakeStyledButton(
		"Wave",
		formatted,
		UDim2.new(0.96, 0, 0, 52),
		wave,
		ThemeHandler:GetTheme()
	)
	styledButton.LayoutOrder = layoutOrder + 5
	styledButton.Parent = self.MenuItemFrame
end

local interface = t.interface({
	localPlayerChatEnabled = t.boolean,
	localPlayerCanChatWithSelectedPlayer = t.boolean,
})

function ContextMenuItems:CreateChatButton(props)
	local FFlagWhisperEmoteOnAvatarContextMenuWithExpChat2 = FFlagWhisperEmoteOnAvatarContextMenuWithExpChat
	if not FFlagWhisperEmoteOnAvatarContextMenuWithExpChat2 and isExperienceChatOn(self.TextChatService) then -- inferred equivalent call
		return
	end

	local flag = false
	local function chatFunc()
		if flag then
			return
		end

		if self.CloseMenuFunc then
			self:CloseMenuFunc()
		end

		RbxAnalyticsService:ReportCounter("AvatarContextMenu-Chat")
		RbxAnalyticsService:TrackEvent("Game", "AvatarContextMenuChat", "placeId: " .. tostring(game.PlaceId))

		if FFlagWhisperEmoteOnAvatarContextMenuWithExpChat2 and isExperienceChatOn(self.TextChatService) then -- inferred equivalent call
			local firstTextChannel = findFirstTextChannel()
			if firstTextChannel then
				task.spawn(function()
					firstTextChannel:SendAsync("/w @" .. self.SelectedPlayer.Name)
				end)
				if ExpChat.Events and ExpChat.Events.AvatarContextMenuWhisperSelected then
					ExpChat.Events.AvatarContextMenuWhisperSelected()
				end
			end
		else
			local ChatSelector = require(RobloxGui.Modules.ChatSelector)
			ChatSelector:SetVisible(true)
			local enterWhisperState = ChatSelector:EnterWhisperState(self.SelectedPlayer)
			if not enterWhisperState then
				local chatBar
				pcall(function()
					chatBar = localPlayer.PlayerGui.Chat.Frame.ChatBarParentFrame.Frame.BoxFrame.Frame.ChatBar
				end)
				if chatBar then
					chatBar.Text = "/w " .. self.SelectedPlayer.Name
				end
				ChatSelector:FocusChatBar()
			end
		end
	end

	local formatted = RobloxTranslator:FormatByKey("Corescripts.AvatarContextMenu.Chat")
	local styledButton, guiObject = ContextMenuUtil:MakeStyledButton(
		"ChatStatus",
		formatted,
		UDim2.new(0.96, 0, 0, 52),
		chatFunc,
		ThemeHandler:GetTheme()
	)
	styledButton.LayoutOrder = layoutOrder + 3

	local v

	if FFlagAvatarContextMenuItemsChatButtonRefactor then
		ArgCheck.assert(interface(props))
		v = props.localPlayerChatEnabled
	else
		local success, result = pcall(function()
			return Chat:CanUserChatAsync(localPlayer.UserId)
		end)
		v = success and (RunService:IsStudio() or result)
	end

	if v then
		styledButton.Parent = self.MenuItemFrame

		local v2
		if FFlagAvatarContextMenuItemsChatButtonRefactor then
			v2 = props.localPlayerCanChatWithSelectedPlayer
		else
			v2 = ContextMenuUtil:GetCanChatWith(self.SelectedPlayer)
		end

		if not v2 then
			flag = true
			styledButton.Selectable = false
			guiObject.TextTransparency = 0.75
			guiObject.Text = RobloxTranslator:FormatByKey("Corescripts.AvatarContextMenu.ChatDisabled")
		end
	else
		styledButton.Parent = nil
	end
end

function ContextMenuItems:RemoveLastButtonUnderline()
	local children = self.MenuItemFrame:GetChildren()
	local foundGuiObject
	local layoutOrder = -1
	for _, guiObject in pairs(children) do
		if guiObject:IsA("GuiObject") and layoutOrder < guiObject.LayoutOrder then
			layoutOrder = guiObject.LayoutOrder
			foundGuiObject = guiObject
		end
	end
	if foundGuiObject then
		local underline = foundGuiObject:FindFirstChild("Underline")
		if underline then
			underline:Destroy()
		end
	end
end

function ContextMenuItems:BuildContextMenuItems(selectedPlayer, p)
	if not selectedPlayer then
		return
	end

	local friendStatus = ContextMenuUtil:GetFriendStatus(selectedPlayer)
	local isPlayerBlockedByUserId = BlockingUtility:IsPlayerBlockedByUserId(selectedPlayer.UserId)
	self:ClearMenuItems()
	self:SetSelectedPlayer(selectedPlayer)
	if set[Enum.AvatarContextMenuOption.Friend] then
		self:CreateFriendButton(friendStatus, isPlayerBlockedByUserId)
	end
	if set[Enum.AvatarContextMenuOption.Chat] then
		self:CreateChatButton(p)
	end
	if set[Enum.AvatarContextMenuOption.Emote] then
		self:CreateEmoteButton()
	end

	if set[Enum.AvatarContextMenuOption.InspectMenu] then
		self:CreateInspectAndBuyButton()
	end
	self:CreateCustomMenuItems()

	self:RemoveLastButtonUnderline()
end

function ContextMenuItems:SetSelectedPlayer(selectedPlayer)
	self.SelectedPlayer = selectedPlayer
end

function ContextMenuItems:SetCloseMenuFunc(closeMenuFunc)
	self.CloseMenuFunc = closeMenuFunc
end

function ContextMenuItems.new(menuItemFrame, p)
	local self = setmetatable({}, ContextMenuItems)

	self.MenuItemFrame = menuItemFrame
	self.SelectedPlayer = nil
	self.TextChatService = p and p.TextChatService or TextChatService
	self:RegisterCoreMethods()

	ContextMenuItems:UpdateInspectMenuEnabled()

	return self
end

GuiService.InspectMenuEnabledChangedSignal:Connect(function(flag)
	if flag then
		ContextMenuItems:EnableDefaultMenuItem(Enum.AvatarContextMenuOption.InspectMenu)
	else
		ContextMenuItems:RemoveDefaultMenuItem(Enum.AvatarContextMenuOption.InspectMenu)
	end
end)

return ContextMenuItems