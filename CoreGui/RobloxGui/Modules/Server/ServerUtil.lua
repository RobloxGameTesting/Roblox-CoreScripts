local ServerUtil = {}

local InsertService = game:GetService("InsertService")
local CoreGui = game:GetService("CoreGui")
local Modules = CoreGui:WaitForChild("RobloxGui", math.huge).Modules

local function getRelativePathArray(modules, instance)
	local names = {}
	while instance ~= modules do
		if instance == nil then
			return nil
		end
		table.insert(names, 1, instance.Name)
		instance = instance.Parent
	end
	return names
end

function ServerUtil.getSourceForServerScript(instance)
	if instance.Source ~= "" then
		return instance.Source
	end

	local sourceCode = Modules.SourceCode

	local relativePathArray = getRelativePathArray(Modules, instance)
	if relativePathArray == nil then
		error("Instance is not a descendant of the byte code root")
	end

	local instance2 = sourceCode
	for i = 1, #relativePathArray do
		instance2 = instance2:FindFirstChild(relativePathArray[i])
	end

	if instance2 == nil then
		error("No source found for instance")
	end

	return instance2.Source
end

local function isByteCodeMode(): boolean -- 1 equivalent call inferred from this helper
	return script.Source == ""
end

function ServerUtil.initSourceCodeFolder()
	if not isByteCodeMode() then -- inferred equivalent call
		return
	end

	local localAsset = InsertService:LoadLocalAsset("rbxasset://models/ServerCoreScripts.rbxm")
	local sourceCode = Instance.new("Folder")
	sourceCode.Name = "SourceCode"
	sourceCode.Parent = Modules

	local server = localAsset.Server
	local common = localAsset.Common
	server.Parent = sourceCode
	common.Parent = sourceCode
end

return ServerUtil