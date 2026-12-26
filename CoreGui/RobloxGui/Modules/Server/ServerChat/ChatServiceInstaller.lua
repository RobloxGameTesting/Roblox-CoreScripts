local Chat = game:GetService("Chat")
local ServerScriptService = game:GetService("ServerScriptService")

local RobloxGui = game:GetService("CoreGui"):WaitForChild("RobloxGui")
local ServerUtil = require(RobloxGui.Modules.Server.ServerUtil)
local SendChatAnalytics = require(RobloxGui.Modules.Server.SendChatAnalytics)

local function LoadScript(name, parent) -- 1 equivalent call inferred from this helper
	local child = script.Parent:WaitForChild(name)
	local Script = Instance.new("Script")
	Script.Name = name
	Script.Source = ServerUtil.getSourceForServerScript(child)
	Script.Parent = parent
	return Script
end

local function LoadModule(instance, name, parent) -- 6 equivalent calls inferred from this helper
	local child = instance:WaitForChild(name)
	local moduleScript = Instance.new("ModuleScript")
	moduleScript.Name = name
	moduleScript.Source = ServerUtil.getSourceForServerScript(child)
	moduleScript.Parent = parent
	return moduleScript
end

local function GetBoolValue(chatModules, childName, p) -- 1 equivalent call inferred from this helper
	local boolValue = chatModules:FindFirstChild(childName)
	if boolValue and boolValue:IsA("BoolValue") then
		return boolValue.Value
	end

	return p
end

local function makeDefaultLocalizationTable(parent)
	local chatLocalization = Instance.new("LocalizationTable")
	chatLocalization.Name = "ChatLocalization"
	chatLocalization.Archivable = false
	chatLocalization.SourceLocaleId = "en-us"
	chatLocalization:SetEntries(require(script.Parent:WaitForChild("DefaultChatLocalization")))
	chatLocalization:SetIsExemptFromUGCAnalytics(true)
	chatLocalization.Parent = parent
end

local function Install()
	local byName = {}
	local chatLocalization = Chat:FindFirstChild("ChatLocalization")

	if chatLocalization then
		if chatLocalization:IsA("LocalizationTable") then
			chatLocalization:SetIsExemptFromUGCAnalytics(true)
		end
	else
		makeDefaultLocalizationTable(Chat)
	end

	local archivable = true
	local instance = Chat:FindFirstChild("ChatServiceRunner")
	if instance then
		byName.ChatServiceRunner = "True"
	else
		archivable = false
		instance = LoadScript("ChatServiceRunner", Chat) -- inferred equivalent call

		LoadModule(script.Parent, "ChatService", instance) -- inferred equivalent call
		LoadModule(script.Parent, "ChatChannel", instance) -- inferred equivalent call
		LoadModule(script.Parent, "Speaker", instance) -- inferred equivalent call
		LoadModule(script.Parent, "Util", instance) -- inferred equivalent call
	end

	local chatModules = Chat:FindFirstChild("ChatModules")
	if not chatModules then
		chatModules = Instance.new("Folder")
		chatModules.Name = "ChatModules"
		chatModules.Archivable = false

		local insertDefaultModules = Instance.new("BoolValue")
		insertDefaultModules.Name = "InsertDefaultModules"
		insertDefaultModules.Value = true
		insertDefaultModules.Parent = chatModules

		chatModules.Parent = Chat
	end
	assert(chatModules, "")

	if GetBoolValue(chatModules, "InsertDefaultModules", false) then -- inferred equivalent call
		if not chatModules:FindFirstChild("Utility") then
			local utility = Instance.new("Folder")
			utility.Name = "Utility"
			utility.Parent = chatModules
		end

		local children = script.Parent.DefaultChatModules:GetChildren()
		for i = 1, #children do
			if children.className ~= "Folder" and not chatModules:FindFirstChild(children[i].Name) then
				LoadModule(script.Parent.DefaultChatModules, children[i].Name, chatModules) -- inferred equivalent call
			elseif children.className ~= "Folder" then
				byName[children[i].Name] = "True"
			end
		end

		for _, child in pairs(script.Parent.DefaultChatModules.Utility:GetChildren()) do
			if chatModules.Utility:FindFirstChild(child.Name) then
				byName[child.Name] = "True"
			else
				LoadModule(script.Parent.DefaultChatModules.Utility, child.Name, chatModules.Utility) -- inferred equivalent call
			end
		end
	end

	if not ServerScriptService:FindFirstChild("ChatServiceRunner") then
		local clone = instance:Clone()
		clone.Archivable = false
		clone.Parent = ServerScriptService
	end

	instance.Archivable = archivable
	SendChatAnalytics("LoadServerDefaultChatForkedModules", byName)
end

return Install