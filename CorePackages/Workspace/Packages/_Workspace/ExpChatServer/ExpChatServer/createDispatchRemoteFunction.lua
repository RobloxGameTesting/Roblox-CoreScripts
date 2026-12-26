local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local ExpChatServer = script:FindFirstAncestor("ExpChatServer")
local parent = ExpChatServer.Parent
local List = require(parent.llama).List
local ExpChatShared = require(parent.ExpChatShared)
local markTextChannelAsDefault = ExpChatShared.markTextChannelAsDefault

local FFlagExpChatWhisperSetDirectChatRequester = require(parent.SharedFlags).FFlagExpChatWhisperSetDirectChatRequester

local result = ExpChatShared.Logger:new("ExpChat/" .. script.Name)

local function canUsersTalkToEachOther(userId: number, p: number) -- 1 equivalent call inferred from this helper
	if userId == p then
		return false
	end
	local success, result2 = pcall(function()
		return TextChatService:CanUsersWhisperAsync(userId, p)
	end)

	local v = success and result2
	result:debug("CanUsersChat: {}", tostring(v))

	return v
end

local function whisperChannelAlreadyExists(userId: number, p: number): Instance? -- 1 equivalent call inferred from this helper
	local childName = string.format("RBXWhisper:%d_%d", userId < p and userId or p, userId > p and userId or p)

	return (TextChatService:FindFirstChild("TextChannels") or TextChatService):FindFirstChild(childName)
end

local function createWhisperChannel(directChatRequester, userId: number, p: number)
	local name = string.format("RBXWhisper:%d_%d", userId < p and userId or p, userId > p and userId or p)

	local textChannels = TextChatService:FindFirstChild("TextChannels") or TextChatService
	local textChannel = Instance.new("TextChannel")
	textChannel.Name = name

	markTextChannelAsDefault(textChannel)
	textChannel.Parent = textChannels

	if FFlagExpChatWhisperSetDirectChatRequester then
		textChannel:SetDirectChatRequester(directChatRequester)
	else
		textChannel:AddUserAsync(userId)
	end
	textChannel:AddUserAsync(p)

	textChannel.ChildRemoved:Connect(function(_)
		local count = List.count(textChannel:GetChildren(), function(textSource)
			return textSource:IsA("TextSource")
		end)

		if count < 2 then
			textChannel:Destroy()
		end
	end)

	return textChannel
end

local function createInstance(className: string, name: string, parent) -- 2 equivalent calls inferred from this helper
	local instance = Instance.new(className)
	instance.Name = name
	instance.Parent = parent
	return instance
end

local function createDispatchRemoteFunction()
	local experienceChat = RobloxReplicatedStorage:FindFirstChild("ExperienceChat")
		or createInstance("Folder", "ExperienceChat", RobloxReplicatedStorage) -- inferred equivalent call

	local whisperChat = experienceChat:FindFirstChild("WhisperChat")
		or createInstance("RemoteFunction", "WhisperChat", experienceChat) -- inferred equivalent call

	if whisperChat:IsA("RemoteFunction") then
		whisperChat.OnServerInvoke = function(directChatRequester, p)
			result:trace("WhisperChat remote invoked with: {}", tostring(p))
			local number = tonumber(p)
			local userId = directChatRequester.UserId
			if number then
				local whisperChannelAlreadyExists2 = whisperChannelAlreadyExists(userId, number) -- inferred equivalent call
				if whisperChannelAlreadyExists2 then
					result:trace("Whisper TextChannel already exists")
					return whisperChannelAlreadyExists2
				elseif canUsersTalkToEachOther(userId, number) then -- inferred equivalent call
					result:trace("Creating whisper TextChannel")
					return createWhisperChannel(directChatRequester, userId, number)
				end
			end

			return nil
		end
	end

	return whisperChat
end

return createDispatchRemoteFunction