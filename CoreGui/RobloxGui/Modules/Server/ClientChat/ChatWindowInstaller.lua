local Chat = game:GetService("Chat")

local Players = game:GetService("Players")
local StarterPlayerScripts = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")

local RobloxGui = game:GetService("CoreGui"):WaitForChild("RobloxGui")
local ServerUtil = require(RobloxGui.Modules.Server.ServerUtil)

local SendChatAnalytics = require(RobloxGui.Modules.Server.SendChatAnalytics)

local defineFastFlag = game:DefineFastFlag("ChatWindowInstallerCheckClassName", false)

local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserIsChatTranslationEnabled2")
end)
local v = success and result

local function LoadLocalScript(instance, name, parent) -- 4 equivalent calls inferred from this helper
	local child = instance:WaitForChild(name)
	if defineFastFlag and child.ClassName ~= "ModuleScript" then
		return child:Clone()
	end

	local localScript = Instance.new("LocalScript")
	localScript.Name = name
	localScript.Source = ServerUtil.getSourceForServerScript(child)
	localScript.Parent = parent
	return localScript
end

local function LoadModule(instance, name, parent) -- 17 equivalent calls inferred from this helper
	local child = instance:WaitForChild(name)
	if defineFastFlag and child.ClassName ~= "ModuleScript" then
		return child:Clone()
	end

	local moduleScript = Instance.new("ModuleScript")
	moduleScript.Name = name
	moduleScript.Source = ServerUtil.getSourceForServerScript(child)
	moduleScript.Parent = parent
	return moduleScript
end

local function GetBoolValue(modules, childName, p) -- 2 equivalent calls inferred from this helper
	local boolValue = modules:FindFirstChild(childName)
	if boolValue and boolValue:IsA("BoolValue") then
		return boolValue.Value
	end

	return p
end

local function Install()
	local byName = ({})

	local archivable = true
	local Script = Chat:FindFirstChild("ChatScript")
	if Script then
		byName.ChatScript = "True"
	else
		archivable = false
		Script = LoadLocalScript(script.Parent, "ChatScript", Chat) -- inferred equivalent call
		local module = LoadModule(script.Parent, "ChatMain", Script) -- inferred equivalent call

		LoadModule(script.Parent, "ChannelsBar", module) -- inferred equivalent call
		LoadModule(script.Parent, "ChatBar", module) -- inferred equivalent call
		LoadModule(script.Parent, "ChatChannel", module) -- inferred equivalent call
		LoadModule(script.Parent, "MessageLogDisplay", module) -- inferred equivalent call
		LoadModule(script.Parent, "ChatWindow", module) -- inferred equivalent call
		LoadModule(script.Parent, "MessageLabelCreator", module) -- inferred equivalent call
		LoadModule(script.Parent, "CommandProcessor", module) -- inferred equivalent call
		LoadModule(script.Parent, "ChannelsTab", module) -- inferred equivalent call
		LoadModule(script.Parent.Parent.Parent.Common, "ObjectPool", module) -- inferred equivalent call
		LoadModule(script.Parent, "MessageSender", module) -- inferred equivalent call
		LoadModule(script.Parent, "CurveUtil", module) -- inferred equivalent call

		if v then
			local chatTranslationEnabled = Instance.new("BoolValue")
			chatTranslationEnabled.Name = "ChatTranslationEnabled"
			chatTranslationEnabled.Value = false
			chatTranslationEnabled.Parent = module
		end
	end

	local archivable2 = true
	local instance = Chat:FindFirstChild("BubbleChat")
	if instance then
		byName.BubbleChat = "True"
	else
		archivable2 = false
		instance = LoadLocalScript(script.Parent.BubbleChat, "BubbleChat", Chat) -- inferred equivalent call
	end

	local clientChatModules = Chat:FindFirstChild("ClientChatModules")
	if clientChatModules then
		byName.ClientChatModules = "True"
	else
		clientChatModules = Instance.new("Folder")
		clientChatModules.Name = "ClientChatModules"
		clientChatModules.Archivable = false

		clientChatModules.Parent = Chat
	end

	local chatSettings = clientChatModules:FindFirstChild("ChatSettings")
	if chatSettings then
		byName.ChatSettings = "True"
	else
		LoadModule(script.Parent.DefaultClientChatModules, "ChatSettings", clientChatModules) -- inferred equivalent call
	end

	local chatConstants = clientChatModules:FindFirstChild("ChatConstants")
	if chatConstants then
		byName.ChatConstants = "True"
	else
		LoadModule(script.Parent.DefaultClientChatModules, "ChatConstants", clientChatModules) -- inferred equivalent call
	end

	local chatLocalization = clientChatModules:FindFirstChild("ChatLocalization")
	if chatLocalization then
		byName.ChatLocalization = "True"
	else
		LoadModule(script.Parent.DefaultClientChatModules, "ChatLocalization", clientChatModules) -- inferred equivalent call
	end

	local messageCreatorModules = clientChatModules:FindFirstChild("MessageCreatorModules")
	if not messageCreatorModules then
		messageCreatorModules = Instance.new("Folder")
		messageCreatorModules.Name = "MessageCreatorModules"
		messageCreatorModules.Archivable = false

		local insertDefaultModules = Instance.new("BoolValue")
		insertDefaultModules.Name = "InsertDefaultModules"
		insertDefaultModules.Value = true
		insertDefaultModules.Parent = messageCreatorModules

		messageCreatorModules.Parent = clientChatModules
	end

	if GetBoolValue(messageCreatorModules, "InsertDefaultModules", false) then -- inferred equivalent call
		local children = script.Parent.DefaultClientChatModules.MessageCreatorModules:GetChildren()
		for i = 1, #children do
			if messageCreatorModules:FindFirstChild(children[i].Name) then
				byName[children[i].Name] = "True"
			else
				LoadModule( -- inferred equivalent call
					script.Parent.DefaultClientChatModules.MessageCreatorModules,
					children[i].Name,
					messageCreatorModules
				)
			end
		end
	end

	local commandModules = clientChatModules:FindFirstChild("CommandModules")
	if not commandModules then
		commandModules = Instance.new("Folder")
		commandModules.Name = "CommandModules"
		commandModules.Archivable = false

		local insertDefaultModules = Instance.new("BoolValue")
		insertDefaultModules.Name = "InsertDefaultModules"
		insertDefaultModules.Value = true
		insertDefaultModules.Parent = commandModules

		commandModules.Parent = clientChatModules
	end

	if GetBoolValue(commandModules, "InsertDefaultModules", false) then -- inferred equivalent call
		local children = script.Parent.DefaultClientChatModules.CommandModules:GetChildren()
		for i = 1, #children do
			if commandModules:FindFirstChild(children[i].Name) then
				byName[children[i].Name] = "True"
			else
				LoadModule(script.Parent.DefaultClientChatModules.CommandModules, children[i].Name, commandModules) -- inferred equivalent call
			end
		end
	end

	if not StarterPlayerScripts:FindFirstChild("ChatScript") then
		local clone = Script:Clone()
		clone.Parent = StarterPlayerScripts
		clone.Archivable = false

		local players = Players:GetPlayers()
		for _, player in pairs(players) do
			if player:FindFirstChildOfClass("PlayerGui") then
				local localScript = LoadLocalScript(script.Parent, "ChatInstallVerifier", player.PlayerGui) -- inferred equivalent call
				local scriptToVerify = Instance.new("StringValue")
				scriptToVerify.Name = "ScriptToVerify"
				scriptToVerify.Value = "ChatScript"
				scriptToVerify.Parent = localScript
			end
		end
	end

	Script.Archivable = archivable

	if not StarterPlayerScripts:FindFirstChild("BubbleChat") then
		local clone = instance:Clone()
		clone.Parent = StarterPlayerScripts
		clone.Archivable = false

		local players = Players:GetPlayers()
		for _, player in pairs(players) do
			if player:FindFirstChildOfClass("PlayerGui") then
				local localScript = LoadLocalScript(script.Parent, "ChatInstallVerifier", player.PlayerGui) -- inferred equivalent call
				local scriptToVerify = Instance.new("StringValue")
				scriptToVerify.Name = "ScriptToVerify"
				scriptToVerify.Value = "BubbleChat"
				scriptToVerify.Parent = localScript
			end
		end
	end

	instance.Archivable = archivable2
	SendChatAnalytics("LoadClientDefaultChatForkedModules", byName)
end

return Install