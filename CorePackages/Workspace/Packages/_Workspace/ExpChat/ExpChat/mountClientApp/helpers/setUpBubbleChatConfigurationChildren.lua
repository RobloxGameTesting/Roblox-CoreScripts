local TextChatService = game:GetService("TextChatService")
local ExpChat = script:FindFirstAncestor("ExpChat")

local Actions = ExpChat.Actions
local BubbleChatSettingsChanged = require(Actions.BubbleChatSettingsChanged)
local BubbleChatChildSettingChanged = require(Actions.BubbleChatChildSettingChanged)
local BubbleChatChildRemoved = require(Actions.BubbleChatChildRemoved)

local Config = require(ExpChat.Config)

local Flags = ExpChat.Flags
local getSetUpBubbleChatConfigurationChildProperties = require(Flags.getSetUpBubbleChatConfigurationChildProperties)

local DefaultBubbleChatChildrenCustomizationProperties = Config.DefaultBubbleChatChildrenCustomizationProperties
local list = { "ImageLabel", "UIGradient", "UICorner", "UIPadding" }

local function getSettingsFromInstance(instance)
	local defaultBubbleChatChildrenCustomizationProperty = DefaultBubbleChatChildrenCustomizationProperties[instance.ClassName]
	local settings = {}

	for k, _ in pairs(defaultBubbleChatChildrenCustomizationProperty) do
		if instance[k] ~= nil then
			settings[k] = instance[k]
		end
	end

	return settings
end

local function connectPropertyChangedSignalsToInstance(object, instance)
	local defaultBubbleChatChildrenCustomizationProperty = DefaultBubbleChatChildrenCustomizationProperties[instance.ClassName]
	local connections = {}

	for propertyName, _ in pairs(defaultBubbleChatChildrenCustomizationProperty) do
		if instance[propertyName] ~= nil then
			local connection = instance:GetPropertyChangedSignal(propertyName):Connect(function()
				object:dispatch(BubbleChatChildSettingChanged(instance.ClassName, propertyName, instance[propertyName]))
			end)
			table.insert(connections, connection)
		end
	end

	return connections
end

local function disconnectPropertyChangedSignalsToInstance(connections) -- 1 equivalent call inferred from this helper
	if connections then
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
	end
end

local function isValidBubbleChatChild(child): boolean -- 2 equivalent calls inferred from this helper
	for _, className in ipairs(list) do
		if className == child.ClassName then
			return true
		end
	end

	return false
end

return function(object)
	local bubbleChatConfiguration = TextChatService:FindFirstChildOfClass("BubbleChatConfiguration")
	if bubbleChatConfiguration == nil or getSetUpBubbleChatConfigurationChildProperties() == false then
		return DefaultBubbleChatChildrenCustomizationProperties
	end

	local settingsByClassName = {}
	local connectionsByClassName = {}

	assert(bubbleChatConfiguration ~= nil, "BubbleChatConfiguration cannot be nil.")
	local imageLabel = bubbleChatConfiguration:FindFirstChildOfClass("ImageLabel")
	local uiGradient = bubbleChatConfiguration:FindFirstChildOfClass("UIGradient")
	local uiCorner = bubbleChatConfiguration:FindFirstChildOfClass("UICorner")
	local uiPadding = bubbleChatConfiguration:FindFirstChildOfClass("UIPadding")

	for _, instance in ipairs({
		imageLabel,
		uiGradient,
		uiCorner,
		uiPadding,
	}) do
		if instance then
			local settings = getSettingsFromInstance(instance)
			settingsByClassName[instance.ClassName] = settings

			local connections = connectPropertyChangedSignalsToInstance(object, instance)
			connectionsByClassName[instance.ClassName] = connections
		end
	end

	bubbleChatConfiguration.ChildRemoved:Connect(function(child)
		if isValidBubbleChatChild(child) then -- inferred equivalent call
			disconnectPropertyChangedSignalsToInstance(connectionsByClassName[child.ClassName]) -- inferred equivalent call
			connectionsByClassName[child.ClassName] = nil
			object:dispatch(BubbleChatChildRemoved(child.ClassName))

			local firstChildOfClass = bubbleChatConfiguration:FindFirstChildOfClass(child.ClassName)
			if firstChildOfClass then
				local settings = getSettingsFromInstance(firstChildOfClass)
				object:dispatch(BubbleChatSettingsChanged(child.ClassName, settings))

				local connections = connectPropertyChangedSignalsToInstance(object, firstChildOfClass)
				connectionsByClassName[firstChildOfClass.ClassName] = connections
			end
		end
	end)

	bubbleChatConfiguration.ChildAdded:Connect(function(child)
		if isValidBubbleChatChild(child) and object:getState().BubbleChatSettings[child.ClassName] == nil then -- inferred equivalent call
			local settings = getSettingsFromInstance(child)
			object:dispatch(BubbleChatSettingsChanged(child.ClassName, settings))

			local connections = connectPropertyChangedSignalsToInstance(object, child)
			connectionsByClassName[child.ClassName] = connections
		end
	end)

	return settingsByClassName
end