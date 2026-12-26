local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Chat = game:GetService("Chat")
local TextService = game:GetService("TextService")

local localPlayer = Players.LocalPlayer
while localPlayer == nil do
	Players.ChildAdded:wait()
	localPlayer = Players.LocalPlayer
end

local playerGui = localPlayer:WaitForChild("PlayerGui")

local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserShouldLocalizeGameChatBubble")
end)
local v = success and result

local success2, result2 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserFixBubbleChatText")
end)
local v2 = success2 and result2

local success3, result3 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserRoactBubbleChatBeta")
end)
local v3 = success3 and result3

local success4, result4 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserPreventOldBubbleChatOverlap")
end)
local v4 = success4 and result4

local function getMessageLength(p) -- 4 equivalent calls inferred from this helper
	return utf8.len(utf8.nfcnormalize(p))
end

local SourceSans = Enum.Font.SourceSans
local Size24 = Enum.FontSize.Size24
local v5 = 128 - getMessageLength("...") - 1 -- inferred equivalent call

local config = {
	WHITE = "dub",
	BLUE = "blu",
	GREEN = "gre",
	RED = "red",
}

local bubbleChat = Instance.new("ScreenGui")
bubbleChat.Name = "BubbleChat"
bubbleChat.ResetOnSpawn = false
bubbleChat.Parent = playerGui

local function lerpLength(message, p, p2) -- 2 equivalent calls inferred from this helper
	return p + (p2 - p) * math.min(getMessageLength(message) / 75, 1) -- inferred equivalent call
end

local function createFifo()
	local fifo = {}
	fifo.data = {}

	local bindableEvent = Instance.new("BindableEvent")
	fifo.Emptied = bindableEvent.Event

	function fifo:Size()
		return #fifo.data
	end

	function fifo:Empty(): boolean
		return fifo:Size() <= 0
	end

	function fifo:PopFront()
		table.remove(fifo.data, 1)
		if fifo:Empty() then bindableEvent:Fire() end
	end

	function fifo:Front()
		return fifo.data[1]
	end

	function fifo:Get(key)
		return fifo.data[key]
	end

	function fifo:PushBack(chatLine)
		table.insert(fifo.data, chatLine)
	end

	function fifo:GetData()
		return fifo.data
	end

	return fifo
end

local function createCharacterChats() -- 1 equivalent call inferred from this helper
	local characterChats = {}

	characterChats.Fifo = createFifo()
	characterChats.BillboardGui = nil

	return characterChats
end

local function createMap()
	local map = {}
	map.data = {}
	local count = 0

	function map:Size()
		return count
	end

	function map:Erase(key)
		if map.data[key] then count -= 1 end
		map.data[key] = nil
	end

	function map:Set(key, value)
		map.data[key] = value
		if value then count += 1 end
	end

	function map:Get(key)
		if not key then return end
		if not map.data[key] then
			map.data[key] = createCharacterChats() -- inferred equivalent call
			local emptiedConnection
			emptiedConnection = map.data[key].Fifo.Emptied:connect(function()
				emptiedConnection:disconnect()
				map:Erase(key)
			end)
		end
		return map.data[key]
	end

	function map:GetData()
		return map.data
	end

	return map
end

local function createChatLine(message, bubbleColor, isLocalPlayer)
	local chatLine = {}

	function chatLine:ComputeBubbleLifetime(message, isLocalPlayer)
		if isLocalPlayer then
			return lerpLength(message, 8, 15) -- inferred equivalent call
		end
		return lerpLength(message, 12, 20) -- inferred equivalent call
	end

	chatLine.Origin = nil
	chatLine.RenderBubble = nil
	chatLine.Message = message
	chatLine.BubbleDieDelay = chatLine:ComputeBubbleLifetime(message, isLocalPlayer)
	chatLine.BubbleColor = bubbleColor
	chatLine.IsLocalPlayer = isLocalPlayer

	return chatLine
end

local function createPlayerChatLine(player, message, isLocalPlayer)
	local chatLine = createChatLine(message, "dub", isLocalPlayer)

	if player then
		chatLine.User = player.Name
		chatLine.Origin = player.Character
	end

	return chatLine
end

local function createGameChatLine(origin, message, isLocalPlayer, bubbleColor) -- 1 equivalent call inferred from this helper
	local chatLine = createChatLine(message, bubbleColor, isLocalPlayer)
	chatLine.Origin = origin

	return chatLine
end

function createChatBubbleMain(p, sliceCenter)
	local chatBubble = Instance.new("ImageLabel")
	chatBubble.Name = "ChatBubble"
	chatBubble.ScaleType = Enum.ScaleType.Slice
	chatBubble.SliceCenter = sliceCenter
	chatBubble.Image = "rbxasset://textures/" .. tostring(p) .. ".png"
	chatBubble.BackgroundTransparency = 1
	chatBubble.BorderSizePixel = 0
	chatBubble.Size = UDim2.new(1, 0, 1, 0)
	chatBubble.Position = UDim2.new(0, 0, 0, 0)

	return chatBubble
end

function createChatBubbleTail(position, size)
	local chatBubbleTail = Instance.new("ImageLabel")
	chatBubbleTail.Name = "ChatBubbleTail"
	chatBubbleTail.Image = "rbxasset://textures/ui/dialog_tail.png"
	chatBubbleTail.BackgroundTransparency = 1
	chatBubbleTail.BorderSizePixel = 0
	chatBubbleTail.Position = position
	chatBubbleTail.Size = size

	return chatBubbleTail
end

function createChatBubbleWithTail(p, position, size, sliceCenter)
	local chatBubbleMain = createChatBubbleMain(p, sliceCenter)

	local chatBubbleTail = createChatBubbleTail(position, size)
	chatBubbleTail.Parent = chatBubbleMain

	return chatBubbleMain
end

function createScaledChatBubbleWithTail(value, p: number, position, sliceCenter)
	local chatBubbleMain = createChatBubbleMain(value, sliceCenter)

	local chatBubbleTailFrame = Instance.new("Frame")
	chatBubbleTailFrame.Name = "ChatBubbleTailFrame"
	chatBubbleTailFrame.BackgroundTransparency = 1
	chatBubbleTailFrame.SizeConstraint = Enum.SizeConstraint.RelativeXX
	chatBubbleTailFrame.Position = UDim2.new(0.5, 0, 1, 0)
	chatBubbleTailFrame.Size = UDim2.new(p, 0, p, 0)
	chatBubbleTailFrame.Parent = chatBubbleMain

	local chatBubbleTail = createChatBubbleTail(position, UDim2.new(1, 0, 0.5, 0))
	chatBubbleTail.Parent = chatBubbleTailFrame

	return chatBubbleMain
end

function createChatImposter(p, p2, yScale)
	local dialogPlaceholder = Instance.new("ImageLabel")
	dialogPlaceholder.Name = "DialogPlaceholder"
	dialogPlaceholder.Image = "rbxasset://textures/" .. tostring(p) .. ".png"
	dialogPlaceholder.BackgroundTransparency = 1
	dialogPlaceholder.BorderSizePixel = 0
	dialogPlaceholder.Position = UDim2.new(0, 0, -1.25, 0)
	dialogPlaceholder.Size = UDim2.new(1, 0, 1, 0)

	local dotDotDot = Instance.new("ImageLabel")
	dotDotDot.Name = "DotDotDot"
	dotDotDot.Image = "rbxasset://textures/" .. tostring(p2) .. ".png"
	dotDotDot.BackgroundTransparency = 1
	dotDotDot.BorderSizePixel = 0
	dotDotDot.Position = UDim2.new(0.001, 0, yScale, 0)
	dotDotDot.Size = UDim2.new(1, 0, 0.7, 0)
	dotDotDot.Parent = dialogPlaceholder

	return dialogPlaceholder
end

local class = {}
class.ChatBubble = {}
class.ChatBubbleWithTail = {}
class.ScalingChatBubbleWithTail = {}
class.CharacterSortedMsg = createMap()

local function initChatBubbleType(key, p, _, flag, sliceCenter)
	class.ChatBubble[key] = createChatBubbleMain(p, sliceCenter)
	class.ChatBubbleWithTail[key] = createChatBubbleWithTail(
		p,
		UDim2.new(0.5, -14, 1, if flag then -1 else 0),
		UDim2.new(0, 30, 0, 14),
		sliceCenter
	)
	class.ScalingChatBubbleWithTail[key] = createScaledChatBubbleWithTail(
		p,
		0.5,
		UDim2.new(-0.5, 0, 0, if flag then -1 else 0),
		sliceCenter
	)
end

initChatBubbleType("dub", "ui/dialog_white", "ui/chatBubble_white_notify_bkg", false, Rect.new(5, 5, 15, 15))
initChatBubbleType("blu", "ui/dialog_blue", "ui/chatBubble_blue_notify_bkg", true, Rect.new(7, 7, 33, 33))
initChatBubbleType("red", "ui/dialog_red", "ui/chatBubble_red_notify_bkg", true, Rect.new(7, 7, 33, 33))
initChatBubbleType("gre", "ui/dialog_green", "ui/chatBubble_green_notify_bkg", true, Rect.new(7, 7, 33, 33))

function class:SanitizeChatLine(text)
	if getMessageLength(text) > v5 then -- inferred equivalent call
		local v = utf8.offset(text, v5 + getMessageLength("...") + 1) - 1 -- inferred equivalent call
		return string.sub(text, 1, v)
	end
	return text
end

local function createBillboardInstance(adornee)
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Adornee = adornee
	billboardGui.Size = UDim2.new(0, 400, 0, 250)
	billboardGui.StudsOffset = Vector3.new(0, 1.5, 2)
	billboardGui.Parent = bubbleChat

	local billboardFrame = Instance.new("Frame")
	billboardFrame.Name = "BillboardFrame"
	billboardFrame.Size = UDim2.new(1, 0, 1, 0)
	billboardFrame.Position = UDim2.new(0, 0, -0.5, 0)
	billboardFrame.BackgroundTransparency = 1
	billboardFrame.Parent = billboardGui

	local childRemovedConnection
	childRemovedConnection = billboardFrame.ChildRemoved:connect(function()
		if #billboardFrame:GetChildren() <= 1 then
			childRemovedConnection:disconnect()
			billboardGui:Destroy()
		end
	end)

	class:CreateSmallTalkBubble("dub").Parent = billboardFrame

	return billboardGui
end

function class:CreateBillboardGuiHelper(instance, flag)
	if instance and not class.CharacterSortedMsg:Get(instance).BillboardGui then
		if not flag and instance:IsA("BasePart") then
			local billboardInstance = createBillboardInstance(instance)
			class.CharacterSortedMsg:Get(instance).BillboardGui = billboardInstance
			return
		end

		if instance:IsA("Model") then
			local head = instance:FindFirstChild("Head")
			if head and head:IsA("BasePart") then
				local billboardInstance = createBillboardInstance(head)
				class.CharacterSortedMsg:Get(instance).BillboardGui = billboardInstance
			end
		end
	end
end

local function distanceToBubbleOrigin(model) -- 1 equivalent call inferred from this helper
	if not model then return 100_000 end

	return (model.Position - game.Workspace.CurrentCamera.CoordinateFrame.Position).magnitude
end

local function isPartOfLocalPlayer(adornee) -- 2 equivalent calls inferred from this helper
	if adornee and Players.LocalPlayer.Character then
		return adornee:IsDescendantOf(Players.LocalPlayer.Character)
	end
end

function class:SetBillboardLODNear(billboardGui)
	local partOfLocalPlayer = isPartOfLocalPlayer(billboardGui.Adornee) -- inferred equivalent call
	billboardGui.Size = UDim2.new(0, 400, 0, 250)
	billboardGui.StudsOffset = Vector3.new(
		0,
		if partOfLocalPlayer then 1.5 else 2.5,
		if partOfLocalPlayer then 2 else 0.1
	)
	billboardGui.Enabled = true
	local children = billboardGui.BillboardFrame:GetChildren()
	for i = 1, #children do
		children[i].Visible = true
	end
	billboardGui.BillboardFrame.SmallTalkBubble.Visible = false
end

function class:SetBillboardLODDistant(billboardGui)
	local partOfLocalPlayer = isPartOfLocalPlayer(billboardGui.Adornee) -- inferred equivalent call
	billboardGui.Size = UDim2.new(4, 0, 3, 0)
	billboardGui.StudsOffset = Vector3.new(0, 3, if partOfLocalPlayer then 2 else 0.1)
	billboardGui.Enabled = true
	local children = billboardGui.BillboardFrame:GetChildren()
	for i = 1, #children do
		children[i].Visible = false
	end
	billboardGui.BillboardFrame.SmallTalkBubble.Visible = true
end

function class:SetBillboardLODVeryFar(billboardGui)
	billboardGui.Enabled = false
end

function class:SetBillboardGuiLOD(billboardGui, model)
	if not model then return end

	if model:IsA("Model") then
		local head = model:FindFirstChild("Head")
		if head then
			model = head
		else
			model = model.PrimaryPart
		end
	end

	local result = distanceToBubbleOrigin(model) -- inferred equivalent call
	if result < 65 then
		class:SetBillboardLODNear(billboardGui)
	elseif result >= 65 and result < 100 then
		class:SetBillboardLODDistant(billboardGui)
	else
		class:SetBillboardLODVeryFar(billboardGui)
	end
end

function class:CameraCFrameChanged()
	for k, v in pairs(class.CharacterSortedMsg:GetData()) do
		local billboardGui = v.BillboardGui
		if billboardGui then class:SetBillboardGuiLOD(billboardGui, k) end
	end
end

function class:CreateBubbleText(text, autoLocalize)
	local bubbleText = Instance.new("TextLabel")
	bubbleText.Name = "BubbleText"
	bubbleText.BackgroundTransparency = 1

	if v2 then
		bubbleText.Size = UDim2.fromScale(1, 1)
	else
		bubbleText.Position = UDim2.new(0, 15, 0, 0)
		bubbleText.Size = UDim2.new(1, -30, 1, 0)
	end

	bubbleText.Font = SourceSans
	bubbleText.ClipsDescendants = true
	bubbleText.TextWrapped = true
	bubbleText.FontSize = Size24
	bubbleText.Text = text
	bubbleText.Visible = false
	bubbleText.AutoLocalize = autoLocalize

	if v2 then
		local uiPadding = Instance.new("UIPadding")
		uiPadding.PaddingTop = UDim.new(0, 12)
		uiPadding.PaddingRight = UDim.new(0, 12)
		uiPadding.PaddingBottom = UDim.new(0, 12)
		uiPadding.PaddingLeft = UDim.new(0, 12)
		uiPadding.Parent = bubbleText
	end

	return bubbleText
end

function class:CreateSmallTalkBubble(key)
	local smallTalkBubble = class.ScalingChatBubbleWithTail[key]:Clone()
	smallTalkBubble.Name = "SmallTalkBubble"
	smallTalkBubble.AnchorPoint = Vector2.new(0, 0.5)
	smallTalkBubble.Position = UDim2.new(0, 0, 0.5, 0)
	smallTalkBubble.Visible = false
	local bubbleText = class:CreateBubbleText("...")
	bubbleText.TextScaled = true
	bubbleText.TextWrapped = false
	bubbleText.Visible = true
	bubbleText.Parent = smallTalkBubble

	return smallTalkBubble
end

function class:UpdateChatLinesForOrigin(origin, p)
	local fifo = class.CharacterSortedMsg:Get(origin).Fifo
	local size = fifo:Size()
	local data = fifo:GetData()
	if #data <= 1 then return end

	for i = #data - 1, 1, -1 do
		local entry = data[i]
		local renderBubble = entry.RenderBubble
		if not renderBubble then return end
		local v = size - i + 1

		if v > 1 then
			local chatBubbleTail = renderBubble:FindFirstChild("ChatBubbleTail")
			if chatBubbleTail then chatBubbleTail:Destroy() end
			local bubbleText = renderBubble:FindFirstChild("BubbleText")
			if bubbleText then bubbleText.TextTransparency = 0.5 end
		end

		local udim = UDim2.new(
			renderBubble.Position.X.Scale,
			renderBubble.Position.X.Offset,
			1,
			p - renderBubble.Size.Y.Offset - 14
		)
		renderBubble:TweenPosition(udim, Enum.EasingDirection.Out, Enum.EasingStyle.Bounce, 0.1, true)
		p = p - renderBubble.Size.Y.Offset - 14
	end
end

function class:DestroyBubble(fifo, renderBubble)
	if not fifo then return end
	if fifo:Empty() then return end

	local renderBubble2 = fifo:Front().RenderBubble
	if not renderBubble2 then
		fifo:PopFront()
		return
	end

	spawn(function()
		while fifo:Front().RenderBubble ~= renderBubble do
			wait()
		end

		renderBubble2 = fifo:Front().RenderBubble

		local bubbleText = renderBubble2:FindFirstChild("BubbleText")
		local chatBubbleTail = renderBubble2:FindFirstChild("ChatBubbleTail")

		while renderBubble2 and renderBubble2.ImageTransparency < 1 do
			local dt = wait()
			if renderBubble2 then
				local v = dt * 1.5
				renderBubble2.ImageTransparency += v
				if bubbleText then bubbleText.TextTransparency += v end
				if chatBubbleTail then chatBubbleTail.ImageTransparency += v end
			end
		end

		if renderBubble2 then
			renderBubble2:Destroy()
			fifo:PopFront()
		end
	end)
end

function class:CreateChatLineRender(character, chatLine, p, fifo, autoLocalize)
	if not character then return end

	if not class.CharacterSortedMsg:Get(character).BillboardGui then
		class:CreateBillboardGuiHelper(character, p)
	end

	local billboardGui = class.CharacterSortedMsg:Get(character).BillboardGui
	if billboardGui then
		local clone = class.ChatBubbleWithTail[chatLine.BubbleColor]:Clone()
		clone.Visible = false
		local bubbleText = class:CreateBubbleText(chatLine.Message, autoLocalize)

		bubbleText.Parent = clone
		clone.Parent = billboardGui.BillboardFrame

		chatLine.RenderBubble = clone

		local textSize = TextService:GetTextSize(
			bubbleText.Text,
			24,
			SourceSans,
			Vector2.new(400, 250)
		)
		local v = textSize.Y / 24

		if v2 then
			local xOffset = math.ceil(textSize.X + 24)
			local yOffset = v * 34

			clone.Size = UDim2.fromOffset(0, 0)
			clone.Position = UDim2.fromScale(0.5, 1)

			clone:TweenSizeAndPosition(
				UDim2.fromOffset(xOffset, yOffset),
				UDim2.new(0.5, -xOffset / 2, 1, -yOffset),
				Enum.EasingDirection.Out,
				Enum.EasingStyle.Elastic,
				0.1,
				true,
				function()
					bubbleText.Visible = true
				end
			)

			class:SetBillboardGuiLOD(billboardGui, chatLine.Origin)
			class:UpdateChatLinesForOrigin(chatLine.Origin, -yOffset)
		else
			local xScale = math.max((textSize.X + 30) / 400, 0.1)

			clone.Size = UDim2.new(0, 0, 0, 0)
			clone.Position = UDim2.new(0.5, 0, 1, 0)

			local yOffset = v * 34

			clone:TweenSizeAndPosition(
				UDim2.new(xScale, 0, 0, yOffset),
				UDim2.new((1 - xScale) / 2, 0, 1, -yOffset),
				Enum.EasingDirection.Out,
				Enum.EasingStyle.Elastic,
				0.1,
				true,
				function() bubbleText.Visible = true end
			)

			class:SetBillboardGuiLOD(billboardGui, chatLine.Origin)
			class:UpdateChatLinesForOrigin(chatLine.Origin, -yOffset)
		end

		delay(chatLine.BubbleDieDelay, function()
			class:DestroyBubble(fifo, clone)
		end)
	end
end

function class:OnPlayerChatMessage(player, message, _)
	if not class:BubbleChatEnabled() then return end

	local localPlayer = Players.LocalPlayer
	local flag = localPlayer ~= nil and player ~= localPlayer

	local message2 = class:SanitizeChatLine(message)
	local chatLine = createChatLine(message2, config.WHITE, not flag)

	if player then
		chatLine.User = player.Name
		chatLine.Origin = player.Character
	end

	if player and chatLine.Origin then
		local fifo = class.CharacterSortedMsg:Get(chatLine.Origin).Fifo
		fifo:PushBack(chatLine)

		class:CreateChatLineRender(player.Character, chatLine, true, fifo, false)
	end
end

function class:OnGameChatMessage(message, recipient, chatColor)
	if v3 or v4 and Chat.BubbleChatEnabled then
		return
	end

	local localPlayer = Players.LocalPlayer
	local flag = localPlayer ~= nil and localPlayer.Character ~= message

	local text = "dub"

	if chatColor == Enum.ChatColor.Blue then
		text = "blu"
	elseif chatColor == Enum.ChatColor.Green then
		text = "gre"
	elseif chatColor == Enum.ChatColor.Red then
		text = "red"
	end

	local message2 = class:SanitizeChatLine(recipient)
	local gameChatLine = createGameChatLine(message, message2, not flag, text) -- inferred equivalent call

	class.CharacterSortedMsg:Get(gameChatLine.Origin).Fifo:PushBack(gameChatLine)
	if v then
		class:CreateChatLineRender(
			message,
			gameChatLine,
			false,
			class.CharacterSortedMsg:Get(gameChatLine.Origin).Fifo,
			true
		)
	else
		class:CreateChatLineRender(
			message,
			gameChatLine,
			false,
			class.CharacterSortedMsg:Get(gameChatLine.Origin).Fifo,
			false
		)
	end
end

function class:BubbleChatEnabled()
	if v3 or v4 and Chat.BubbleChatEnabled then
		return false
	end
	local clientChatModules = Chat:FindFirstChild("ClientChatModules")
	if clientChatModules then
		local chatSettings = clientChatModules:FindFirstChild("ChatSettings")
		if chatSettings then
			chatSettings = require(chatSettings)
			if chatSettings.BubbleChatEnabled ~= nil then
				return chatSettings.BubbleChatEnabled
			end
		end
	end
	return Players.BubbleChat
end

function class:ShowOwnFilteredMessage()
	local clientChatModules = Chat:FindFirstChild("ClientChatModules")
	if clientChatModules then
		local chatSettings = clientChatModules:FindFirstChild("ChatSettings")
		if chatSettings then
			chatSettings = require(chatSettings)
			return chatSettings.ShowUserOwnFilteredMessage
		end
	end
	return false
end

function findPlayer(fromSpeaker)
	for _, player in pairs(Players:GetPlayers()) do
		if player.Name == fromSpeaker then
			return player
		end
	end
end

Chat.Chatted:connect(function(message, recipient, chatColor)
	class:OnGameChatMessage(message, recipient, chatColor)
end)

local cFrameChangedConnection
if game.Workspace.CurrentCamera then
	cFrameChangedConnection = game.Workspace.CurrentCamera
		:GetPropertyChangedSignal("CFrame")
		:Connect(function(_) class:CameraCFrameChanged() end)
end

game.Workspace.Changed:Connect(function(kind)
	if kind == "CurrentCamera" then
		if cFrameChangedConnection then cFrameChangedConnection:disconnect() end
		if game.Workspace.CurrentCamera then
			cFrameChangedConnection = game.Workspace.CurrentCamera
				:GetPropertyChangedSignal("CFrame")
				:Connect(function(_) class:CameraCFrameChanged() end)
		end
	end
end)

local bubbleChatMessageTypes

function getAllowedMessageTypes()
	if bubbleChatMessageTypes then
		return bubbleChatMessageTypes
	end
	local clientChatModules = Chat:FindFirstChild("ClientChatModules")
	if clientChatModules then
		local chatSettings = clientChatModules:FindFirstChild("ChatSettings")
		if chatSettings then
			chatSettings = require(chatSettings)
			if chatSettings.BubbleChatMessageTypes then
				bubbleChatMessageTypes = chatSettings.BubbleChatMessageTypes
				return bubbleChatMessageTypes
			end
		end
		local chatConstants = clientChatModules:FindFirstChild("ChatConstants")
		if chatConstants then
			chatConstants = require(chatConstants)
			bubbleChatMessageTypes = { chatConstants.MessageTypeDefault, chatConstants.MessageTypeWhisper }
		end
		return bubbleChatMessageTypes
	end
	return { "Message", "Whisper" }
end

function checkAllowedMessageType(p): boolean
	local allowedMessageTypes = getAllowedMessageTypes()
	for i = 1, #allowedMessageTypes do
		if allowedMessageTypes[i] == p.MessageType then
			return true
		end
	end
	return false
end

local DefaultChatSystemChatEvents = ReplicatedStorage:WaitForChild("DefaultChatSystemChatEvents")
local OnMessageDoneFiltering = DefaultChatSystemChatEvents:WaitForChild("OnMessageDoneFiltering")
local OnNewMessage = DefaultChatSystemChatEvents:WaitForChild("OnNewMessage")

OnNewMessage.OnClientEvent:connect(function(data, _)
	if not checkAllowedMessageType(data) then
		return
	end

	local player = findPlayer(data.FromSpeaker)
	if not player then
		return
	end

	if
		(not data.IsFiltered or data.FromSpeaker == localPlayer.Name)
		and (data.FromSpeaker ~= localPlayer.Name or class:ShowOwnFilteredMessage())
	then
		return
	end

	class:OnPlayerChatMessage(player, data.Message, nil)
end)

OnMessageDoneFiltering.OnClientEvent:connect(function(p, _)
	if not checkAllowedMessageType(p) then
		return
	end

	local player = findPlayer(p.FromSpeaker)
	if not player then
		return
	end

	if p.FromSpeaker == localPlayer.Name and not class:ShowOwnFilteredMessage() then
		return
	end

	class:OnPlayerChatMessage(player, p.Message, nil)
end)