local parent = script.Parent
local parent2 = parent.Parent
local getFFlagTextChatEnableUniverseChatTabs = require(parent2.ExpChatShared).Flags.GetFFlagTextChatEnableUniverseChatTabs
local getFFlagExpChatProtectedChatInternalAPIs = require(parent2.SharedFlags).getFFlagExpChatProtectedChatInternalAPIs

local function startDebug()
	local CoreGui = game:GetService("CoreGui")
	local TextChatService = game:GetService("TextChatService")
	local expChatDebuggerIncomingMessageEvent = game:GetEngineFeature("ExpChatDebuggerIncomingMessageEvent")
	local defineFastFlag = game:DefineFastFlag("ExpChatDebugGlobalChat", false)

	local experienceChatDebug = Instance.new("ScreenGui")
	experienceChatDebug.Name = "ExperienceChatDebug"
	experienceChatDebug.ResetOnSpawn = false
	experienceChatDebug.DisplayOrder = -1
	experienceChatDebug.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local i = 7
	local list = {
		{ vertical = Enum.VerticalAlignment.Top, horizontal = Enum.HorizontalAlignment.Left },
		{ vertical = Enum.VerticalAlignment.Top, horizontal = Enum.HorizontalAlignment.Center },
		{ vertical = Enum.VerticalAlignment.Top, horizontal = Enum.HorizontalAlignment.Right },
		{ vertical = Enum.VerticalAlignment.Center, horizontal = Enum.HorizontalAlignment.Left },
		{ vertical = Enum.VerticalAlignment.Center, horizontal = Enum.HorizontalAlignment.Center },
		{ vertical = Enum.VerticalAlignment.Center, horizontal = Enum.HorizontalAlignment.Right },
		{ vertical = Enum.VerticalAlignment.Bottom, horizontal = Enum.HorizontalAlignment.Left },
		{ vertical = Enum.VerticalAlignment.Bottom, horizontal = Enum.HorizontalAlignment.Center },
		{ vertical = Enum.VerticalAlignment.Bottom, horizontal = Enum.HorizontalAlignment.Right },
	}

	local textLabels = {}

	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.Parent = experienceChatDebug

	local function updateContainerLayout() -- 2 equivalent calls inferred from this helper
		local item = list[i]
		uiListLayout.VerticalAlignment = item.vertical
		uiListLayout.HorizontalAlignment = item.horizontal
	end

	updateContainerLayout() -- inferred equivalent call

	local imageButton = Instance.new("ImageButton")
	imageButton.AutomaticSize = Enum.AutomaticSize.XY
	imageButton.Size = UDim2.new(0, 200, 0, 20)
	imageButton.BackgroundTransparency = 0.3
	imageButton.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
	imageButton.Parent = experienceChatDebug

	imageButton.Activated:Connect(function()
		i += 1
		if i > #list then
			i = 1
		end
		updateContainerLayout() -- inferred equivalent call
	end)

	local function clearEntries()
		for _, textLabel in textLabels do
			textLabel:Destroy()
		end
		textLabels = {}
	end
	imageButton.MouseButton2Click:Connect(clearEntries)
	imageButton.TouchLongPress:Connect(clearEntries)

	local uiListLayout2 = Instance.new("UIListLayout")
	uiListLayout2.VerticalAlignment = Enum.VerticalAlignment.Bottom
	uiListLayout2.Parent = imageButton

	local function addEntryToContainer(text, backgroundColor, backgroundTransparency)
		if #textLabels > 10 then
			local instance = table.remove(textLabels, 1)
			if instance then
				instance:Destroy()
			end
		end

		local textLabel = Instance.new("TextLabel")
		textLabel.AutomaticSize = Enum.AutomaticSize.X
		textLabel.BackgroundTransparency = backgroundTransparency
		textLabel.BackgroundColor3 = backgroundColor
		textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		textLabel.Text = text
		textLabel.RichText = true
		textLabel.TextTruncate = Enum.TextTruncate.AtEnd
		textLabel.TextYAlignment = Enum.TextYAlignment.Top
		textLabel.TextXAlignment = Enum.TextXAlignment.Left
		textLabel.TextSize = 16
		textLabel.FontFace = Font.fromEnum(Enum.Font.RobotoMono)
		textLabel.Size = UDim2.new(0, 0, 0, 18)
		textLabel.Parent = imageButton

		table.insert(textLabels, textLabel)
	end

	local result = utf8.char(128227)
	local result2 = utf8.char(128229)

	local function formatEntry(data, kind: string)
		local text
		if data.Status == Enum.TextChatMessageStatus.Sending then
			text = `{result} Sent`
		else
			text = `{result2} Rec.`
		end

		local name
		if kind == "Global" then
			name = "RBXGlobal"
		elseif data.TextChannel and kind == "Local" then
			name = data.TextChannel.Name
		else
			name = "Unknown"
		end

		local flag = data.Status ~= Enum.TextChatMessageStatus.Success
			and data.Status ~= Enum.TextChatMessageStatus.Sending

		local text2 = if flag then `({data.Status.Name})` else ""
		local color = if flag then Color3.fromRGB(255, 0, 0) else Color3.fromRGB(32, 32, 32)
		local backgroundTransparency = if flag then 0.5 else 1
		local text3 = data.TextChannel
			and data.TextChannel.DirectChatRequester
			and " <font color='#00E344'>(Direct)</font>"
			or ""

		local v
		if getFFlagExpChatProtectedChatInternalAPIs() then
			v = data.TextInternal
		else
			v = data.Text
		end
		addEntryToContainer(
			`{text} [{name}{text3}] {v} {text2}`,
			color,
			backgroundTransparency
		)
	end

	if expChatDebuggerIncomingMessageEvent then
		TextChatService.OnIncomingMessageEvent:Connect(function(data)
			formatEntry(data, "Local")
		end)
	else
		TextChatService.MessageReceived:Connect(function(data)
			formatEntry(data, "Local")
		end)
		TextChatService.SendingMessage:Connect(function(data)
			formatEntry(data, "Local")
		end)
	end

	if getFFlagTextChatEnableUniverseChatTabs() and defineFastFlag then
		TextChatService.UniverseChatMessageReceived:Connect(function(data)
			formatEntry(data, "Global")
		end)
	end

	experienceChatDebug.Parent = CoreGui
end

return startDebug