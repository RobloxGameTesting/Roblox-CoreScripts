local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")
local ServerUtil = require(script.Parent.Parent.ServerUtil)

local function HasOldSoundScripts(): boolean -- 1 equivalent call inferred from this helper
	if ServerScriptService:FindFirstChild("SoundDispatcher") then
		return true
	end

	local starterCharacterScripts = StarterPlayer:FindFirstChildOfClass("StarterCharacterScripts")
	if starterCharacterScripts and starterCharacterScripts:FindFirstChild("Sound") then
		return true
	end

	return false
end

local function LoadScript(name, parent) -- 1 equivalent call inferred from this helper
	local child = script.Parent:WaitForChild(name)
	local Script = Instance.new("Script")
	Script.Name = name
	Script.Source = ServerUtil.getSourceForServerScript(child)
	Script.Parent = parent
	return Script
end

local function TryInstall()
	if not HasOldSoundScripts() then -- inferred equivalent call
		return
	end

	local archivable = true
	local instance = ServerScriptService:FindFirstChild("SoundDispatcher")
	if not instance then
		archivable = false
		instance = LoadScript("SoundDispatcher", ServerScriptService) -- inferred equivalent call
	end

	if not ServerScriptService:FindFirstChild("SoundDispatcher") then
		local clone = instance:Clone()
		clone.Archivable = false
		clone.Parent = ServerScriptService
	end

	instance.Archivable = archivable
end

return TryInstall