local Package = script.Parent.Parent

local Players = game:GetService("Players")

local React = require(Package.React)
local Message = require(script.Parent.Message)
local MessageWriterContext = require(script.Parent.MessageWriterContext)
local getWhisperChannelOtherDisplayName = require(script.Parent.getWhisperChannelOtherDisplayName)
local useInExperienceLocalization = require(Package.ChatUIPrimitives).Hooks.useInExperienceLocalization

local object = setmetatable({}, { __mode = "k" })

local function isWhisperChannel(p): boolean -- 1 equivalent call inferred from this helper
	return string.find(p.Name, "^RBXWhisper") ~= nil
end

local function useWelcomeSystemMessage(p, p2: string)
	local messageWriter = MessageWriterContext.useMessageWriter()
	local inExperienceLocalization = useInExperienceLocalization()

	React.useEffect(function()
		if not messageWriter or p == nil then
			return
		end
		local v = p
		if not isWhisperChannel(v) or object[v] then -- inferred equivalent call
			return
		end

		local function trySend(): boolean
			if object[v] then
				return true
			end
			local whisperChannelOtherDisplayName = getWhisperChannelOtherDisplayName(v, p2)
			if not whisperChannelOtherDisplayName then
				return false
			end
			local result = inExperienceLocalization("CoreScripts.TextChat.Notification.WhisperChat.Created", {
				RBX_NAME = whisperChannelOtherDisplayName,
			})
			if result == "" then
				return false
			end
			object[v] = true
			messageWriter.write(Message.createSystemMessage(result, "Roblox.Whisper.Welcome.Sent:" .. v.Name))
			return true
		end

		if trySend() then
			return
		end
		local childAddedConnection
		local playerAddedConnection
		local function cleanup() -- 1 equivalent call inferred from this helper
			childAddedConnection:Disconnect()
			playerAddedConnection:Disconnect()
		end
		local function retry()
			if trySend() then
				cleanup() -- inferred equivalent call
			end
		end
		childAddedConnection = v.ChildAdded:Connect(retry)
		playerAddedConnection = Players.PlayerAdded:Connect(retry)
		return cleanup
	end, { messageWriter, inExperienceLocalization, p, p2 })
end

return useWelcomeSystemMessage